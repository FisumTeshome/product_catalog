import uuid

from fastapi import APIRouter, Depends, Query
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.core.errors import AppError
from app.db.session import get_db
from app.models.category import Category
from app.schemas.category import CategoryAttributeOut, CategoryOut

router = APIRouter(prefix="/categories", tags=["Categories"])


def _serialize_category(
    cat: Category,
    children_map: dict[uuid.UUID, list[Category]],
) -> CategoryOut:
    child_cats = children_map.get(cat.id, [])
    return CategoryOut(
        id=cat.id,
        parent_id=cat.parent_id,
        slug=cat.slug,
        name=cat.name,
        icon=cat.icon,
        sort_order=cat.sort_order,
        is_active=cat.is_active,
        children=[_serialize_category(c, children_map) for c in child_cats],
        attributes=[CategoryAttributeOut.model_validate(a) for a in cat.attributes],
    )


@router.get("", response_model=list[CategoryOut])
async def list_categories(
    include_inactive: bool = Query(default=False),
    db: AsyncSession = Depends(get_db),
) -> list[CategoryOut]:
    stmt = (
        select(Category)
        .options(selectinload(Category.attributes))
        .order_by(Category.sort_order, Category.name)
    )
    if not include_inactive:
        stmt = stmt.where(Category.is_active.is_(True))
    result = await db.execute(stmt)
    all_cats = list(result.scalars().all())

    children_map: dict[uuid.UUID, list[Category]] = {}
    roots: list[Category] = []
    for cat in all_cats:
        if cat.parent_id is None:
            roots.append(cat)
        else:
            children_map.setdefault(cat.parent_id, []).append(cat)

    return [_serialize_category(root, children_map) for root in roots]


@router.get("/{slug_or_id}", response_model=CategoryOut)
async def get_category(
    slug_or_id: str,
    db: AsyncSession = Depends(get_db),
) -> CategoryOut:
    try:
        cat_uuid = uuid.UUID(slug_or_id)
        cond = Category.id == cat_uuid
    except ValueError:
        cond = Category.slug == slug_or_id

    stmt = (
        select(Category)
        .options(selectinload(Category.attributes), selectinload(Category.children))
        .where(cond)
    )
    result = await db.execute(stmt)
    cat = result.scalar_one_or_none()
    if cat is None:
        raise AppError("category_not_found", "Category not found.", status_code=404)

    child_res = await db.execute(
        select(Category)
        .options(selectinload(Category.attributes))
        .where(Category.parent_id == cat.id, Category.is_active.is_(True))
        .order_by(Category.sort_order, Category.name)
    )
    children = list(child_res.scalars().all())
    return _serialize_category(cat, {cat.id: children})

import uuid

from fastapi import APIRouter, Depends, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import get_current_user
from app.core.errors import AppError
from app.db.session import get_db
from app.models.listing import SavedSearch
from app.models.user import User
from app.schemas.common import MessageResponse
from app.schemas.community import (
    SavedSearchCreateRequest,
    SavedSearchOut,
    SavedSearchUpdateRequest,
)

router = APIRouter(prefix="/saved-searches", tags=["Saved Searches"])


@router.get("", response_model=list[SavedSearchOut])
async def list_saved_searches(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> list[SavedSearchOut]:
    rows = (
        (
            await db.execute(
                select(SavedSearch)
                .where(SavedSearch.user_id == current_user.id)
                .order_by(SavedSearch.created_at.desc())
            )
        )
        .scalars()
        .all()
    )
    return [SavedSearchOut.model_validate(r) for r in rows]


@router.post("", response_model=SavedSearchOut, status_code=status.HTTP_201_CREATED)
async def create_saved_search(
    payload: SavedSearchCreateRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> SavedSearchOut:
    row = SavedSearch(
        user_id=current_user.id,
        name=payload.name.strip(),
        query_params=payload.query_params,
        alerts_enabled=payload.alerts_enabled,
    )
    db.add(row)
    await db.commit()
    await db.refresh(row)
    return SavedSearchOut.model_validate(row)


@router.patch("/{search_id}", response_model=SavedSearchOut)
async def update_saved_search(
    search_id: uuid.UUID,
    payload: SavedSearchUpdateRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> SavedSearchOut:
    row = (
        await db.execute(
            select(SavedSearch).where(
                SavedSearch.id == search_id,
                SavedSearch.user_id == current_user.id,
            )
        )
    ).scalar_one_or_none()
    if row is None:
        raise AppError("saved_search_not_found", "Saved search not found.", status_code=404)
    if payload.name is not None:
        row.name = payload.name.strip()
    if payload.alerts_enabled is not None:
        row.alerts_enabled = payload.alerts_enabled
    await db.commit()
    await db.refresh(row)
    return SavedSearchOut.model_validate(row)


@router.delete("/{search_id}", response_model=MessageResponse)
async def delete_saved_search(
    search_id: uuid.UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> MessageResponse:
    row = (
        await db.execute(
            select(SavedSearch).where(
                SavedSearch.id == search_id,
                SavedSearch.user_id == current_user.id,
            )
        )
    ).scalar_one_or_none()
    if row is None:
        raise AppError("saved_search_not_found", "Saved search not found.", status_code=404)
    await db.delete(row)
    await db.commit()
    return MessageResponse(message="Saved search deleted.")

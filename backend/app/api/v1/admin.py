import uuid
from datetime import UTC, datetime
from typing import Literal

from fastapi import APIRouter, Depends, Query, status
from sqlalchemy import func, select, update
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.api.deps import require_admin
from app.api.v1.listings import _serialize_summary
from app.core.errors import AppError
from app.db.session import get_db
from app.models.category import Category, CategoryAttribute
from app.models.chat import Conversation, Message
from app.models.community import Notification, Report
from app.models.listing import Listing
from app.models.user import RefreshToken, User
from app.schemas.category import (
    CategoryAttributeCreate,
    CategoryAttributeOut,
    CategoryCreate,
    CategoryOut,
    CategoryUpdate,
)
from app.schemas.common import MessageResponse
from app.schemas.community import (
    AdminListingStatusRequest,
    AdminStatsOut,
    AdminUserUpdateRequest,
    ReportOut,
    ReportResolveRequest,
)
from app.schemas.listing import ListingSummaryOut
from app.schemas.user import UserPrivateOut

router = APIRouter(prefix="/admin", tags=["Admin"], dependencies=[Depends(require_admin)])


@router.get("/stats", response_model=AdminStatsOut)
async def admin_stats(db: AsyncSession = Depends(get_db)) -> AdminStatsOut:
    total_users = await db.scalar(select(func.count(User.id)).where(User.is_deleted.is_(False)))
    active_listings = await db.scalar(
        select(func.count(Listing.id)).where(Listing.status == "active")
    )
    sold_listings = await db.scalar(select(func.count(Listing.id)).where(Listing.status == "sold"))
    open_reports = await db.scalar(select(func.count(Report.id)).where(Report.status == "open"))
    total_conversations = await db.scalar(select(func.count(Conversation.id)))
    total_messages = await db.scalar(select(func.count(Message.id)))
    return AdminStatsOut(
        total_users=int(total_users or 0),
        active_listings=int(active_listings or 0),
        sold_listings=int(sold_listings or 0),
        open_reports=int(open_reports or 0),
        total_conversations=int(total_conversations or 0),
        total_messages=int(total_messages or 0),
    )


@router.get("/reports", response_model=list[ReportOut])
async def admin_list_reports(
    status_filter: Literal["all", "open", "reviewed", "resolved", "dismissed"] = Query(
        default="open", alias="status"
    ),
    limit: int = Query(default=50, ge=1, le=100),
    db: AsyncSession = Depends(get_db),
) -> list[ReportOut]:
    stmt = (
        select(Report)
        .options(
            selectinload(Report.reporter),
            selectinload(Report.target_listing),
            selectinload(Report.target_user),
        )
        .order_by(Report.created_at.desc())
        .limit(limit)
    )
    if status_filter != "all":
        stmt = stmt.where(Report.status == status_filter)
    rows = (await db.execute(stmt)).scalars().all()
    return [
        ReportOut(
            id=r.id,
            reporter_id=r.reporter_id,
            reporter_name=r.reporter.full_name if r.reporter else None,
            target_type=r.target_type,
            target_listing_id=r.target_listing_id,
            target_listing_title=r.target_listing.title if r.target_listing else None,
            target_user_id=r.target_user_id,
            target_user_name=r.target_user.full_name if r.target_user else None,
            reason=r.reason,
            details=r.details,
            status=r.status,
            resolution_note=r.resolution_note,
            resolved_by=r.resolved_by,
            created_at=r.created_at,
            resolved_at=r.resolved_at,
        )
        for r in rows
    ]


@router.post("/reports/{report_id}/resolve", response_model=ReportOut)
async def admin_resolve_report(
    report_id: uuid.UUID,
    payload: ReportResolveRequest,
    admin: User = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
) -> ReportOut:
    stmt = (
        select(Report)
        .options(
            selectinload(Report.reporter),
            selectinload(Report.target_listing),
            selectinload(Report.target_user),
        )
        .where(Report.id == report_id)
    )
    report = (await db.execute(stmt)).scalar_one_or_none()
    if report is None:
        raise AppError("report_not_found", "Report not found.", status_code=404)

    now = datetime.now(UTC)
    report.status = payload.status
    report.resolution_note = payload.resolution_note
    report.resolved_by = admin.id
    report.resolved_at = now

    if payload.remove_listing and report.target_listing is not None:
        report.target_listing.status = "removed"
        db.add(
            Notification(
                user_id=report.target_listing.seller_id,
                type="moderation",
                title="Listing removed by moderation",
                body=payload.resolution_note
                or f"'{report.target_listing.title}' violated guidelines.",
                data={"listing_id": str(report.target_listing.id)},
            )
        )

    if payload.ban_user and report.target_user is not None and report.target_user.role != "admin":
        report.target_user.is_banned = True
        await db.execute(
            update(RefreshToken)
            .where(
                RefreshToken.user_id == report.target_user.id,
                RefreshToken.revoked_at.is_(None),
            )
            .values(revoked_at=now)
        )

    await db.commit()
    await db.refresh(report)
    return ReportOut(
        id=report.id,
        reporter_id=report.reporter_id,
        reporter_name=report.reporter.full_name if report.reporter else None,
        target_type=report.target_type,
        target_listing_id=report.target_listing_id,
        target_listing_title=report.target_listing.title if report.target_listing else None,
        target_user_id=report.target_user_id,
        target_user_name=report.target_user.full_name if report.target_user else None,
        reason=report.reason,
        details=report.details,
        status=report.status,
        resolution_note=report.resolution_note,
        resolved_by=report.resolved_by,
        created_at=report.created_at,
        resolved_at=report.resolved_at,
    )


@router.get("/listings", response_model=list[ListingSummaryOut])
async def admin_list_listings(
    status_filter: Literal["all", "draft", "active", "sold", "expired", "removed"] = Query(
        default="all", alias="status"
    ),
    limit: int = Query(default=50, ge=1, le=100),
    db: AsyncSession = Depends(get_db),
) -> list[ListingSummaryOut]:
    stmt = (
        select(Listing)
        .options(
            selectinload(Listing.category),
            selectinload(Listing.subcategory),
            selectinload(Listing.images),
        )
        .order_by(Listing.created_at.desc())
        .limit(limit)
    )
    if status_filter != "all":
        stmt = stmt.where(Listing.status == status_filter)
    rows = (await db.execute(stmt)).scalars().all()
    return [_serialize_summary(item, favorited_ids=set()) for item in rows]


@router.patch("/listings/{listing_id}", response_model=MessageResponse)
async def admin_update_listing_status(
    listing_id: uuid.UUID,
    payload: AdminListingStatusRequest,
    db: AsyncSession = Depends(get_db),
) -> MessageResponse:
    listing = (
        await db.execute(select(Listing).where(Listing.id == listing_id))
    ).scalar_one_or_none()
    if listing is None:
        raise AppError("listing_not_found", "Listing not found.", status_code=404)
    listing.status = payload.status
    if payload.status == "removed":
        db.add(
            Notification(
                user_id=listing.seller_id,
                type="moderation",
                title="Listing removed",
                body=payload.reason or f"Your listing '{listing.title}' was removed by moderators.",
                data={"listing_id": str(listing.id)},
            )
        )
    await db.commit()
    return MessageResponse(message=f"Listing status updated to {payload.status}.")


@router.get("/users", response_model=list[UserPrivateOut])
async def admin_list_users(
    limit: int = Query(default=50, ge=1, le=100),
    db: AsyncSession = Depends(get_db),
) -> list[UserPrivateOut]:
    rows = (
        (
            await db.execute(
                select(User)
                .where(User.is_deleted.is_(False))
                .order_by(User.created_at.desc())
                .limit(limit)
            )
        )
        .scalars()
        .all()
    )
    return [UserPrivateOut.model_validate(u) for u in rows]


@router.patch("/users/{user_id}", response_model=UserPrivateOut)
async def admin_update_user(
    user_id: uuid.UUID,
    payload: AdminUserUpdateRequest,
    admin: User = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
) -> UserPrivateOut:
    user = (await db.execute(select(User).where(User.id == user_id))).scalar_one_or_none()
    if user is None:
        raise AppError("user_not_found", "User not found.", status_code=404)
    if user.id == admin.id and payload.is_banned:
        raise AppError("invalid_action", "Administrators cannot ban themselves.", 400)

    if payload.is_banned is not None:
        user.is_banned = payload.is_banned
        if payload.is_banned:
            await db.execute(
                update(RefreshToken)
                .where(RefreshToken.user_id == user.id, RefreshToken.revoked_at.is_(None))
                .values(revoked_at=datetime.now(UTC))
            )
    if payload.is_verified_seller is not None:
        user.is_verified_seller = payload.is_verified_seller
    if payload.role is not None:
        user.role = payload.role

    await db.commit()
    await db.refresh(user)
    return UserPrivateOut.model_validate(user)


@router.post("/categories", response_model=CategoryOut, status_code=status.HTTP_201_CREATED)
async def admin_create_category(
    payload: CategoryCreate,
    db: AsyncSession = Depends(get_db),
) -> CategoryOut:
    existing = (
        await db.execute(select(Category).where(Category.slug == payload.slug))
    ).scalar_one_or_none()
    if existing is not None:
        raise AppError("slug_taken", "A category with this slug already exists.", 409)
    cat = Category(
        parent_id=payload.parent_id,
        slug=payload.slug,
        name=payload.name.strip(),
        icon=payload.icon,
        sort_order=payload.sort_order,
        is_active=payload.is_active,
    )
    db.add(cat)
    await db.commit()
    await db.refresh(cat)
    return CategoryOut(
        id=cat.id,
        parent_id=cat.parent_id,
        slug=cat.slug,
        name=cat.name,
        icon=cat.icon,
        sort_order=cat.sort_order,
        is_active=cat.is_active,
        children=[],
        attributes=[],
    )


@router.patch("/categories/{category_id}", response_model=CategoryOut)
async def admin_update_category(
    category_id: uuid.UUID,
    payload: CategoryUpdate,
    db: AsyncSession = Depends(get_db),
) -> CategoryOut:
    cat = (
        await db.execute(
            select(Category)
            .options(selectinload(Category.attributes))
            .where(Category.id == category_id)
        )
    ).scalar_one_or_none()
    if cat is None:
        raise AppError("category_not_found", "Category not found.", status_code=404)
    for k, v in payload.model_dump(exclude_unset=True).items():
        setattr(cat, k, v)
    await db.commit()
    await db.refresh(cat)
    return CategoryOut(
        id=cat.id,
        parent_id=cat.parent_id,
        slug=cat.slug,
        name=cat.name,
        icon=cat.icon,
        sort_order=cat.sort_order,
        is_active=cat.is_active,
        children=[],
        attributes=[CategoryAttributeOut.model_validate(a) for a in cat.attributes],
    )


@router.post(
    "/categories/{category_id}/attributes",
    response_model=CategoryAttributeOut,
    status_code=status.HTTP_201_CREATED,
)
async def admin_add_category_attribute(
    category_id: uuid.UUID,
    payload: CategoryAttributeCreate,
    db: AsyncSession = Depends(get_db),
) -> CategoryAttributeOut:
    cat = (
        await db.execute(select(Category).where(Category.id == category_id))
    ).scalar_one_or_none()
    if cat is None:
        raise AppError("category_not_found", "Category not found.", status_code=404)
    attr = CategoryAttribute(
        category_id=category_id,
        key=payload.key,
        label=payload.label,
        field_type=payload.field_type,
        options=payload.options,
        unit=payload.unit,
        is_required=payload.is_required,
        is_filterable=payload.is_filterable,
        sort_order=payload.sort_order,
    )
    db.add(attr)
    await db.commit()
    await db.refresh(attr)
    return CategoryAttributeOut.model_validate(attr)

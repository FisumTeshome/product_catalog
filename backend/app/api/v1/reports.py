import uuid

from fastapi import APIRouter, Depends, status
from sqlalchemy import delete, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import get_current_user
from app.core.errors import AppError
from app.db.session import get_db
from app.models.community import Report
from app.models.listing import Listing
from app.models.user import Block, User
from app.schemas.common import MessageResponse
from app.schemas.community import BlockOut, ReportCreateRequest, ReportOut
from app.schemas.user import UserPublicOut

router = APIRouter(tags=["Trust & Safety"])


@router.post("/reports", response_model=ReportOut, status_code=status.HTTP_201_CREATED)
async def create_report(
    payload: ReportCreateRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> ReportOut:
    target_listing_id: uuid.UUID | None = None
    target_user_id: uuid.UUID | None = None
    target_listing_title: str | None = None
    target_user_name: str | None = None

    if payload.target_type == "listing":
        listing = (
            await db.execute(select(Listing).where(Listing.id == payload.target_id))
        ).scalar_one_or_none()
        if listing is None:
            raise AppError("listing_not_found", "Listing not found.", status_code=404)
        target_listing_id = listing.id
        target_user_id = listing.seller_id
        target_listing_title = listing.title
    else:
        user = (
            await db.execute(select(User).where(User.id == payload.target_id))
        ).scalar_one_or_none()
        if user is None:
            raise AppError("user_not_found", "User not found.", status_code=404)
        if user.id == current_user.id:
            raise AppError("invalid_report", "You cannot report yourself.", status_code=400)
        target_user_id = user.id
        target_user_name = user.full_name

    report = Report(
        reporter_id=current_user.id,
        target_type=payload.target_type,
        target_listing_id=target_listing_id,
        target_user_id=target_user_id,
        reason=payload.reason,
        details=payload.details.strip() if payload.details else None,
        status="open",
    )
    db.add(report)
    await db.commit()
    await db.refresh(report)

    return ReportOut(
        id=report.id,
        reporter_id=report.reporter_id,
        reporter_name=current_user.full_name,
        target_type=report.target_type,
        target_listing_id=report.target_listing_id,
        target_listing_title=target_listing_title,
        target_user_id=report.target_user_id,
        target_user_name=target_user_name,
        reason=report.reason,
        details=report.details,
        status=report.status,
        resolution_note=report.resolution_note,
        resolved_by=report.resolved_by,
        created_at=report.created_at,
        resolved_at=report.resolved_at,
    )


@router.get("/blocks", response_model=list[BlockOut])
async def list_blocks(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> list[BlockOut]:
    stmt = (
        select(Block, User)
        .join(User, Block.blocked_id == User.id)
        .where(Block.blocker_id == current_user.id)
        .order_by(Block.created_at.desc())
    )
    rows = (await db.execute(stmt)).all()
    return [
        BlockOut(blocked_user=UserPublicOut.model_validate(u), created_at=b.created_at)
        for b, u in rows
    ]


@router.post(
    "/blocks/{user_id}", response_model=MessageResponse, status_code=status.HTTP_201_CREATED
)
async def block_user(
    user_id: uuid.UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> MessageResponse:
    if user_id == current_user.id:
        raise AppError("invalid_block", "You cannot block yourself.", status_code=400)
    target = (await db.execute(select(User).where(User.id == user_id))).scalar_one_or_none()
    if target is None:
        raise AppError("user_not_found", "User not found.", status_code=404)

    existing = (
        await db.execute(
            select(Block).where(Block.blocker_id == current_user.id, Block.blocked_id == user_id)
        )
    ).scalar_one_or_none()
    if existing is None:
        db.add(Block(blocker_id=current_user.id, blocked_id=user_id))
        await db.commit()
    return MessageResponse(message="User blocked.")


@router.delete("/blocks/{user_id}", response_model=MessageResponse)
async def unblock_user(
    user_id: uuid.UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> MessageResponse:
    await db.execute(
        delete(Block).where(Block.blocker_id == current_user.id, Block.blocked_id == user_id)
    )
    await db.commit()
    return MessageResponse(message="User unblocked.")

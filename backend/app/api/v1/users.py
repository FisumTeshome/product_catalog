import uuid
from datetime import UTC, datetime

from fastapi import APIRouter, Depends, Query
from sqlalchemy import delete, func, select, update
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.api.deps import get_current_user
from app.core.errors import AppError
from app.core.security import generate_opaque_token, hash_password, verify_password
from app.db.session import get_db
from app.models.community import Review
from app.models.listing import Favorite, Listing, SavedSearch
from app.models.user import DeviceToken, RefreshToken, User
from app.schemas.common import MessageResponse
from app.schemas.community import ReviewOut
from app.schemas.user import (
    DeleteAccountRequest,
    SellerProfileOut,
    UserPrivateOut,
    UserPublicOut,
    UserUpdateRequest,
)

router = APIRouter(prefix="/users", tags=["Users"])


@router.get("/me", response_model=UserPrivateOut)
async def get_me(current_user: User = Depends(get_current_user)) -> UserPrivateOut:
    return UserPrivateOut.model_validate(current_user)


@router.patch("/me", response_model=UserPrivateOut)
async def update_me(
    payload: UserUpdateRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> UserPrivateOut:
    updates = payload.model_dump(exclude_unset=True)
    for field, value in updates.items():
        if isinstance(value, str):
            value = value.strip() or None
        if field == "full_name" and value is None:
            continue
        setattr(current_user, field, value)
    await db.commit()
    await db.refresh(current_user)
    return UserPrivateOut.model_validate(current_user)


@router.delete("/me", response_model=MessageResponse)
async def delete_my_account(
    payload: DeleteAccountRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> MessageResponse:
    """In-app account deletion (App Store & Play Store requirement).

    Anonymizes personal data, revokes all sessions and push tokens, removes
    favorites/saved searches, and takes down active/draft listings while
    preserving chat/review referential integrity.
    """
    if not verify_password(payload.password, current_user.password_hash):
        raise AppError("invalid_password", "Incorrect password confirmation.", status_code=403)

    now = datetime.now(UTC)
    current_user.email = f"deleted_{current_user.id.hex}@deleted.local"
    current_user.full_name = "Deleted User"
    current_user.avatar_url = None
    current_user.phone = None
    current_user.bio = None
    current_user.city = None
    current_user.is_verified_email = False
    current_user.is_verified_seller = False
    current_user.is_deleted = True
    current_user.deleted_at = now
    current_user.password_hash = hash_password(generate_opaque_token(32))
    current_user.email_verification_token_hash = None
    current_user.password_reset_token_hash = None

    # Revoke all refresh tokens & purge private user data
    await db.execute(
        update(RefreshToken)
        .where(RefreshToken.user_id == current_user.id, RefreshToken.revoked_at.is_(None))
        .values(revoked_at=now)
    )
    await db.execute(delete(DeviceToken).where(DeviceToken.user_id == current_user.id))
    await db.execute(delete(Favorite).where(Favorite.user_id == current_user.id))
    await db.execute(delete(SavedSearch).where(SavedSearch.user_id == current_user.id))

    # Take down active/draft listings & scrub seller contact info from all listings
    await db.execute(
        update(Listing)
        .where(Listing.seller_id == current_user.id, Listing.status.in_(["active", "draft"]))
        .values(status="removed")
    )
    await db.execute(
        update(Listing)
        .where(Listing.seller_id == current_user.id)
        .values(
            contact_name="Deleted User",
            contact_phone=None,
            whatsapp_handle=None,
            telegram_handle=None,
        )
    )

    await db.commit()
    return MessageResponse(message="Your account and personal data have been deleted.")


@router.get("/{user_id}", response_model=SellerProfileOut)
async def get_seller_profile(
    user_id: uuid.UUID,
    db: AsyncSession = Depends(get_db),
) -> SellerProfileOut:
    result = await db.execute(select(User).where(User.id == user_id))
    user = result.scalar_one_or_none()
    if user is None or user.is_deleted:
        raise AppError("user_not_found", "Seller profile not found.", status_code=404)

    active_count = await db.scalar(
        select(func.count(Listing.id)).where(
            Listing.seller_id == user_id,
            Listing.status == "active",
        )
    )
    sold_count = await db.scalar(
        select(func.count(Listing.id)).where(
            Listing.seller_id == user_id,
            Listing.status == "sold",
        )
    )
    return SellerProfileOut(
        **UserPublicOut.model_validate(user).model_dump(),
        active_listings_count=int(active_count or 0),
        sold_listings_count=int(sold_count or 0),
    )


@router.get("/{user_id}/reviews", response_model=list[ReviewOut])
async def get_seller_reviews(
    user_id: uuid.UUID,
    limit: int = Query(default=20, ge=1, le=50),
    offset: int = Query(default=0, ge=0),
    db: AsyncSession = Depends(get_db),
) -> list[ReviewOut]:
    stmt = (
        select(Review)
        .options(selectinload(Review.reviewer), selectinload(Review.listing))
        .where(Review.seller_id == user_id)
        .order_by(Review.created_at.desc())
        .limit(limit)
        .offset(offset)
    )
    result = await db.execute(stmt)
    reviews = result.scalars().all()
    return [
        ReviewOut(
            id=r.id,
            listing_id=r.listing_id,
            listing_title=r.listing.title if r.listing else None,
            reviewer=UserPublicOut.model_validate(r.reviewer),
            seller_id=r.seller_id,
            rating=r.rating,
            comment=r.comment,
            created_at=r.created_at,
        )
        for r in reviews
    ]

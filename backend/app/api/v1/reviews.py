import uuid

from fastapi import APIRouter, Depends, status
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import get_current_user
from app.core.errors import AppError
from app.db.session import get_db
from app.models.chat import Conversation
from app.models.community import Notification, Review
from app.models.listing import Listing
from app.models.user import User
from app.schemas.community import ReviewCreateRequest, ReviewOut
from app.schemas.user import UserPublicOut

router = APIRouter(tags=["Reviews"])


@router.post(
    "/listings/{listing_id}/reviews",
    response_model=ReviewOut,
    status_code=status.HTTP_201_CREATED,
)
async def create_review(
    listing_id: uuid.UUID,
    payload: ReviewCreateRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> ReviewOut:
    """Allow a buyer who chatted on a sold listing to rate the seller (1-5 + comment)."""
    listing = (
        await db.execute(select(Listing).where(Listing.id == listing_id))
    ).scalar_one_or_none()
    if listing is None:
        raise AppError("listing_not_found", "Listing not found.", status_code=404)
    if listing.status != "sold":
        raise AppError(
            "listing_not_sold",
            "Reviews can only be submitted after the listing is marked as sold.",
            status_code=400,
        )
    if listing.seller_id == current_user.id:
        raise AppError("cannot_review_self", "You cannot review your own listing.", status_code=400)

    # Buyer must have chatted with the seller on this listing
    conv = (
        await db.execute(
            select(Conversation).where(
                Conversation.listing_id == listing_id,
                Conversation.buyer_id == current_user.id,
            )
        )
    ).scalar_one_or_none()
    if conv is None:
        raise AppError(
            "review_not_eligible",
            "Only buyers who chatted with the seller on this listing can leave a review.",
            status_code=403,
        )

    existing = (
        await db.execute(
            select(Review).where(
                Review.listing_id == listing_id,
                Review.reviewer_id == current_user.id,
            )
        )
    ).scalar_one_or_none()
    if existing is not None:
        raise AppError("already_reviewed", "You have already reviewed this listing.", 409)

    review = Review(
        listing_id=listing.id,
        reviewer_id=current_user.id,
        seller_id=listing.seller_id,
        rating=payload.rating,
        comment=payload.comment.strip() if payload.comment else None,
    )
    db.add(review)
    await db.flush()

    # Recompute seller's aggregate rating
    agg = (
        await db.execute(
            select(func.avg(Review.rating), func.count(Review.id)).where(
                Review.seller_id == listing.seller_id
            )
        )
    ).one()
    seller = (await db.execute(select(User).where(User.id == listing.seller_id))).scalar_one()
    seller.rating_avg = round(float(agg[0] or 0.0), 2)
    seller.rating_count = int(agg[1] or 0)

    db.add(
        Notification(
            user_id=seller.id,
            type="new_review",
            title=f"New {payload.rating}-star review from {current_user.full_name}",
            body=review.comment or f"Rated your sale of '{listing.title}'.",
            data={"listing_id": str(listing.id), "review_id": str(review.id)},
        )
    )

    await db.commit()
    await db.refresh(review)

    return ReviewOut(
        id=review.id,
        listing_id=review.listing_id,
        listing_title=listing.title,
        reviewer=UserPublicOut.model_validate(current_user),
        seller_id=review.seller_id,
        rating=review.rating,
        comment=review.comment,
        created_at=review.created_at,
    )

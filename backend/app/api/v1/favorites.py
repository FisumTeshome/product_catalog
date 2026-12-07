import uuid

from fastapi import APIRouter, Depends, status
from sqlalchemy import delete, select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.api.deps import get_current_user
from app.api.v1.listings import _serialize_summary
from app.core.errors import AppError
from app.db.session import get_db
from app.models.listing import Favorite, Listing
from app.models.user import User
from app.schemas.common import MessageResponse
from app.schemas.listing import ListingSummaryOut

router = APIRouter(prefix="/favorites", tags=["Favorites"])


@router.get("", response_model=list[ListingSummaryOut])
async def list_favorites(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> list[ListingSummaryOut]:
    stmt = (
        select(Favorite)
        .options(
            selectinload(Favorite.listing).selectinload(Listing.category),
            selectinload(Favorite.listing).selectinload(Listing.subcategory),
            selectinload(Favorite.listing).selectinload(Listing.images),
        )
        .where(Favorite.user_id == current_user.id)
        .order_by(Favorite.created_at.desc())
    )
    favs = list((await db.execute(stmt)).scalars().all())
    result: list[ListingSummaryOut] = []
    for fav in favs:
        if fav.listing and fav.listing.status not in ("draft", "removed"):
            result.append(_serialize_summary(fav.listing, favorited_ids={fav.listing.id}))
    return result


@router.post("/{listing_id}", response_model=MessageResponse, status_code=status.HTTP_201_CREATED)
async def add_favorite(
    listing_id: uuid.UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> MessageResponse:
    listing = (
        await db.execute(select(Listing).where(Listing.id == listing_id))
    ).scalar_one_or_none()
    if listing is None or listing.status in ("draft", "removed"):
        raise AppError("listing_not_found", "Listing not found.", status_code=404)

    existing = (
        await db.execute(
            select(Favorite).where(
                Favorite.user_id == current_user.id,
                Favorite.listing_id == listing_id,
            )
        )
    ).scalar_one_or_none()
    if existing is None:
        db.add(Favorite(user_id=current_user.id, listing_id=listing_id))
        await db.commit()
    return MessageResponse(message="Added to favorites.")


@router.delete("/{listing_id}", response_model=MessageResponse)
async def remove_favorite(
    listing_id: uuid.UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> MessageResponse:
    await db.execute(
        delete(Favorite).where(
            Favorite.user_id == current_user.id,
            Favorite.listing_id == listing_id,
        )
    )
    await db.commit()
    return MessageResponse(message="Removed from favorites.")

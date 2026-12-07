import base64
import json
import uuid
from datetime import UTC, datetime, timedelta
from decimal import Decimal
from typing import Any, Literal, cast

from fastapi import APIRouter, Depends, Query, status
from sqlalchemy import and_, case, exists, func, literal, or_, select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.api.deps import get_current_user, get_optional_user
from app.core.config import get_settings
from app.core.errors import AppError
from app.core.rate_limit import rate_limiter
from app.db.session import get_db
from app.models.category import Category, CategoryAttribute
from app.models.listing import Favorite, Listing, ListingImage
from app.models.user import User
from app.schemas.common import CursorPage, MessageResponse
from app.schemas.listing import (
    ContactRevealOut,
    ListingCreateRequest,
    ListingDetailOut,
    ListingImageOut,
    ListingSummaryOut,
    ListingUpdateRequest,
)
from app.schemas.user import UserPublicOut
from app.services.attributes import validate_listing_attributes
from app.services.storage import get_storage_adapter

router = APIRouter(prefix="/listings", tags=["Listings"])

SortOption = Literal["newest", "price_asc", "price_desc", "nearest"]


def _encode_cursor(payload: dict[str, Any]) -> str:
    raw = json.dumps(payload, separators=(",", ":"), default=str).encode("utf-8")
    return base64.urlsafe_b64encode(raw).decode("ascii")


def _decode_cursor(cursor: str) -> dict[str, Any]:
    try:
        raw = base64.urlsafe_b64decode(cursor.encode("ascii"))
        data = json.loads(raw.decode("utf-8"))
        if not isinstance(data, dict):
            raise ValueError("Cursor is not a JSON object")
        return data
    except Exception as exc:
        raise AppError("invalid_cursor", "Invalid pagination cursor.", status_code=400) from exc


def _haversine_sql(lat: float, lng: float) -> Any:
    """SQL expression for Haversine great-circle distance in kilometers."""
    lat_rad = func.radians(lat)
    lng_rad = func.radians(lng)
    col_lat = func.radians(Listing.lat)
    col_lng = func.radians(Listing.lng)
    inner = func.cos(lat_rad) * func.cos(col_lat) * func.cos(col_lng - lng_rad) + func.sin(
        lat_rad
    ) * func.sin(col_lat)
    clamped = func.greatest(-1.0, func.least(1.0, inner))
    return case(
        (and_(Listing.lat.is_not(None), Listing.lng.is_not(None)), 6371.0 * func.acos(clamped)),
        else_=literal(999999.0),
    )


def _serialize_summary(
    listing: Listing,
    *,
    favorited_ids: set[uuid.UUID],
    distance_km: float | None = None,
) -> ListingSummaryOut:
    images = list(listing.images or [])
    cover = next((img for img in images if img.is_cover), images[0] if images else None)
    dist = None
    if distance_km is not None and distance_km < 900000:
        dist = round(float(distance_km), 1)
    return ListingSummaryOut(
        id=listing.id,
        seller_id=listing.seller_id,
        category_id=listing.category_id,
        category_name=listing.category.name if listing.category else "Other",
        category_slug=listing.category.slug if listing.category else "other",
        subcategory_id=listing.subcategory_id,
        subcategory_name=listing.subcategory.name if listing.subcategory else None,
        title=listing.title,
        price=listing.price,
        currency=listing.currency,
        negotiable=listing.negotiable,
        condition=listing.condition,
        brand=listing.brand,
        size=listing.size,
        city=listing.city,
        region=listing.region,
        status=listing.status,
        is_featured=listing.is_featured,
        cover_image_url=cover.url if cover else None,
        cover_thumbnail_url=cover.thumbnail_url if cover else None,
        images_count=len(images),
        views_count=listing.views_count,
        is_favorited=listing.id in favorited_ids,
        distance_km=dist,
        created_at=listing.created_at,
        expires_at=listing.expires_at,
    )


def _serialize_detail(
    listing: Listing,
    *,
    viewer: User | None,
    is_favorited: bool,
) -> ListingDetailOut:
    settings = get_settings()
    summary = _serialize_summary(
        listing,
        favorited_ids={listing.id} if is_favorited else set(),
    )
    is_owner_or_admin = viewer is not None and (
        viewer.id == listing.seller_id or viewer.role == "admin"
    )
    return ListingDetailOut(
        **summary.model_dump(),
        description=listing.description,
        quantity=listing.quantity,
        attributes=listing.attributes or {},
        lat=listing.lat,
        lng=listing.lng,
        contact_name=listing.contact_name,
        preferred_contact=listing.preferred_contact,
        has_phone=bool(listing.contact_phone),
        has_whatsapp=bool(listing.whatsapp_handle),
        has_telegram=bool(listing.telegram_handle),
        contact_phone=listing.contact_phone if is_owner_or_admin else None,
        whatsapp_handle=listing.whatsapp_handle if is_owner_or_admin else None,
        telegram_handle=listing.telegram_handle if is_owner_or_admin else None,
        images=[ListingImageOut.model_validate(img) for img in (listing.images or [])],
        seller=UserPublicOut.model_validate(listing.seller),
        updated_at=listing.updated_at,
        share_url=f"{settings.api_public_url.rstrip('/')}/share/listing/{listing.id}",
    )


async def _load_attribute_definitions(
    db: AsyncSession,
    category_id: uuid.UUID,
    subcategory_id: uuid.UUID | None,
) -> list[CategoryAttribute]:
    cat_ids = [category_id]
    if subcategory_id is not None:
        cat_ids.append(subcategory_id)
    res = await db.execute(
        select(CategoryAttribute)
        .where(CategoryAttribute.category_id.in_(cat_ids))
        .order_by(CategoryAttribute.sort_order)
    )
    # Deduplicate by key (subcategory overrides parent)
    by_key: dict[str, CategoryAttribute] = {}
    for attr in res.scalars().all():
        if attr.key not in by_key or attr.category_id == subcategory_id:
            by_key[attr.key] = attr
    return list(by_key.values())


async def _attach_images(
    db: AsyncSession,
    listing: Listing,
    image_ids: list[uuid.UUID],
    owner_id: uuid.UUID,
    is_admin: bool,
) -> None:
    settings = get_settings()
    if len(image_ids) > settings.max_images_per_listing:
        raise AppError(
            "max_images_exceeded",
            f"Maximum {settings.max_images_per_listing} images allowed per listing.",
            status_code=400,
        )

    # Fetch currently attached images so removed ones get deleted cleanly
    current_imgs = list(
        (await db.execute(select(ListingImage).where(ListingImage.listing_id == listing.id)))
        .scalars()
        .all()
    )
    keep_set = set(image_ids)
    adapter = get_storage_adapter()
    for img in current_imgs:
        if img.id not in keep_set:
            adapter.delete_object(img.storage_key)
            if img.thumbnail_key:
                adapter.delete_object(img.thumbnail_key)
            await db.delete(img)

    if not image_ids:
        return

    found = (
        (await db.execute(select(ListingImage).where(ListingImage.id.in_(image_ids))))
        .scalars()
        .all()
    )
    found_map = {img.id: img for img in found}
    for idx, img_id in enumerate(image_ids):
        attached_img: ListingImage | None = found_map.get(img_id)
        if attached_img is None:
            raise AppError("image_not_found", f"Image {img_id} not found.", status_code=404)
        if not is_admin and attached_img.uploader_id != owner_id:
            raise AppError("forbidden", "You cannot attach another user's uploaded image.", 403)
        if attached_img.listing_id is not None and attached_img.listing_id != listing.id:
            raise AppError(
                "image_in_use",
                "Image is already attached to another listing.",
                status_code=409,
            )
        attached_img.listing_id = listing.id
        attached_img.sort_order = idx
        attached_img.is_cover = idx == 0


@router.get("", response_model=CursorPage[ListingSummaryOut])
async def search_listings(
    q: str | None = Query(default=None, max_length=120),
    category_id: uuid.UUID | None = Query(default=None),
    category_slug: str | None = Query(default=None, max_length=80),
    subcategory_id: uuid.UUID | None = Query(default=None),
    price_min: Decimal | None = Query(default=None, ge=0),
    price_max: Decimal | None = Query(default=None, ge=0),
    city: str | None = Query(default=None, max_length=100),
    condition: Literal["new", "like_new", "used"] | None = Query(default=None),
    size: str | None = Query(default=None, max_length=80),
    negotiable: bool | None = Query(default=None),
    has_photos: bool | None = Query(default=None),
    seller_id: uuid.UUID | None = Query(default=None),
    attributes_json: str | None = Query(
        default=None,
        description='Optional JSON object of attribute filters, e.g. \'{"storage":"256GB"}\'',
    ),
    sort: SortOption = Query(default="newest"),
    lat: float | None = Query(default=None, ge=-90.0, le=90.0),
    lng: float | None = Query(default=None, ge=-180.0, le=180.0),
    cursor: str | None = Query(default=None),
    limit: int = Query(default=20, ge=1, le=50),
    viewer: User | None = Depends(get_optional_user),
    db: AsyncSession = Depends(get_db),
) -> CursorPage[ListingSummaryOut]:
    filters: list[Any] = [Listing.status == "active"]

    if category_slug and category_id is None:
        cat_id = await db.scalar(select(Category.id).where(Category.slug == category_slug))
        if cat_id is None:
            return CursorPage(items=[], next_cursor=None, has_more=False, total_estimate=0)
        category_id = cat_id

    if category_id is not None:
        filters.append(
            or_(Listing.category_id == category_id, Listing.subcategory_id == category_id)
        )
    if subcategory_id is not None:
        filters.append(Listing.subcategory_id == subcategory_id)
    if price_min is not None:
        filters.append(Listing.price >= price_min)
    if price_max is not None:
        filters.append(Listing.price <= price_max)
    if city:
        filters.append(Listing.city.ilike(f"%{city.strip()}%"))
    if condition:
        filters.append(Listing.condition == condition)
    if size:
        filters.append(
            or_(
                Listing.size.ilike(f"%{size.strip()}%"),
                Listing.attributes["size"].astext.ilike(f"%{size.strip()}%"),
            )
        )
    if negotiable is not None:
        filters.append(Listing.negotiable.is_(negotiable))
    if seller_id is not None:
        filters.append(Listing.seller_id == seller_id)
    if has_photos:
        filters.append(exists().where(ListingImage.listing_id == Listing.id))

    if attributes_json:
        try:
            parsed_attrs = json.loads(attributes_json)
            if isinstance(parsed_attrs, dict):
                cleaned_attrs = {k: v for k, v in parsed_attrs.items() if v is not None and v != ""}
                if cleaned_attrs:
                    filters.append(Listing.attributes.contains(cleaned_attrs))
        except json.JSONDecodeError as exc:
            raise AppError(
                "invalid_attributes_filter",
                "attributes_json must be valid JSON.",
                status_code=400,
            ) from exc

    if q and q.strip():
        query_text = q.strip()
        ts_query = func.websearch_to_tsquery("english", query_text)
        filters.append(
            or_(
                Listing.search_vector.op("@@")(ts_query),
                func.similarity(Listing.title, query_text) > 0.2,
                Listing.title.ilike(f"%{query_text}%"),
                Listing.brand.ilike(f"%{query_text}%"),
            )
        )

    total_estimate = await db.scalar(select(func.count(Listing.id)).where(*filters))

    use_nearest = sort == "nearest" and lat is not None and lng is not None
    dist_expr = (
        _haversine_sql(lat, lng)
        if use_nearest and lat is not None and lng is not None
        else literal(None)
    )

    cursor_filters: list[Any] = []
    if cursor:
        c = _decode_cursor(cursor)
        c_id = uuid.UUID(str(c["id"]))
        if sort == "price_asc":
            c_price = Decimal(str(c["price"]))
            cursor_filters.append(
                or_(
                    Listing.price > c_price,
                    and_(Listing.price == c_price, Listing.id > c_id),
                )
            )
        elif sort == "price_desc":
            c_price = Decimal(str(c["price"]))
            cursor_filters.append(
                or_(
                    Listing.price < c_price,
                    and_(Listing.price == c_price, Listing.id < c_id),
                )
            )
        elif use_nearest:
            c_dist = float(c["dist"])
            cursor_filters.append(
                or_(
                    dist_expr > c_dist,
                    and_(dist_expr == c_dist, Listing.id > c_id),
                )
            )
        else:
            c_ts = datetime.fromisoformat(str(c["created_at"]))
            cursor_filters.append(
                or_(
                    Listing.created_at < c_ts,
                    and_(Listing.created_at == c_ts, Listing.id < c_id),
                )
            )

    stmt = (
        select(Listing, dist_expr.label("distance_km"))
        .options(
            selectinload(Listing.category),
            selectinload(Listing.subcategory),
            selectinload(Listing.images),
        )
        .where(*filters, *cursor_filters)
    )

    if sort == "price_asc":
        stmt = stmt.order_by(Listing.price.asc(), Listing.id.asc())
    elif sort == "price_desc":
        stmt = stmt.order_by(Listing.price.desc(), Listing.id.desc())
    elif use_nearest:
        stmt = stmt.order_by(dist_expr.asc(), Listing.id.asc())
    else:
        stmt = stmt.order_by(Listing.created_at.desc(), Listing.id.desc())

    stmt = stmt.limit(limit + 1)
    raw_rows = list((await db.execute(stmt)).all())
    rows: list[tuple[Listing, float | None]] = [
        (cast(Listing, row[0]), cast(float | None, row[1])) for row in raw_rows
    ]
    has_more = len(rows) > limit
    page_rows = rows[:limit]

    favorited_ids: set[uuid.UUID] = set()
    if viewer is not None and page_rows:
        page_ids = [row[0].id for row in page_rows]
        fav_res = await db.execute(
            select(Favorite.listing_id).where(
                Favorite.user_id == viewer.id,
                Favorite.listing_id.in_(page_ids),
            )
        )
        favorited_ids = {r[0] for r in fav_res.all()}

    items = [
        _serialize_summary(
            listing_obj,
            favorited_ids=favorited_ids,
            distance_km=float(dist_val) if dist_val is not None else None,
        )
        for listing_obj, dist_val in page_rows
    ]

    next_cursor: str | None = None
    if has_more and page_rows:
        last_listing, last_dist = page_rows[-1]
        if sort in ("price_asc", "price_desc"):
            next_cursor = _encode_cursor(
                {"price": str(last_listing.price), "id": str(last_listing.id)}
            )
        elif use_nearest:
            next_cursor = _encode_cursor(
                {
                    "dist": float(last_dist) if last_dist is not None else 0.0,
                    "id": str(last_listing.id),
                }
            )
        else:
            next_cursor = _encode_cursor(
                {"created_at": last_listing.created_at.isoformat(), "id": str(last_listing.id)}
            )

    return CursorPage(
        items=items,
        next_cursor=next_cursor,
        has_more=has_more,
        total_estimate=int(total_estimate or 0),
    )


@router.get("/mine", response_model=list[ListingSummaryOut])
async def my_listings(
    status_filter: Literal["all", "draft", "active", "sold", "expired", "removed"] = Query(
        default="all", alias="status"
    ),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> list[ListingSummaryOut]:
    stmt = (
        select(Listing)
        .options(
            selectinload(Listing.category),
            selectinload(Listing.subcategory),
            selectinload(Listing.images),
        )
        .where(Listing.seller_id == current_user.id)
        .order_by(Listing.updated_at.desc())
    )
    if status_filter != "all":
        stmt = stmt.where(Listing.status == status_filter)
    listings = list((await db.execute(stmt)).scalars().all())
    return [_serialize_summary(item, favorited_ids=set()) for item in listings]


@router.post("", response_model=ListingDetailOut, status_code=status.HTTP_201_CREATED)
async def create_listing(
    payload: ListingCreateRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> ListingDetailOut:
    settings = get_settings()
    if settings.require_verified_email_to_post and not current_user.is_verified_email:
        raise AppError(
            "email_not_verified",
            "Please verify your email address before publishing listings.",
            status_code=403,
        )

    cat_res = await db.execute(select(Category).where(Category.id == payload.category_id))
    category = cat_res.scalar_one_or_none()
    if category is None or not category.is_active:
        raise AppError("invalid_category", "Selected category does not exist.", status_code=400)

    if payload.subcategory_id is not None:
        sub_res = await db.execute(select(Category).where(Category.id == payload.subcategory_id))
        sub = sub_res.scalar_one_or_none()
        if sub is None or sub.parent_id != category.id:
            raise AppError(
                "invalid_subcategory",
                "Selected subcategory does not belong to the chosen category.",
                status_code=400,
            )

    attr_defs = await _load_attribute_definitions(db, payload.category_id, payload.subcategory_id)
    cleaned_attrs = validate_listing_attributes(
        payload.attributes,
        attr_defs,
        strict_required=(payload.status == "active"),
    )

    size_value = payload.size
    if not size_value and isinstance(cleaned_attrs.get("size"), str):
        size_value = cleaned_attrs["size"]

    listing = Listing(
        seller_id=current_user.id,
        category_id=payload.category_id,
        subcategory_id=payload.subcategory_id,
        title=payload.title.strip(),
        description=payload.description.strip(),
        price=payload.price,
        currency=payload.currency.upper().strip(),
        negotiable=payload.negotiable,
        condition=payload.condition,
        quantity=payload.quantity,
        brand=payload.brand.strip() if payload.brand else None,
        size=size_value.strip() if size_value else None,
        attributes=cleaned_attrs,
        city=payload.city.strip(),
        region=payload.region.strip() if payload.region else None,
        lat=payload.lat,
        lng=payload.lng,
        contact_name=payload.contact_name.strip(),
        contact_phone=payload.contact_phone.strip() if payload.contact_phone else None,
        whatsapp_handle=payload.whatsapp_handle.strip() if payload.whatsapp_handle else None,
        telegram_handle=payload.telegram_handle.strip() if payload.telegram_handle else None,
        preferred_contact=payload.preferred_contact,
        status=payload.status,
        expires_at=datetime.now(UTC) + timedelta(days=settings.default_listing_expiry_days),
    )
    db.add(listing)
    await db.flush()

    if payload.image_ids:
        await _attach_images(
            db,
            listing,
            payload.image_ids,
            current_user.id,
            current_user.role == "admin",
        )

    await db.commit()

    fresh = await _fetch_listing_detail_or_404(db, listing.id)
    return _serialize_detail(fresh, viewer=current_user, is_favorited=False)


async def _fetch_listing_detail_or_404(db: AsyncSession, listing_id: uuid.UUID) -> Listing:
    stmt = (
        select(Listing)
        .options(
            selectinload(Listing.seller),
            selectinload(Listing.category),
            selectinload(Listing.subcategory),
            selectinload(Listing.images),
        )
        .where(Listing.id == listing_id)
    )
    listing = (await db.execute(stmt)).scalar_one_or_none()
    if listing is None:
        raise AppError("listing_not_found", "Listing not found.", status_code=404)
    return listing


@router.get("/{listing_id}", response_model=ListingDetailOut)
async def get_listing(
    listing_id: uuid.UUID,
    viewer: User | None = Depends(get_optional_user),
    db: AsyncSession = Depends(get_db),
) -> ListingDetailOut:
    listing = await _fetch_listing_detail_or_404(db, listing_id)
    is_owner_or_admin = viewer is not None and (
        viewer.id == listing.seller_id or viewer.role == "admin"
    )
    if listing.status in ("draft", "removed") and not is_owner_or_admin:
        raise AppError("listing_not_found", "Listing not found.", status_code=404)

    if not is_owner_or_admin and listing.status == "active":
        listing.views_count += 1
        await db.commit()
        await db.refresh(listing)

    is_favorited = False
    if viewer is not None:
        fav = await db.execute(
            select(Favorite).where(
                Favorite.user_id == viewer.id,
                Favorite.listing_id == listing.id,
            )
        )
        is_favorited = fav.scalar_one_or_none() is not None

    return _serialize_detail(listing, viewer=viewer, is_favorited=is_favorited)


@router.get("/{listing_id}/similar", response_model=list[ListingSummaryOut])
async def get_similar_listings(
    listing_id: uuid.UUID,
    limit: int = Query(default=6, ge=1, le=12),
    viewer: User | None = Depends(get_optional_user),
    db: AsyncSession = Depends(get_db),
) -> list[ListingSummaryOut]:
    base_res = await db.execute(select(Listing).where(Listing.id == listing_id))
    base = base_res.scalar_one_or_none()
    if base is None:
        raise AppError("listing_not_found", "Listing not found.", status_code=404)

    stmt = (
        select(Listing)
        .options(
            selectinload(Listing.category),
            selectinload(Listing.subcategory),
            selectinload(Listing.images),
        )
        .where(
            Listing.id != base.id,
            Listing.status == "active",
            Listing.category_id == base.category_id,
        )
        .order_by(
            case((Listing.city == base.city, 0), else_=1),
            Listing.created_at.desc(),
        )
        .limit(limit)
    )
    similar = list((await db.execute(stmt)).scalars().all())
    favorited_ids: set[uuid.UUID] = set()
    if viewer is not None and similar:
        fav_res = await db.execute(
            select(Favorite.listing_id).where(
                Favorite.user_id == viewer.id,
                Favorite.listing_id.in_([s.id for s in similar]),
            )
        )
        favorited_ids = {r[0] for r in fav_res.all()}
    return [_serialize_summary(item, favorited_ids=favorited_ids) for item in similar]


@router.patch("/{listing_id}", response_model=ListingDetailOut)
async def update_listing(
    listing_id: uuid.UUID,
    payload: ListingUpdateRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> ListingDetailOut:
    listing = await _fetch_listing_detail_or_404(db, listing_id)
    if listing.seller_id != current_user.id and current_user.role != "admin":
        raise AppError("forbidden", "You can only edit your own listings.", status_code=403)
    if listing.status == "removed" and current_user.role != "admin":
        raise AppError("forbidden", "Removed listings cannot be edited.", status_code=403)

    updates = payload.model_dump(exclude_unset=True)
    image_ids = updates.pop("image_ids", None)
    new_category_id = updates.get("category_id", listing.category_id)
    new_subcategory_id = updates.get("subcategory_id", listing.subcategory_id)

    if "category_id" in updates or "subcategory_id" in updates or "attributes" in updates:
        target_attrs = updates.get("attributes", listing.attributes or {})
        target_status = updates.get("status", listing.status)
        attr_defs = await _load_attribute_definitions(db, new_category_id, new_subcategory_id)
        updates["attributes"] = validate_listing_attributes(
            target_attrs,
            attr_defs,
            strict_required=(target_status == "active"),
        )

    for key, val in updates.items():
        if isinstance(val, str):
            val = val.strip()
        setattr(listing, key, val)

    if image_ids is not None:
        await _attach_images(
            db,
            listing,
            image_ids,
            listing.seller_id,
            current_user.role == "admin",
        )

    await db.commit()
    fresh = await _fetch_listing_detail_or_404(db, listing.id)
    return _serialize_detail(fresh, viewer=current_user, is_favorited=False)


@router.post("/{listing_id}/mark-sold", response_model=ListingDetailOut)
async def mark_listing_sold(
    listing_id: uuid.UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> ListingDetailOut:
    listing = await _fetch_listing_detail_or_404(db, listing_id)
    if listing.seller_id != current_user.id and current_user.role != "admin":
        raise AppError("forbidden", "Only the seller can mark this listing as sold.", 403)
    listing.status = "sold"
    await db.commit()
    fresh = await _fetch_listing_detail_or_404(db, listing.id)
    return _serialize_detail(fresh, viewer=current_user, is_favorited=False)


@router.post("/{listing_id}/renew", response_model=ListingDetailOut)
async def renew_listing(
    listing_id: uuid.UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> ListingDetailOut:
    listing = await _fetch_listing_detail_or_404(db, listing_id)
    if listing.seller_id != current_user.id and current_user.role != "admin":
        raise AppError("forbidden", "Only the seller can renew this listing.", 403)
    if listing.status == "removed":
        raise AppError("forbidden", "Removed listings cannot be renewed.", 403)

    settings = get_settings()
    listing.expires_at = datetime.now(UTC) + timedelta(days=settings.default_listing_expiry_days)
    if listing.status in ("expired", "sold"):
        listing.status = "active"
    await db.commit()
    fresh = await _fetch_listing_detail_or_404(db, listing.id)
    return _serialize_detail(fresh, viewer=current_user, is_favorited=False)


@router.post("/{listing_id}/reveal-contact", response_model=ContactRevealOut)
async def reveal_listing_contact(
    listing_id: uuid.UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> ContactRevealOut:
    """Return seller phone / WhatsApp / Telegram ONLY to authenticated users on explicit tap."""
    settings = get_settings()
    rate_limiter.check(
        key=f"reveal_contact:{current_user.id}",
        limit=settings.contact_reveal_limit_per_hour,
        window_seconds=3600,
    )
    listing = await _fetch_listing_detail_or_404(db, listing_id)
    if listing.status in ("draft", "removed") and listing.seller_id != current_user.id:
        raise AppError("listing_not_found", "Listing not found.", status_code=404)

    return ContactRevealOut(
        listing_id=listing.id,
        contact_name=listing.contact_name,
        contact_phone=listing.contact_phone,
        whatsapp_handle=listing.whatsapp_handle,
        telegram_handle=listing.telegram_handle,
        preferred_contact=listing.preferred_contact,
    )


@router.delete("/{listing_id}", response_model=MessageResponse)
async def delete_listing(
    listing_id: uuid.UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> MessageResponse:
    listing = await _fetch_listing_detail_or_404(db, listing_id)
    if listing.seller_id != current_user.id and current_user.role != "admin":
        raise AppError("forbidden", "You can only delete your own listings.", status_code=403)

    adapter = get_storage_adapter()
    for img in list(listing.images or []):
        adapter.delete_object(img.storage_key)
        if img.thumbnail_key:
            adapter.delete_object(img.thumbnail_key)

    await db.delete(listing)
    await db.commit()
    return MessageResponse(message="Listing and associated images deleted.")

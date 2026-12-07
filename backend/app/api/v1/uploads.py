import uuid

from fastapi import APIRouter, Depends, Request, status
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import get_current_user
from app.core.config import get_settings
from app.core.errors import AppError
from app.db.session import get_db
from app.models.listing import Listing, ListingImage
from app.models.user import User
from app.schemas.common import MessageResponse
from app.schemas.upload import (
    CompleteUploadRequest,
    CompleteUploadResponse,
    PresignUploadRequest,
    PresignUploadResponse,
)
from app.services.storage import (
    LocalDiskStorageAdapter,
    build_storage_key,
    get_storage_adapter,
    validate_and_generate_thumbnail,
)

router = APIRouter(prefix="/uploads", tags=["Uploads"])


@router.post("/presign", response_model=PresignUploadResponse)
async def presign_upload(
    payload: PresignUploadRequest,
    current_user: User = Depends(get_current_user),
) -> PresignUploadResponse:
    settings = get_settings()
    if payload.size_bytes > settings.max_image_size_bytes:
        raise AppError(
            code="file_too_large",
            message=(
                "Image exceeds max allowed size of "
                f"{settings.max_image_size_bytes // (1024 * 1024)} MB."
            ),
            status_code=413,
        )

    storage_key = build_storage_key(payload.purpose, current_user.id, payload.content_type)
    adapter = get_storage_adapter()
    target = adapter.create_presigned_upload(
        storage_key=storage_key,
        content_type=payload.content_type,
        size_bytes=payload.size_bytes,
    )
    return PresignUploadResponse(
        upload_url=target.upload_url,
        method=target.method,
        headers=target.headers,
        storage_key=target.storage_key,
        expires_in_seconds=target.expires_in_seconds,
    )


@router.put("/local/{token}", response_model=MessageResponse)
async def local_direct_upload(token: str, request: Request) -> MessageResponse:
    """Signed local upload receiver mirroring S3/R2 presigned PUT in development."""
    adapter = get_storage_adapter()
    if not isinstance(adapter, LocalDiskStorageAdapter):
        raise AppError("unsupported_upload_target", "Local uploads are disabled.", status_code=400)

    claims = adapter.verify_local_token(token)
    storage_key = str(claims["key"])
    content_type = str(claims["ct"])
    max_bytes = int(claims["max"])

    body = await request.body()
    settings = get_settings()
    hard_limit = min(max_bytes + 1024, settings.max_image_size_bytes)
    if len(body) == 0:
        raise AppError("empty_file", "Upload payload cannot be empty.", status_code=400)
    if len(body) > hard_limit:
        raise AppError("file_too_large", "Uploaded file exceeds presigned size.", status_code=413)

    adapter.put_bytes(storage_key, body, content_type)
    return MessageResponse(message="Upload stored.")


@router.post(
    "/complete",
    response_model=CompleteUploadResponse,
    status_code=status.HTTP_201_CREATED,
)
async def complete_upload(
    payload: CompleteUploadRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> CompleteUploadResponse:
    settings = get_settings()
    # Ensure caller owns the storage key namespace
    expected_prefix = f"{payload.purpose}/{current_user.id}/"
    if not payload.storage_key.startswith(expected_prefix):
        raise AppError("forbidden", "You do not own this upload key.", status_code=403)

    if payload.listing_id is not None:
        listing_res = await db.execute(select(Listing).where(Listing.id == payload.listing_id))
        listing = listing_res.scalar_one_or_none()
        if listing is None:
            raise AppError("listing_not_found", "Listing not found.", status_code=404)
        if listing.seller_id != current_user.id and current_user.role != "admin":
            raise AppError("forbidden", "Not allowed to add images to this listing.", 403)
        existing_count = await db.scalar(
            select(func.count(ListingImage.id)).where(ListingImage.listing_id == listing.id)
        )
        if int(existing_count or 0) >= settings.max_images_per_listing:
            raise AppError(
                "max_images_exceeded",
                f"A listing can have at most {settings.max_images_per_listing} images.",
                status_code=400,
            )

    adapter = get_storage_adapter()
    processed = validate_and_generate_thumbnail(
        adapter=adapter,
        storage_key=payload.storage_key,
        max_size_bytes=settings.max_image_size_bytes,
    )

    image_id: uuid.UUID | None = None
    if payload.purpose == "listing":
        sort_order = 0
        is_cover = False
        if payload.listing_id is not None:
            cnt = await db.scalar(
                select(func.count(ListingImage.id)).where(
                    ListingImage.listing_id == payload.listing_id
                )
            )
            sort_order = int(cnt or 0)
            is_cover = sort_order == 0

        img_row = ListingImage(
            listing_id=payload.listing_id,
            uploader_id=current_user.id,
            storage_key=processed.storage_key,
            thumbnail_key=processed.thumbnail_key,
            url=processed.url,
            thumbnail_url=processed.thumbnail_url,
            width=processed.width,
            height=processed.height,
            size_bytes=processed.size_bytes,
            content_type=processed.content_type,
            sort_order=sort_order,
            is_cover=is_cover,
        )
        db.add(img_row)
        await db.commit()
        await db.refresh(img_row)
        image_id = img_row.id

    return CompleteUploadResponse(
        id=image_id,
        storage_key=processed.storage_key,
        url=processed.url,
        thumbnail_url=processed.thumbnail_url,
        width=processed.width,
        height=processed.height,
        size_bytes=processed.size_bytes,
        content_type=processed.content_type,
    )


@router.delete("/images/{image_id}", response_model=MessageResponse)
async def delete_uploaded_image(
    image_id: uuid.UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> MessageResponse:
    result = await db.execute(select(ListingImage).where(ListingImage.id == image_id))
    image = result.scalar_one_or_none()
    if image is None:
        raise AppError("image_not_found", "Image not found.", status_code=404)
    if image.uploader_id != current_user.id and current_user.role != "admin":
        raise AppError("forbidden", "You do not own this image.", status_code=403)

    adapter = get_storage_adapter()
    adapter.delete_object(image.storage_key)
    if image.thumbnail_key:
        adapter.delete_object(image.thumbnail_key)

    listing_id = image.listing_id
    await db.delete(image)
    await db.flush()

    if listing_id is not None:
        remaining = (
            (
                await db.execute(
                    select(ListingImage)
                    .where(ListingImage.listing_id == listing_id)
                    .order_by(ListingImage.sort_order, ListingImage.created_at)
                )
            )
            .scalars()
            .all()
        )
        for idx, rem in enumerate(remaining):
            rem.sort_order = idx
            rem.is_cover = idx == 0

    await db.commit()
    return MessageResponse(message="Image deleted.")

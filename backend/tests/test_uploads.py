import io
from urllib.parse import urlparse

import pytest
from httpx import AsyncClient
from PIL import Image
from sqlalchemy.ext.asyncio import AsyncSession

from tests.conftest import register_and_auth, seed_test_categories


def _make_jpeg_bytes(width: int = 800, height: int = 600) -> bytes:
    buf = io.BytesIO()
    img = Image.new("RGB", (width, height), color=(15, 118, 110))
    img.save(buf, format="JPEG", quality=85)
    return buf.getvalue()


@pytest.mark.asyncio
async def test_presigned_upload_thumbnail_and_magic_byte_validation(
    client: AsyncClient,
    db_session: AsyncSession,
) -> None:
    cats = await seed_test_categories(db_session)
    user = await register_and_auth(client, email="uploader@example.com", full_name="Uploader")
    jpeg_bytes = _make_jpeg_bytes()

    # 1. Presign upload
    presign = await client.post(
        "/api/v1/uploads/presign",
        headers=user["headers"],
        json={
            "content_type": "image/jpeg",
            "size_bytes": len(jpeg_bytes),
            "filename": "photo.jpg",
            "purpose": "listing",
        },
    )
    assert presign.status_code == 200
    target = presign.json()
    upload_path = urlparse(target["upload_url"]).path

    # 2. Direct PUT to signed local upload URL
    put_resp = await client.put(upload_path, content=jpeg_bytes, headers=target["headers"])
    assert put_resp.status_code == 200

    # 3. Complete upload -> generates 480px WebP thumbnail & persists ListingImage
    comp = await client.post(
        "/api/v1/uploads/complete",
        headers=user["headers"],
        json={"storage_key": target["storage_key"], "purpose": "listing"},
    )
    assert comp.status_code == 201, comp.text
    uploaded = comp.json()
    assert uploaded["id"] is not None
    assert uploaded["width"] == 800
    assert uploaded["height"] == 600
    assert uploaded["thumbnail_url"].endswith("_thumb.webp")

    # 4. Attach image to listing and delete listing -> files removed
    create_resp = await client.post(
        "/api/v1/listings",
        headers=user["headers"],
        json={
            "category_id": str(cats["other"].id),
            "title": "Listing With Valid Photo",
            "description": "Testing complete image upload and thumbnail generation flow.",
            "price": "50.00",
            "city": "Austin",
            "contact_name": "Uploader",
            "image_ids": [uploaded["id"]],
        },
    )
    assert create_resp.status_code == 201
    listing_data = create_resp.json()
    assert len(listing_data["images"]) == 1
    assert listing_data["images"][0]["is_cover"] is True

    # 5. Fake non-image file claiming image/jpeg must be rejected on complete
    fake_bytes = b"this is definitely not a real jpeg file"
    bad_presign = await client.post(
        "/api/v1/uploads/presign",
        headers=user["headers"],
        json={
            "content_type": "image/jpeg",
            "size_bytes": len(fake_bytes),
            "filename": "evil.jpg",
            "purpose": "listing",
        },
    )
    assert bad_presign.status_code == 200
    bad_target = bad_presign.json()
    await client.put(
        urlparse(bad_target["upload_url"]).path,
        content=fake_bytes,
        headers=bad_target["headers"],
    )
    bad_complete = await client.post(
        "/api/v1/uploads/complete",
        headers=user["headers"],
        json={"storage_key": bad_target["storage_key"], "purpose": "listing"},
    )
    assert bad_complete.status_code == 400
    assert bad_complete.json()["error"]["code"] == "corrupt_image"

    # 6. Deleting listing cleans up files cleanly
    del_resp = await client.delete(
        f"/api/v1/listings/{listing_data['id']}", headers=user["headers"]
    )
    assert del_resp.status_code == 200

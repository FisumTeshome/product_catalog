from datetime import UTC, datetime, timedelta

import pytest
from httpx import AsyncClient
from sqlalchemy import update
from sqlalchemy.ext.asyncio import AsyncSession

from app.jobs.expire_listings import expire_overdue_listings
from app.models.listing import Listing
from tests.conftest import register_and_auth, seed_test_categories


@pytest.mark.asyncio
async def test_listing_validation_ownership_contact_reveal_and_og_share(
    client: AsyncClient,
    db_session: AsyncSession,
) -> None:
    cats = await seed_test_categories(db_session)
    seller = await register_and_auth(client, email="seller1@example.com", full_name="Seller One")
    other = await register_and_auth(client, email="other@example.com", full_name="Other User")

    # Invalid select attribute for electronics rejected with 422
    invalid_resp = await client.post(
        "/api/v1/listings",
        headers=seller["headers"],
        json={
            "category_id": str(cats["electronics"].id),
            "subcategory_id": str(cats["laptops-computers"].id),
            "title": "MacBook Air M2 13 inch",
            "description": "Great lightweight laptop in midnight blue color.",
            "price": "899.00",
            "condition": "like_new",
            "brand": "Apple",
            "attributes": {"storage": "999TB_INVALID"},
            "city": "Austin",
            "contact_name": "Seller One",
            "contact_phone": "+1-512-555-0111",
        },
    )
    assert invalid_resp.status_code == 422
    assert invalid_resp.json()["error"]["code"] == "invalid_attributes"

    # Valid listing creation
    create_resp = await client.post(
        "/api/v1/listings",
        headers=seller["headers"],
        json={
            "category_id": str(cats["electronics"].id),
            "subcategory_id": str(cats["laptops-computers"].id),
            "title": "MacBook Air M2 13 inch",
            "description": "Great lightweight laptop in midnight blue color with charger.",
            "price": "899.00",
            "negotiable": True,
            "condition": "like_new",
            "brand": "Apple",
            "attributes": {"storage": "512GB", "ram": "16GB", "warranty": True},
            "city": "Austin",
            "lat": 30.2672,
            "lng": -97.7431,
            "contact_name": "Seller One",
            "contact_phone": "+1-512-555-0111",
            "whatsapp_handle": "+1-512-555-0111",
            "preferred_contact": "whatsapp",
        },
    )
    assert create_resp.status_code == 201, create_resp.text
    listing = create_resp.json()
    listing_id = listing["id"]
    assert listing["contact_phone"] == "+1-512-555-0111"  # Owner sees own phone

    # Unauthenticated viewer does NOT receive phone number
    pub_resp = await client.get(f"/api/v1/listings/{listing_id}")
    assert pub_resp.status_code == 200
    pub_data = pub_resp.json()
    assert pub_data["has_phone"] is True
    assert pub_data["contact_phone"] is None
    assert pub_data["whatsapp_handle"] is None

    # Unauthenticated reveal-contact rejected
    unauth_reveal = await client.post(f"/api/v1/listings/{listing_id}/reveal-contact")
    assert unauth_reveal.status_code == 401

    # Authenticated buyer reveals phone number
    auth_reveal = await client.post(
        f"/api/v1/listings/{listing_id}/reveal-contact",
        headers=other["headers"],
    )
    assert auth_reveal.status_code == 200
    assert auth_reveal.json()["contact_phone"] == "+1-512-555-0111"

    # Ownership rules: other user cannot edit, mark-sold, renew, or delete
    for method, path, body in [
        ("PATCH", f"/api/v1/listings/{listing_id}", {"title": "Hijacked Title"}),
        ("POST", f"/api/v1/listings/{listing_id}/mark-sold", None),
        ("POST", f"/api/v1/listings/{listing_id}/renew", None),
        ("DELETE", f"/api/v1/listings/{listing_id}", None),
    ]:
        r = await client.request(method, path, headers=other["headers"], json=body)
        assert r.status_code == 403

    # Open Graph share link renders meta tags
    share_resp = await client.get(f"/share/listing/{listing_id}")
    assert share_resp.status_code == 200
    assert 'property="og:title"' in share_resp.text
    assert "MacBook Air M2" in share_resp.text

    # Auto-expiry job expires past-due listing; owner can renew it back to active
    await db_session.execute(
        update(Listing)
        .where(Listing.id == listing_id)
        .values(expires_at=datetime.now(UTC) - timedelta(days=1))
    )
    await db_session.commit()
    expired_count = await expire_overdue_listings(db_session)
    assert expired_count == 1

    renew_resp = await client.post(
        f"/api/v1/listings/{listing_id}/renew", headers=seller["headers"]
    )
    assert renew_resp.status_code == 200
    assert renew_resp.json()["status"] == "active"


@pytest.mark.asyncio
async def test_search_filters_haversine_and_cursor_pagination(
    client: AsyncClient,
    db_session: AsyncSession,
) -> None:
    cats = await seed_test_categories(db_session)
    seller = await register_and_auth(client, email="merchant@example.com", full_name="Merchant")

    items_to_create = [
        {
            "cat": "electronics",
            "title": "Sony Noise Cancelling Headphones",
            "price": "200.00",
            "city": "Austin",
            "lat": 30.2672,
            "lng": -97.7431,
            "condition": "like_new",
            "negotiable": True,
            "brand": "Sony",
        },
        {
            "cat": "clothes",
            "title": "Patagonia Fleece Jacket Size L",
            "price": "80.00",
            "city": "Seattle",
            "lat": 47.6062,
            "lng": -122.3321,
            "condition": "new",
            "negotiable": False,
            "brand": "Patagonia",
            "size": "L",
            "attributes": {"size": "L", "gender": "Men"},
        },
        {
            "cat": "electronics",
            "title": "Sony Mirrorless Camera Kit",
            "price": "950.00",
            "city": "San Antonio",
            "lat": 29.4241,
            "lng": -98.4936,
            "condition": "used",
            "negotiable": True,
            "brand": "Sony",
        },
    ]

    for item in items_to_create:
        resp = await client.post(
            "/api/v1/listings",
            headers=seller["headers"],
            json={
                "category_id": str(cats[item["cat"]].id),
                "title": item["title"],
                "description": f"Detailed description for {item['title']} ready for pickup.",
                "price": item["price"],
                "negotiable": item["negotiable"],
                "condition": item["condition"],
                "brand": item["brand"],
                "size": item.get("size"),
                "attributes": item.get("attributes", {}),
                "city": item["city"],
                "lat": item["lat"],
                "lng": item["lng"],
                "contact_name": "Merchant",
            },
        )
        assert resp.status_code == 201, resp.text

    # Full-text search + price filter
    fts_resp = await client.get("/api/v1/listings", params={"q": "Sony", "price_max": "500"})
    assert fts_resp.status_code == 200
    assert len(fts_resp.json()["items"]) == 1
    assert "Headphones" in fts_resp.json()["items"][0]["title"]

    # Size & condition filter
    size_resp = await client.get(
        "/api/v1/listings", params={"size": "L", "condition": "new", "negotiable": "false"}
    )
    assert size_resp.status_code == 200
    assert len(size_resp.json()["items"]) == 1
    assert "Patagonia" in size_resp.json()["items"][0]["title"]

    # Nearest Haversine sort from Austin (30.2672, -97.7431): Austin -> San Antonio -> Seattle
    near_resp = await client.get(
        "/api/v1/listings",
        params={"sort": "nearest", "lat": 30.2672, "lng": -97.7431},
    )
    assert near_resp.status_code == 200
    cities = [it["city"] for it in near_resp.json()["items"]]
    assert cities == ["Austin", "San Antonio", "Seattle"]

    # Cursor pagination with limit=2 should visit all 3 unique items cleanly
    p1 = await client.get("/api/v1/listings", params={"sort": "price_asc", "limit": 2})
    assert p1.status_code == 200
    d1 = p1.json()
    assert len(d1["items"]) == 2
    assert d1["has_more"] is True
    assert d1["next_cursor"] is not None

    p2 = await client.get(
        "/api/v1/listings",
        params={"sort": "price_asc", "limit": 2, "cursor": d1["next_cursor"]},
    )
    assert p2.status_code == 200
    d2 = p2.json()
    assert len(d2["items"]) == 1
    assert d2["has_more"] is False
    all_ids = [i["id"] for i in d1["items"]] + [i["id"] for i in d2["items"]]
    assert len(set(all_ids)) == 3

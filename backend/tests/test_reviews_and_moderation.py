import pytest
from httpx import AsyncClient
from sqlalchemy import update
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.user import User
from tests.conftest import register_and_auth, seed_test_categories


@pytest.mark.asyncio
async def test_reviews_after_sale_and_admin_moderation(
    client: AsyncClient,
    db_session: AsyncSession,
) -> None:
    cats = await seed_test_categories(db_session)
    seller = await register_and_auth(client, email="rev_seller@example.com", full_name="Rev Seller")
    buyer = await register_and_auth(client, email="rev_buyer@example.com", full_name="Rev Buyer")
    bystander = await register_and_auth(
        client, email="bystander@example.com", full_name="Bystander"
    )
    await register_and_auth(client, email="admin@example.com", full_name="Mod Admin")

    # Promote admin in DB
    await db_session.execute(
        update(User).where(User.email == "admin@example.com").values(role="admin")
    )
    await db_session.commit()

    # Non-admin blocked from /admin/*
    forbidden_admin = await client.get("/api/v1/admin/stats", headers=buyer["headers"])
    assert forbidden_admin.status_code == 403

    listing_resp = await client.post(
        "/api/v1/listings",
        headers=seller["headers"],
        json={
            "category_id": str(cats["furniture"].id),
            "title": "Oak Coffee Table",
            "description": "Minimalist solid oak coffee table in great condition.",
            "price": "180.00",
            "city": "Portland",
            "contact_name": "Rev Seller",
        },
    )
    listing_id = listing_resp.json()["id"]

    # Buyer chats with seller
    await client.post(
        "/api/v1/conversations",
        headers=buyer["headers"],
        json={"listing_id": listing_id, "initial_message": "I'll take it!"},
    )

    # Cannot review while listing is still active
    early_rev = await client.post(
        f"/api/v1/listings/{listing_id}/reviews",
        headers=buyer["headers"],
        json={"rating": 5, "comment": "Too early"},
    )
    assert early_rev.status_code == 400

    # Mark sold
    sold_resp = await client.post(
        f"/api/v1/listings/{listing_id}/mark-sold", headers=seller["headers"]
    )
    assert sold_resp.status_code == 200

    # Bystander who never chatted cannot review
    bystander_rev = await client.post(
        f"/api/v1/listings/{listing_id}/reviews",
        headers=bystander["headers"],
        json={"rating": 1, "comment": "Fake review"},
    )
    assert bystander_rev.status_code == 403

    # Eligible buyer submits 5-star review
    rev_resp = await client.post(
        f"/api/v1/listings/{listing_id}/reviews",
        headers=buyer["headers"],
        json={"rating": 5, "comment": "Smooth local pickup, exact match!"},
    )
    assert rev_resp.status_code == 201

    # Seller profile reflects updated rating_avg and rating_count
    prof = await client.get(f"/api/v1/users/{seller['user']['id']}")
    assert prof.status_code == 200
    assert prof.json()["rating_avg"] == 5.0
    assert prof.json()["rating_count"] == 1

    # Bystander reports listing -> Admin resolves report and removes listing
    rep_resp = await client.post(
        "/api/v1/reports",
        headers=bystander["headers"],
        json={
            "target_type": "listing",
            "target_id": listing_id,
            "reason": "spam_or_duplicate",
            "details": "Duplicate post",
        },
    )
    assert rep_resp.status_code == 201
    report_id = rep_resp.json()["id"]

    # Re-login admin so JWT carries role=admin
    admin_login = await client.post(
        "/api/v1/auth/login",
        json={"email": "admin@example.com", "password": "StrongPass123!"},
    )
    admin_headers = {"Authorization": f"Bearer {admin_login.json()['access_token']}"}

    stats_resp = await client.get("/api/v1/admin/stats", headers=admin_headers)
    assert stats_resp.status_code == 200
    assert stats_resp.json()["open_reports"] == 1

    resolve_resp = await client.post(
        f"/api/v1/admin/reports/{report_id}/resolve",
        headers=admin_headers,
        json={"status": "resolved", "resolution_note": "Removed", "remove_listing": True},
    )
    assert resolve_resp.status_code == 200
    assert resolve_resp.json()["status"] == "resolved"

    # Favorites & Device Tokens sanity check
    dev_resp = await client.post(
        "/api/v1/notifications/device-tokens",
        headers=buyer["headers"],
        json={"token": "fcm-demo-token-1234567890", "platform": "android"},
    )
    assert dev_resp.status_code == 201

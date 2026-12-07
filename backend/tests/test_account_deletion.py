import pytest
from httpx import AsyncClient
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.listing import Listing
from app.models.user import User
from tests.conftest import register_and_auth, seed_test_categories


@pytest.mark.asyncio
async def test_in_app_account_deletion_anonymizes_and_revokes(
    client: AsyncClient,
    db_session: AsyncSession,
) -> None:
    cats = await seed_test_categories(db_session)
    user = await register_and_auth(client, email="delete_me@example.com", full_name="Jane Doe")

    # Create an active listing owned by this user
    listing_resp = await client.post(
        "/api/v1/listings",
        headers=user["headers"],
        json={
            "category_id": str(cats["accessories"].id),
            "title": "Leather Messenger Bag",
            "description": "Handcrafted full-grain leather bag with brass clasps.",
            "price": "120.00",
            "city": "Chicago",
            "contact_name": "Jane Doe",
            "contact_phone": "+1-312-555-0199",
        },
    )
    assert listing_resp.status_code == 201
    listing_id = listing_resp.json()["id"]

    # Wrong password rejected
    bad_del = await client.request(
        "DELETE",
        "/api/v1/users/me",
        headers=user["headers"],
        json={"password": "WrongPassword!"},
    )
    assert bad_del.status_code == 403

    # Valid password deletes & anonymizes account
    ok_del = await client.request(
        "DELETE",
        "/api/v1/users/me",
        headers=user["headers"],
        json={"password": "StrongPass123!", "reason": "No longer needed"},
    )
    assert ok_del.status_code == 200

    # Access token and refresh token are no longer accepted
    me_after = await client.get("/api/v1/users/me", headers=user["headers"])
    assert me_after.status_code == 401

    ref_after = await client.post(
        "/api/v1/auth/refresh", json={"refresh_token": user["refresh_token"]}
    )
    assert ref_after.status_code == 401

    # Database record is anonymized and listing removed + contact scrubbed
    db_user = (
        await db_session.execute(select(User).where(User.id == user["user"]["id"]))
    ).scalar_one()
    assert db_user.is_deleted is True
    assert db_user.full_name == "Deleted User"
    assert db_user.phone is None
    assert db_user.email.endswith("@deleted.local")

    db_listing = (
        await db_session.execute(select(Listing).where(Listing.id == listing_id))
    ).scalar_one()
    assert db_listing.status == "removed"
    assert db_listing.contact_phone is None

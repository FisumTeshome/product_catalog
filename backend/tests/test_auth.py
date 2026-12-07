import re

import pytest
from httpx import AsyncClient

from app.core.config import get_settings
from app.services.email import ConsoleEmailProvider, get_email_provider
from tests.conftest import register_and_auth


@pytest.mark.asyncio
async def test_health_and_security_headers(client: AsyncClient) -> None:
    resp = await client.get("/health")
    assert resp.status_code == 200
    body = resp.json()
    assert body["status"] == "ok"
    assert body["database"] == "connected"
    assert resp.headers["x-content-type-options"] == "nosniff"
    assert resp.headers["x-frame-options"] == "DENY"
    assert "content-security-policy" in resp.headers
    assert "x-request-id" in resp.headers


@pytest.mark.asyncio
async def test_register_login_refresh_rotation_and_replay_detection(client: AsyncClient) -> None:
    auth = await register_and_auth(client, email="alice@example.com", full_name="Alice Seller")
    assert auth["user"]["email"] == "alice@example.com"
    assert auth["user"]["is_verified_email"] is False

    # Duplicate email returns consistent error envelope
    dup = await client.post(
        "/api/v1/auth/register",
        json={"email": "alice@example.com", "password": "StrongPass123!", "full_name": "Alice 2"},
    )
    assert dup.status_code == 409
    assert dup.json()["error"]["code"] == "email_taken"

    # Wrong password rejected
    bad_login = await client.post(
        "/api/v1/auth/login",
        json={"email": "alice@example.com", "password": "WrongPassword!"},
    )
    assert bad_login.status_code == 401
    assert bad_login.json()["error"]["code"] == "invalid_credentials"

    # Refresh token rotation succeeds once
    old_refresh = auth["refresh_token"]
    refreshed = await client.post("/api/v1/auth/refresh", json={"refresh_token": old_refresh})
    assert refreshed.status_code == 200
    new_refresh = refreshed.json()["refresh_token"]
    assert new_refresh != old_refresh

    # Replaying the rotated old refresh token triggers reuse detection & revokes the family
    replay = await client.post("/api/v1/auth/refresh", json={"refresh_token": old_refresh})
    assert replay.status_code == 401
    assert replay.json()["error"]["code"] == "refresh_token_reused"

    # Even the newer token in the same family is now revoked
    revoked_new = await client.post("/api/v1/auth/refresh", json={"refresh_token": new_refresh})
    assert revoked_new.status_code == 401


@pytest.mark.asyncio
async def test_email_verification_and_password_reset_flow(client: AsyncClient) -> None:
    provider = get_email_provider()
    assert isinstance(provider, ConsoleEmailProvider)
    provider.sent_messages.clear()

    auth = await register_and_auth(client, email="bob@example.com", full_name="Bob Buyer")
    assert len(provider.sent_messages) == 1
    verify_body = provider.sent_messages[-1]["body"]
    code_match = re.search(r"code/token:\n(\d{6})", verify_body)
    assert code_match is not None
    code = code_match.group(1)

    verify_resp = await client.post("/api/v1/auth/verify-email", json={"token": code})
    assert verify_resp.status_code == 200

    me_resp = await client.get("/api/v1/users/me", headers=auth["headers"])
    assert me_resp.status_code == 200
    assert me_resp.json()["is_verified_email"] is True

    # Forgot password -> reset password
    forgot_resp = await client.post(
        "/api/v1/auth/forgot-password", json={"email": "bob@example.com"}
    )
    assert forgot_resp.status_code == 200
    reset_body = provider.sent_messages[-1]["body"]
    token_match = re.search(r"Reset token: ([^\s]+)", reset_body)
    assert token_match is not None
    reset_token = token_match.group(1)

    reset_resp = await client.post(
        "/api/v1/auth/reset-password",
        json={"token": reset_token, "new_password": "BrandNewPassword123!"},
    )
    assert reset_resp.status_code == 200

    # Old refresh token must be revoked after password reset
    old_ref = await client.post(
        "/api/v1/auth/refresh", json={"refresh_token": auth["refresh_token"]}
    )
    assert old_ref.status_code == 401

    # New password works
    login_resp = await client.post(
        "/api/v1/auth/login",
        json={"email": "bob@example.com", "password": "BrandNewPassword123!"},
    )
    assert login_resp.status_code == 200


@pytest.mark.asyncio
async def test_auth_rate_limiting(client: AsyncClient) -> None:
    limit = get_settings().auth_rate_limit_per_minute
    for _ in range(limit):
        resp = await client.post(
            "/api/v1/auth/login",
            json={"email": "nobody@example.com", "password": "wrong"},
        )
        assert resp.status_code == 401
    blocked = await client.post(
        "/api/v1/auth/login",
        json={"email": "nobody@example.com", "password": "wrong"},
    )
    assert blocked.status_code == 429
    assert blocked.json()["error"]["code"] == "rate_limited"


def test_neon_database_url_normalization() -> None:
    from app.core.config import Settings

    normalized = Settings.normalize_async_pg_url(
        "postgresql://user:pass@ep-cool-pooler.eu-central-1.aws.neon.tech/neondb"
        "?sslmode=require&channel_binding=require"
    )
    assert normalized == (
        "postgresql+asyncpg://user:pass@ep-cool-pooler.eu-central-1.aws.neon.tech/neondb"
        "?ssl=require"
    )

import uuid
from typing import Annotated

from fastapi import Depends, Header, Request
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import get_settings
from app.core.errors import AppError
from app.core.rate_limit import rate_limiter
from app.core.security import decode_access_token
from app.db.session import get_db
from app.models.user import User


def get_client_ip(request: Request) -> str:
    forwarded = request.headers.get("x-forwarded-for")
    if forwarded:
        return forwarded.split(",")[0].strip()
    return request.client.host if request.client else "unknown"


def rate_limit_auth(request: Request) -> None:
    settings = get_settings()
    ip = get_client_ip(request)
    rate_limiter.check(
        key=f"auth:{ip}:{request.url.path}",
        limit=settings.auth_rate_limit_per_minute,
        window_seconds=60,
    )


async def _load_user_from_token(token: str, db: AsyncSession) -> User:
    payload = decode_access_token(token)
    try:
        user_id = uuid.UUID(str(payload["sub"]))
    except ValueError as exc:
        raise AppError("invalid_token", "Invalid subject claim.", status_code=401) from exc

    result = await db.execute(select(User).where(User.id == user_id))
    user = result.scalar_one_or_none()
    if user is None or user.is_deleted:
        raise AppError("unauthorized", "User account no longer exists.", status_code=401)
    if user.is_banned:
        raise AppError("account_banned", "This account has been suspended.", status_code=403)
    return user


async def get_current_user(
    authorization: Annotated[str | None, Header()] = None,
    db: AsyncSession = Depends(get_db),
) -> User:
    if not authorization or not authorization.lower().startswith("bearer "):
        raise AppError("unauthorized", "Missing Bearer access token.", status_code=401)
    token = authorization.split(" ", 1)[1].strip()
    return await _load_user_from_token(token, db)


async def get_optional_user(
    authorization: Annotated[str | None, Header()] = None,
    db: AsyncSession = Depends(get_db),
) -> User | None:
    if not authorization or not authorization.lower().startswith("bearer "):
        return None
    token = authorization.split(" ", 1)[1].strip()
    try:
        return await _load_user_from_token(token, db)
    except AppError:
        return None


async def require_admin(current_user: User = Depends(get_current_user)) -> User:
    if current_user.role != "admin":
        raise AppError("forbidden", "Administrator privileges are required.", status_code=403)
    return current_user

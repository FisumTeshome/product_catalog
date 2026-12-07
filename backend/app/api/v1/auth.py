import uuid
from datetime import UTC, datetime, timedelta

from fastapi import APIRouter, Depends, Request, status
from sqlalchemy import select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import get_client_ip, get_current_user, rate_limit_auth
from app.core.config import get_settings
from app.core.errors import AppError
from app.core.security import (
    create_access_token,
    generate_opaque_token,
    generate_verification_code,
    hash_password,
    hash_token,
    verify_password,
)
from app.db.session import get_db
from app.models.user import RefreshToken, User
from app.schemas.auth import (
    ForgotPasswordRequest,
    LoginRequest,
    LogoutRequest,
    RefreshRequest,
    RegisterRequest,
    ResetPasswordRequest,
    TokenPairOut,
    VerifyEmailRequest,
)
from app.schemas.common import MessageResponse
from app.schemas.user import UserPrivateOut
from app.services.email import get_email_provider

router = APIRouter(prefix="/auth", tags=["Auth"])


async def _issue_token_pair(
    db: AsyncSession,
    user: User,
    request: Request,
    family_id: uuid.UUID | None = None,
) -> tuple[TokenPairOut, RefreshToken]:
    settings = get_settings()
    access_token, expires_in = create_access_token(user.id, user.role)
    raw_refresh = generate_opaque_token()
    refresh_row = RefreshToken(
        user_id=user.id,
        token_hash=hash_token(raw_refresh),
        family_id=family_id or uuid.uuid4(),
        expires_at=datetime.now(UTC) + timedelta(days=settings.refresh_token_expire_days),
        user_agent=(request.headers.get("user-agent") or "")[:300] or None,
        ip_address=get_client_ip(request),
    )
    db.add(refresh_row)
    await db.flush()
    return (
        TokenPairOut(
            access_token=access_token,
            refresh_token=raw_refresh,
            expires_in=expires_in,
            user=UserPrivateOut.model_validate(user),
        ),
        refresh_row,
    )


@router.post(
    "/register",
    response_model=TokenPairOut,
    status_code=status.HTTP_201_CREATED,
    dependencies=[Depends(rate_limit_auth)],
)
async def register(
    payload: RegisterRequest,
    request: Request,
    db: AsyncSession = Depends(get_db),
) -> TokenPairOut:
    email = payload.email.lower().strip()
    existing = await db.execute(select(User).where(User.email == email))
    if existing.scalar_one_or_none() is not None:
        raise AppError("email_taken", "An account with this email already exists.", status_code=409)

    raw_verify_token = generate_verification_code()
    user = User(
        email=email,
        password_hash=hash_password(payload.password),
        full_name=payload.full_name.strip(),
        phone=payload.phone.strip() if payload.phone else None,
        city=payload.city.strip() if payload.city else None,
        role="user",
        is_verified_email=False,
        email_verification_token_hash=hash_token(raw_verify_token),
        email_verification_expires_at=datetime.now(UTC) + timedelta(hours=24),
    )
    db.add(user)
    await db.flush()

    token_pair, _ = await _issue_token_pair(db, user, request)
    await db.commit()

    settings = get_settings()
    await get_email_provider().send_verification_email(
        to_email=user.email,
        full_name=user.full_name,
        token=raw_verify_token,
        web_app_url=settings.web_app_url,
    )
    return token_pair


@router.post(
    "/login",
    response_model=TokenPairOut,
    dependencies=[Depends(rate_limit_auth)],
)
async def login(
    payload: LoginRequest,
    request: Request,
    db: AsyncSession = Depends(get_db),
) -> TokenPairOut:
    email = payload.email.lower().strip()
    result = await db.execute(select(User).where(User.email == email))
    user = result.scalar_one_or_none()
    if user is None or user.is_deleted or not verify_password(payload.password, user.password_hash):
        raise AppError("invalid_credentials", "Invalid email or password.", status_code=401)
    if user.is_banned:
        raise AppError("account_banned", "This account has been suspended.", status_code=403)

    token_pair, _ = await _issue_token_pair(db, user, request)
    await db.commit()
    return token_pair


@router.post(
    "/refresh",
    response_model=TokenPairOut,
    dependencies=[Depends(rate_limit_auth)],
)
async def refresh_tokens(
    payload: RefreshRequest,
    request: Request,
    db: AsyncSession = Depends(get_db),
) -> TokenPairOut:
    token_hash = hash_token(payload.refresh_token)
    result = await db.execute(select(RefreshToken).where(RefreshToken.token_hash == token_hash))
    stored = result.scalar_one_or_none()
    if stored is None:
        raise AppError("invalid_refresh_token", "Invalid refresh token.", status_code=401)

    now = datetime.now(UTC)
    if stored.revoked_at is not None:
        # Refresh token reuse detected! Revoke the entire token family immediately.
        await db.execute(
            update(RefreshToken)
            .where(RefreshToken.family_id == stored.family_id, RefreshToken.revoked_at.is_(None))
            .values(revoked_at=now)
        )
        await db.commit()
        raise AppError(
            "refresh_token_reused",
            "Refresh token reuse detected. Please log in again.",
            status_code=401,
        )

    if stored.expires_at <= now:
        stored.revoked_at = now
        await db.commit()
        raise AppError("refresh_token_expired", "Refresh token has expired.", status_code=401)

    user_res = await db.execute(select(User).where(User.id == stored.user_id))
    user = user_res.scalar_one_or_none()
    if user is None or user.is_deleted or user.is_banned:
        stored.revoked_at = now
        await db.commit()
        raise AppError("unauthorized", "User account is unavailable.", status_code=401)

    token_pair, new_refresh = await _issue_token_pair(db, user, request, family_id=stored.family_id)
    stored.revoked_at = now
    stored.replaced_by_id = new_refresh.id
    await db.commit()
    return token_pair


@router.post("/logout", response_model=MessageResponse)
async def logout(
    payload: LogoutRequest,
    db: AsyncSession = Depends(get_db),
) -> MessageResponse:
    if payload.refresh_token:
        token_hash = hash_token(payload.refresh_token)
        result = await db.execute(select(RefreshToken).where(RefreshToken.token_hash == token_hash))
        stored = result.scalar_one_or_none()
        if stored is not None:
            now = datetime.now(UTC)
            await db.execute(
                update(RefreshToken)
                .where(
                    RefreshToken.family_id == stored.family_id,
                    RefreshToken.revoked_at.is_(None),
                )
                .values(revoked_at=now)
            )
            await db.commit()
    return MessageResponse(message="Logged out successfully.")


@router.post(
    "/verify-email",
    response_model=MessageResponse,
    dependencies=[Depends(rate_limit_auth)],
)
async def verify_email(
    payload: VerifyEmailRequest,
    db: AsyncSession = Depends(get_db),
) -> MessageResponse:
    token_hash = hash_token(payload.token.strip())
    result = await db.execute(select(User).where(User.email_verification_token_hash == token_hash))
    user = result.scalar_one_or_none()
    if user is None or user.is_deleted:
        raise AppError("invalid_token", "Invalid or expired verification code.", status_code=400)
    if (
        user.email_verification_expires_at is None
        or user.email_verification_expires_at < datetime.now(UTC)
    ):
        raise AppError("token_expired", "Verification code has expired.", status_code=400)

    user.is_verified_email = True
    user.email_verification_token_hash = None
    user.email_verification_expires_at = None
    await db.commit()
    return MessageResponse(message="Email verified successfully.")


@router.post(
    "/resend-verification",
    response_model=MessageResponse,
    dependencies=[Depends(rate_limit_auth)],
)
async def resend_verification(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> MessageResponse:
    if current_user.is_verified_email:
        return MessageResponse(message="Email is already verified.")
    raw_token = generate_verification_code()
    current_user.email_verification_token_hash = hash_token(raw_token)
    current_user.email_verification_expires_at = datetime.now(UTC) + timedelta(hours=24)
    await db.commit()

    settings = get_settings()
    await get_email_provider().send_verification_email(
        to_email=current_user.email,
        full_name=current_user.full_name,
        token=raw_token,
        web_app_url=settings.web_app_url,
    )
    return MessageResponse(message="Verification email sent.")


@router.post(
    "/forgot-password",
    response_model=MessageResponse,
    dependencies=[Depends(rate_limit_auth)],
)
async def forgot_password(
    payload: ForgotPasswordRequest,
    db: AsyncSession = Depends(get_db),
) -> MessageResponse:
    email = payload.email.lower().strip()
    result = await db.execute(select(User).where(User.email == email))
    user = result.scalar_one_or_none()
    if user is not None and not user.is_deleted and not user.is_banned:
        raw_reset_token = generate_opaque_token(24)
        user.password_reset_token_hash = hash_token(raw_reset_token)
        user.password_reset_expires_at = datetime.now(UTC) + timedelta(hours=1)
        await db.commit()
        settings = get_settings()
        await get_email_provider().send_password_reset_email(
            to_email=user.email,
            full_name=user.full_name,
            token=raw_reset_token,
            web_app_url=settings.web_app_url,
        )
    return MessageResponse(
        message="If an account with that email exists, a password reset link has been sent."
    )


@router.post(
    "/reset-password",
    response_model=MessageResponse,
    dependencies=[Depends(rate_limit_auth)],
)
async def reset_password(
    payload: ResetPasswordRequest,
    db: AsyncSession = Depends(get_db),
) -> MessageResponse:
    token_hash = hash_token(payload.token.strip())
    result = await db.execute(select(User).where(User.password_reset_token_hash == token_hash))
    user = result.scalar_one_or_none()
    if user is None or user.is_deleted:
        raise AppError("invalid_token", "Invalid or expired password reset token.", status_code=400)
    if user.password_reset_expires_at is None or user.password_reset_expires_at < datetime.now(UTC):
        raise AppError("token_expired", "Password reset token has expired.", status_code=400)

    now = datetime.now(UTC)
    user.password_hash = hash_password(payload.new_password)
    user.password_reset_token_hash = None
    user.password_reset_expires_at = None
    await db.execute(
        update(RefreshToken)
        .where(RefreshToken.user_id == user.id, RefreshToken.revoked_at.is_(None))
        .values(revoked_at=now)
    )
    await db.commit()
    return MessageResponse(message="Password has been reset. Please log in with your new password.")

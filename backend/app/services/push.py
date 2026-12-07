import json
import logging
import os
import uuid
from abc import ABC, abstractmethod

from sqlalchemy import delete, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import get_settings
from app.models.user import DeviceToken

logger = logging.getLogger("bazaar.push")


class BasePushService(ABC):
    @abstractmethod
    async def send_to_tokens(
        self,
        tokens: list[str],
        title: str,
        body: str,
        data: dict[str, str] | None = None,
    ) -> list[str]:
        """Send push notification and return any invalid/unregistered tokens to delete."""

    async def notify_user(
        self,
        db: AsyncSession,
        user_id: uuid.UUID,
        title: str,
        body: str,
        data: dict[str, str] | None = None,
    ) -> None:
        result = await db.execute(select(DeviceToken.token).where(DeviceToken.user_id == user_id))
        tokens = [row[0] for row in result.all()]
        if not tokens:
            return
        invalid_tokens = await self.send_to_tokens(tokens, title, body, data or {})
        if invalid_tokens:
            await db.execute(delete(DeviceToken).where(DeviceToken.token.in_(invalid_tokens)))
            await db.commit()
            logger.info("Removed %d invalid FCM device tokens", len(invalid_tokens))


class ConsolePushService(BasePushService):
    """Development push service that logs notifications without calling Firebase."""

    async def send_to_tokens(
        self,
        tokens: list[str],
        title: str,
        body: str,
        data: dict[str, str] | None = None,
    ) -> list[str]:
        logger.info("DEV PUSH tokens=%d title=%r body=%r data=%s", len(tokens), title, body, data)
        return []


class FCMPushService(BasePushService):
    """Firebase Cloud Messaging push notification service using firebase-admin."""

    def __init__(self, credentials_json: str | None = None) -> None:
        import firebase_admin
        from firebase_admin import credentials

        if not firebase_admin._apps:
            if credentials_json:
                cred = credentials.Certificate(json.loads(credentials_json))
                firebase_admin.initialize_app(cred)
            else:
                firebase_admin.initialize_app()

    async def send_to_tokens(
        self,
        tokens: list[str],
        title: str,
        body: str,
        data: dict[str, str] | None = None,
    ) -> list[str]:
        from firebase_admin import messaging

        invalid: list[str] = []
        message = messaging.MulticastMessage(
            notification=messaging.Notification(title=title, body=body),
            data={k: str(v) for k, v in (data or {}).items()},
            tokens=tokens,
        )
        try:
            response = messaging.send_each_for_multicast(message)
            for idx, send_resp in enumerate(response.responses):
                if not send_resp.success and send_resp.exception is not None:
                    err_name = type(send_resp.exception).__name__
                    if "Unregistered" in err_name or "InvalidArgument" in err_name:
                        invalid.append(tokens[idx])
        except Exception as exc:
            logger.exception("FCM push delivery error: %s", exc)
        return invalid


_push_service: BasePushService | None = None


def get_push_service() -> BasePushService:
    global _push_service
    if _push_service is None:
        settings = get_settings()
        has_creds = bool(
            settings.fcm_credentials_json or os.environ.get("GOOGLE_APPLICATION_CREDENTIALS")
        )
        if has_creds:
            try:
                _push_service = FCMPushService(settings.fcm_credentials_json or None)
            except Exception as exc:
                logger.warning("Falling back to ConsolePushService (FCM init failed): %s", exc)
                _push_service = ConsolePushService()
        else:
            _push_service = ConsolePushService()
    return _push_service

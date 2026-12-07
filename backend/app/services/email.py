import logging
from abc import ABC, abstractmethod

import httpx

from app.core.config import get_settings

logger = logging.getLogger("bazaar.email")


class BaseEmailProvider(ABC):
    @abstractmethod
    async def send_email(self, to_email: str, subject: str, body_text: str) -> None:
        """Send a transactional email."""

    async def send_verification_email(
        self,
        to_email: str,
        full_name: str,
        token: str,
        web_app_url: str,
    ) -> None:
        verify_url = f"{web_app_url.rstrip('/')}/verify-email?token={token}"
        body = (
            f"Hi {full_name},\n\n"
            f"Welcome to Bazaar! Verify your email using code/token:\n"
            f"{token}\n\n"
            f"Or open this link:\n{verify_url}\n\n"
            f"This code expires in 24 hours."
        )
        await self.send_email(to_email, "Verify your Bazaar email", body)

    async def send_password_reset_email(
        self,
        to_email: str,
        full_name: str,
        token: str,
        web_app_url: str,
    ) -> None:
        reset_url = f"{web_app_url.rstrip('/')}/reset-password?token={token}"
        body = (
            f"Hi {full_name},\n\n"
            f"We received a request to reset your Bazaar password.\n"
            f"Reset token: {token}\n"
            f"Reset link: {reset_url}\n\n"
            f"If you did not request this, you can safely ignore this message."
        )
        await self.send_email(to_email, "Reset your Bazaar password", body)


class ConsoleEmailProvider(BaseEmailProvider):
    """Development email provider that logs messages safely to structured stdout."""

    def __init__(self) -> None:
        self.sent_messages: list[dict[str, str]] = []

    async def send_email(self, to_email: str, subject: str, body_text: str) -> None:
        self.sent_messages.append({"to": to_email, "subject": subject, "body": body_text})
        logger.info("DEV EMAIL to=%s subject=%r body=%s", to_email, subject, body_text)


class ResendEmailProvider(BaseEmailProvider):
    """Production email provider backed by Resend HTTP API."""

    def __init__(self, api_key: str, email_from: str) -> None:
        self._api_key = api_key
        self._email_from = email_from

    async def send_email(self, to_email: str, subject: str, body_text: str) -> None:
        async with httpx.AsyncClient(timeout=10.0) as client:
            response = await client.post(
                "https://api.resend.com/emails",
                headers={"Authorization": f"Bearer {self._api_key}"},
                json={
                    "from": self._email_from,
                    "to": [to_email],
                    "subject": subject,
                    "text": body_text,
                },
            )
            if response.status_code >= 400:
                logger.error("Resend email error (%s): %s", response.status_code, response.text)


_email_provider: BaseEmailProvider | None = None


def get_email_provider() -> BaseEmailProvider:
    global _email_provider
    if _email_provider is None:
        settings = get_settings()
        if settings.email_provider == "resend" and settings.resend_api_key:
            _email_provider = ResendEmailProvider(
                api_key=settings.resend_api_key,
                email_from=settings.email_from,
            )
        else:
            _email_provider = ConsoleEmailProvider()
    return _email_provider

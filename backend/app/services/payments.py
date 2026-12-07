"""Clean extension point for future online payments / promoted listings.

Online payments are intentionally out of scope for the classifieds marketplace MVP
(buyers and sellers negotiate in-app and transact directly). Feature flags gate all
future monetization workflows.
"""

import uuid
from abc import ABC, abstractmethod
from dataclasses import dataclass
from decimal import Decimal


@dataclass(frozen=True)
class PaymentIntentResult:
    provider: str
    intent_id: str
    client_secret: str
    status: str


class BasePaymentGateway(ABC):
    """Contract for plugging Stripe, Chapa, Paystack, or Flutterwave later."""

    @abstractmethod
    async def create_promotion_intent(
        self,
        listing_id: uuid.UUID,
        user_id: uuid.UUID,
        amount: Decimal,
        currency: str,
        duration_days: int,
    ) -> PaymentIntentResult:
        """Create a payment intent to promote/feature a listing."""


class DisabledPaymentGateway(BasePaymentGateway):
    async def create_promotion_intent(
        self,
        listing_id: uuid.UUID,
        user_id: uuid.UUID,
        amount: Decimal,
        currency: str,
        duration_days: int,
    ) -> PaymentIntentResult:
        raise NotImplementedError("Online payments are disabled (FEATURE_ONLINE_PAYMENTS=false).")

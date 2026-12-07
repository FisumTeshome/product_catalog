from typing import Any, TypeVar

from pydantic import BaseModel, Field

T = TypeVar("T")


class ErrorDetail(BaseModel):
    code: str
    message: str
    details: Any = None


class ErrorEnvelope(BaseModel):
    error: ErrorDetail
    request_id: str | None = None


class MessageResponse(BaseModel):
    message: str


class CursorPage[T](BaseModel):
    items: list[T]
    next_cursor: str | None = None
    has_more: bool = False
    total_estimate: int | None = None


class FeatureFlagsOut(BaseModel):
    promoted_listings_enabled: bool = False
    business_accounts_enabled: bool = False
    online_payments_enabled: bool = False
    analytics_enabled: bool = False


class PublicConfigOut(BaseModel):
    app_name: str
    environment: str
    max_images_per_listing: int
    max_image_size_bytes: int
    default_listing_expiry_days: int
    supported_currencies: list[str] = Field(
        default_factory=lambda: ["USD", "EUR", "GBP", "ETB", "KES", "NGN", "AED"]
    )
    feature_flags: FeatureFlagsOut

import uuid
from datetime import datetime
from typing import Any, Literal

from pydantic import BaseModel, ConfigDict, Field

from app.schemas.user import UserPublicOut


class ReviewCreateRequest(BaseModel):
    rating: int = Field(ge=1, le=5)
    comment: str | None = Field(default=None, max_length=1000)


class ReviewOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: uuid.UUID
    listing_id: uuid.UUID
    listing_title: str | None = None
    reviewer: UserPublicOut
    seller_id: uuid.UUID
    rating: int
    comment: str | None = None
    created_at: datetime


class ReportCreateRequest(BaseModel):
    target_type: Literal["listing", "user"]
    target_id: uuid.UUID
    reason: Literal[
        "scam_or_fraud",
        "prohibited_item",
        "spam_or_duplicate",
        "harassment",
        "wrong_category",
        "fake_or_counterfeit",
        "other",
    ]
    details: str | None = Field(default=None, max_length=1500)


class ReportOut(BaseModel):
    id: uuid.UUID
    reporter_id: uuid.UUID
    reporter_name: str | None = None
    target_type: str
    target_listing_id: uuid.UUID | None = None
    target_listing_title: str | None = None
    target_user_id: uuid.UUID | None = None
    target_user_name: str | None = None
    reason: str
    details: str | None = None
    status: str
    resolution_note: str | None = None
    resolved_by: uuid.UUID | None = None
    created_at: datetime
    resolved_at: datetime | None = None


class ReportResolveRequest(BaseModel):
    status: Literal["reviewed", "resolved", "dismissed"]
    resolution_note: str | None = Field(default=None, max_length=1000)
    remove_listing: bool = False
    ban_user: bool = False


class BlockOut(BaseModel):
    blocked_user: UserPublicOut
    created_at: datetime


class NotificationOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: uuid.UUID
    type: str
    title: str
    body: str
    data: dict[str, Any]
    is_read: bool
    created_at: datetime


class DeviceTokenRegisterRequest(BaseModel):
    token: str = Field(min_length=10, max_length=512)
    platform: Literal["android", "ios", "web"]


class SavedSearchCreateRequest(BaseModel):
    name: str = Field(min_length=1, max_length=120)
    query_params: dict[str, Any] = Field(default_factory=dict)
    alerts_enabled: bool = True


class SavedSearchUpdateRequest(BaseModel):
    name: str | None = Field(default=None, min_length=1, max_length=120)
    alerts_enabled: bool | None = None


class SavedSearchOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: uuid.UUID
    name: str
    query_params: dict[str, Any]
    alerts_enabled: bool
    last_notified_at: datetime | None = None
    created_at: datetime


class AdminStatsOut(BaseModel):
    total_users: int
    active_listings: int
    sold_listings: int
    open_reports: int
    total_conversations: int
    total_messages: int


class AdminUserUpdateRequest(BaseModel):
    is_banned: bool | None = None
    is_verified_seller: bool | None = None
    role: Literal["user", "admin"] | None = None


class AdminListingStatusRequest(BaseModel):
    status: Literal["active", "removed", "expired", "sold"]
    reason: str | None = Field(default=None, max_length=500)

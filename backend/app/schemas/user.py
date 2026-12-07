import uuid
from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field


class UserPublicOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: uuid.UUID
    full_name: str
    avatar_url: str | None = None
    bio: str | None = None
    city: str | None = None
    is_verified_seller: bool = False
    rating_avg: float = 0.0
    rating_count: int = 0
    created_at: datetime


class UserPrivateOut(UserPublicOut):
    email: str
    phone: str | None = None
    role: str
    is_verified_email: bool
    is_banned: bool


class UserUpdateRequest(BaseModel):
    full_name: str | None = Field(default=None, min_length=2, max_length=120)
    avatar_url: str | None = Field(default=None, max_length=512)
    phone: str | None = Field(default=None, max_length=40)
    bio: str | None = Field(default=None, max_length=600)
    city: str | None = Field(default=None, max_length=100)


class DeleteAccountRequest(BaseModel):
    password: str = Field(min_length=1, max_length=128)
    reason: str | None = Field(default=None, max_length=300)


class SellerProfileOut(UserPublicOut):
    active_listings_count: int = 0
    sold_listings_count: int = 0

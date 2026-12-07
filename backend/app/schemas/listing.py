import uuid
from datetime import datetime
from decimal import Decimal
from typing import Any, Literal

from pydantic import BaseModel, ConfigDict, Field

from app.schemas.user import UserPublicOut

ListingCondition = Literal["new", "like_new", "used"]
ListingStatus = Literal["draft", "active", "sold", "expired", "removed"]
PreferredContact = Literal["chat", "phone", "whatsapp", "telegram"]


class ListingImageOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: uuid.UUID
    url: str
    thumbnail_url: str
    width: int | None = None
    height: int | None = None
    size_bytes: int
    content_type: str
    sort_order: int
    is_cover: bool


class ListingCreateRequest(BaseModel):
    category_id: uuid.UUID
    subcategory_id: uuid.UUID | None = None
    title: str = Field(min_length=4, max_length=140)
    description: str = Field(min_length=10, max_length=5000)
    price: Decimal = Field(ge=0, max_digits=12, decimal_places=2)
    currency: str = Field(default="USD", min_length=3, max_length=8)
    negotiable: bool = False
    condition: ListingCondition = "used"
    quantity: int = Field(default=1, ge=1, le=9999)
    brand: str | None = Field(default=None, max_length=80)
    size: str | None = Field(default=None, max_length=80)
    attributes: dict[str, Any] = Field(default_factory=dict)

    city: str = Field(min_length=2, max_length=100)
    region: str | None = Field(default=None, max_length=100)
    lat: float | None = Field(default=None, ge=-90.0, le=90.0)
    lng: float | None = Field(default=None, ge=-180.0, le=180.0)

    contact_name: str = Field(min_length=2, max_length=120)
    contact_phone: str | None = Field(default=None, max_length=40)
    whatsapp_handle: str | None = Field(default=None, max_length=80)
    telegram_handle: str | None = Field(default=None, max_length=80)
    preferred_contact: PreferredContact = "chat"

    status: Literal["draft", "active"] = "active"
    image_ids: list[uuid.UUID] = Field(default_factory=list, max_length=8)


class ListingUpdateRequest(BaseModel):
    category_id: uuid.UUID | None = None
    subcategory_id: uuid.UUID | None = None
    title: str | None = Field(default=None, min_length=4, max_length=140)
    description: str | None = Field(default=None, min_length=10, max_length=5000)
    price: Decimal | None = Field(default=None, ge=0, max_digits=12, decimal_places=2)
    currency: str | None = Field(default=None, min_length=3, max_length=8)
    negotiable: bool | None = None
    condition: ListingCondition | None = None
    quantity: int | None = Field(default=None, ge=1, le=9999)
    brand: str | None = Field(default=None, max_length=80)
    size: str | None = Field(default=None, max_length=80)
    attributes: dict[str, Any] | None = None

    city: str | None = Field(default=None, min_length=2, max_length=100)
    region: str | None = Field(default=None, max_length=100)
    lat: float | None = Field(default=None, ge=-90.0, le=90.0)
    lng: float | None = Field(default=None, ge=-180.0, le=180.0)

    contact_name: str | None = Field(default=None, min_length=2, max_length=120)
    contact_phone: str | None = Field(default=None, max_length=40)
    whatsapp_handle: str | None = Field(default=None, max_length=80)
    telegram_handle: str | None = Field(default=None, max_length=80)
    preferred_contact: PreferredContact | None = None

    status: Literal["draft", "active", "sold"] | None = None
    image_ids: list[uuid.UUID] | None = Field(default=None, max_length=8)


class ListingSummaryOut(BaseModel):
    id: uuid.UUID
    seller_id: uuid.UUID
    category_id: uuid.UUID
    category_name: str
    category_slug: str
    subcategory_id: uuid.UUID | None = None
    subcategory_name: str | None = None
    title: str
    price: Decimal
    currency: str
    negotiable: bool
    condition: str
    brand: str | None = None
    size: str | None = None
    city: str
    region: str | None = None
    status: str
    is_featured: bool = False
    cover_image_url: str | None = None
    cover_thumbnail_url: str | None = None
    images_count: int = 0
    views_count: int = 0
    is_favorited: bool = False
    distance_km: float | None = None
    created_at: datetime
    expires_at: datetime


class ListingDetailOut(ListingSummaryOut):
    description: str
    quantity: int
    attributes: dict[str, Any]
    lat: float | None = None
    lng: float | None = None
    contact_name: str
    preferred_contact: str
    has_phone: bool
    has_whatsapp: bool
    has_telegram: bool
    # Only populated for the owner; buyers must call /reveal-contact (auth required)
    contact_phone: str | None = None
    whatsapp_handle: str | None = None
    telegram_handle: str | None = None
    images: list[ListingImageOut] = Field(default_factory=list)
    seller: UserPublicOut
    updated_at: datetime
    share_url: str


class ContactRevealOut(BaseModel):
    listing_id: uuid.UUID
    contact_name: str
    contact_phone: str | None = None
    whatsapp_handle: str | None = None
    telegram_handle: str | None = None
    preferred_contact: str

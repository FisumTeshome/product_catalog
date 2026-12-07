import uuid
from datetime import datetime
from decimal import Decimal
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field, model_validator

from app.schemas.user import UserPublicOut


class ConversationCreateRequest(BaseModel):
    listing_id: uuid.UUID
    initial_message: str | None = Field(default=None, min_length=1, max_length=2000)
    offer_amount: Decimal | None = Field(default=None, gt=0, max_digits=12, decimal_places=2)


class ConversationListingPreview(BaseModel):
    id: uuid.UUID
    title: str
    price: Decimal
    currency: str
    status: str
    cover_thumbnail_url: str | None = None
    seller_id: uuid.UUID


class ConversationOut(BaseModel):
    id: uuid.UUID
    listing: ConversationListingPreview
    buyer: UserPublicOut
    seller: UserPublicOut
    other_user: UserPublicOut
    last_message_at: datetime
    last_message_preview: str | None = None
    unread_count: int = 0
    is_blocked: bool = False
    can_review: bool = False
    created_at: datetime


class MessageCreateRequest(BaseModel):
    message_type: Literal["text", "image", "offer"] = "text"
    body: str | None = Field(default=None, max_length=2000)
    image_url: str | None = Field(default=None, max_length=1024)
    offer_amount: Decimal | None = Field(default=None, gt=0, max_digits=12, decimal_places=2)
    client_temp_id: str | None = Field(default=None, max_length=64)

    @model_validator(mode="after")
    def validate_payload(self) -> "MessageCreateRequest":
        if self.message_type == "text" and not (self.body and self.body.strip()):
            raise ValueError("Text messages require a non-empty body.")
        if self.message_type == "image" and not self.image_url:
            raise ValueError("Image messages require an image_url.")
        if self.message_type == "offer" and self.offer_amount is None:
            raise ValueError("Offer messages require an offer_amount.")
        return self


class MessageOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: uuid.UUID
    conversation_id: uuid.UUID
    sender_id: uuid.UUID
    message_type: str
    body: str | None = None
    image_url: str | None = None
    offer_amount: Decimal | None = None
    status: str
    client_temp_id: str | None = None
    created_at: datetime
    delivered_at: datetime | None = None
    read_at: datetime | None = None

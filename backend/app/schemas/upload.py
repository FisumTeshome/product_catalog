import uuid
from typing import Literal

from pydantic import BaseModel, Field


class PresignUploadRequest(BaseModel):
    content_type: Literal["image/jpeg", "image/png", "image/webp"]
    size_bytes: int = Field(gt=0)
    filename: str = Field(min_length=1, max_length=255)
    purpose: Literal["listing", "chat", "avatar"] = "listing"


class PresignUploadResponse(BaseModel):
    upload_url: str
    method: str = "PUT"
    headers: dict[str, str]
    storage_key: str
    expires_in_seconds: int = 600


class CompleteUploadRequest(BaseModel):
    storage_key: str = Field(min_length=4, max_length=512)
    listing_id: uuid.UUID | None = None
    purpose: Literal["listing", "chat", "avatar"] = "listing"


class CompleteUploadResponse(BaseModel):
    id: uuid.UUID | None = None
    storage_key: str
    url: str
    thumbnail_url: str
    width: int
    height: int
    size_bytes: int
    content_type: str

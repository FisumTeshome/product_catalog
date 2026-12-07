import uuid
from typing import Any, Literal

from pydantic import BaseModel, ConfigDict, Field


class CategoryAttributeOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: uuid.UUID
    category_id: uuid.UUID
    key: str
    label: str
    field_type: str
    options: list[Any] | None = None
    unit: str | None = None
    is_required: bool
    is_filterable: bool
    sort_order: int


class CategoryOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: uuid.UUID
    parent_id: uuid.UUID | None = None
    slug: str
    name: str
    icon: str
    sort_order: int
    is_active: bool
    children: list["CategoryOut"] = Field(default_factory=list)
    attributes: list[CategoryAttributeOut] = Field(default_factory=list)


class CategoryAttributeCreate(BaseModel):
    key: str = Field(min_length=1, max_length=60, pattern=r"^[a-z0-9_]+$")
    label: str = Field(min_length=1, max_length=100)
    field_type: Literal["text", "number", "select", "boolean"] = "text"
    options: list[str] | None = None
    unit: str | None = Field(default=None, max_length=24)
    is_required: bool = False
    is_filterable: bool = True
    sort_order: int = 0


class CategoryCreate(BaseModel):
    parent_id: uuid.UUID | None = None
    slug: str = Field(min_length=2, max_length=80, pattern=r"^[a-z0-9-]+$")
    name: str = Field(min_length=2, max_length=100)
    icon: str = Field(default="category", max_length=60)
    sort_order: int = 0
    is_active: bool = True


class CategoryUpdate(BaseModel):
    name: str | None = Field(default=None, min_length=2, max_length=100)
    icon: str | None = Field(default=None, max_length=60)
    sort_order: int | None = None
    is_active: bool | None = None

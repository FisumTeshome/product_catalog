import base64
import io
import json
import logging
import time
import uuid
from abc import ABC, abstractmethod
from dataclasses import dataclass
from pathlib import Path
from typing import Any

import boto3
from botocore.config import Config as BotoConfig
from PIL import Image, ImageOps, UnidentifiedImageError

from app.core.config import get_settings
from app.core.errors import AppError
from app.core.security import sign_local_upload_payload, verify_local_upload_signature

logger = logging.getLogger("bazaar.storage")

ALLOWED_MIME_TO_EXT = {
    "image/jpeg": "jpg",
    "image/png": "png",
    "image/webp": "webp",
}

PIL_FORMAT_TO_MIME = {
    "JPEG": "image/jpeg",
    "PNG": "image/png",
    "WEBP": "image/webp",
}


@dataclass
class PresignedTarget:
    upload_url: str
    method: str
    headers: dict[str, str]
    storage_key: str
    expires_in_seconds: int


@dataclass
class ProcessedImageResult:
    storage_key: str
    thumbnail_key: str
    url: str
    thumbnail_url: str
    width: int
    height: int
    size_bytes: int
    content_type: str


class BaseStorageAdapter(ABC):
    @abstractmethod
    def create_presigned_upload(
        self,
        storage_key: str,
        content_type: str,
        size_bytes: int,
        expires_in: int = 600,
    ) -> PresignedTarget:
        """Return a presigned direct-to-storage PUT upload URL."""

    @abstractmethod
    def get_bytes(self, storage_key: str) -> bytes:
        """Read object bytes from storage for validation/thumbnailing."""

    @abstractmethod
    def put_bytes(self, storage_key: str, data: bytes, content_type: str) -> None:
        """Write processed bytes (e.g., thumbnails) to storage."""

    @abstractmethod
    def delete_object(self, storage_key: str) -> None:
        """Delete an object from storage; ignore if missing."""

    @abstractmethod
    def public_url(self, storage_key: str) -> str:
        """Return the public URL serving this object."""


class LocalDiskStorageAdapter(BaseStorageAdapter):
    """Local filesystem adapter matching the exact S3 presigned PUT workflow."""

    def __init__(self, base_dir: str, api_public_url: str) -> None:
        self._base_path = Path(base_dir).resolve()
        self._base_path.mkdir(parents=True, exist_ok=True)
        self._api_public_url = api_public_url.rstrip("/")

    def _safe_path(self, storage_key: str) -> Path:
        clean_key = storage_key.lstrip("/").replace("..", "")
        target = (self._base_path / clean_key).resolve()
        if not str(target).startswith(str(self._base_path)):
            raise AppError("invalid_storage_key", "Invalid storage path.", status_code=400)
        return target

    def create_presigned_upload(
        self,
        storage_key: str,
        content_type: str,
        size_bytes: int,
        expires_in: int = 600,
    ) -> PresignedTarget:
        exp = int(time.time()) + expires_in
        payload_dict = {
            "key": storage_key,
            "ct": content_type,
            "max": size_bytes,
            "exp": exp,
        }
        raw_payload = base64.urlsafe_b64encode(
            json.dumps(payload_dict, separators=(",", ":")).encode("utf-8")
        ).decode("ascii")
        sig = sign_local_upload_payload(raw_payload)
        token = f"{raw_payload}.{sig}"
        return PresignedTarget(
            upload_url=f"{self._api_public_url}/api/v1/uploads/local/{token}",
            method="PUT",
            headers={"Content-Type": content_type},
            storage_key=storage_key,
            expires_in_seconds=expires_in,
        )

    @staticmethod
    def verify_local_token(token: str) -> dict[str, Any]:
        parts = token.split(".", 1)
        if len(parts) != 2:
            raise AppError("invalid_upload_token", "Malformed upload token.", status_code=400)
        raw_payload, sig = parts
        if not verify_local_upload_signature(raw_payload, sig):
            raise AppError("invalid_upload_token", "Invalid upload signature.", status_code=403)
        try:
            data = json.loads(base64.urlsafe_b64decode(raw_payload.encode("ascii")))
        except Exception as exc:
            raise AppError(
                "invalid_upload_token", "Unreadable upload token.", status_code=400
            ) from exc
        if int(data.get("exp", 0)) < int(time.time()):
            raise AppError("upload_token_expired", "Upload URL has expired.", status_code=410)
        return dict(data)

    def get_bytes(self, storage_key: str) -> bytes:
        path = self._safe_path(storage_key)
        if not path.exists():
            raise AppError("upload_not_found", "Uploaded object was not found.", status_code=404)
        return path.read_bytes()

    def put_bytes(self, storage_key: str, data: bytes, content_type: str) -> None:
        path = self._safe_path(storage_key)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)

    def delete_object(self, storage_key: str) -> None:
        try:
            path = self._safe_path(storage_key)
            if path.exists():
                path.unlink()
        except Exception:
            logger.warning("Failed to delete local storage key %s", storage_key)

    def public_url(self, storage_key: str) -> str:
        return f"{self._api_public_url}/media/{storage_key.lstrip('/')}"


class S3StorageAdapter(BaseStorageAdapter):
    """S3-compatible object storage adapter (Cloudflare R2, Supabase S3, AWS S3)."""

    def __init__(
        self,
        endpoint_url: str,
        region: str,
        bucket_name: str,
        access_key_id: str,
        secret_access_key: str,
        public_base_url: str,
    ) -> None:
        self._bucket = bucket_name
        self._public_base_url = public_base_url.rstrip("/")
        boto_cfg = (
            BotoConfig(signature_version="s3v4", s3={"addressing_style": "path"})
            if endpoint_url
            else BotoConfig(signature_version="s3v4")
        )
        self._client = boto3.client(
            "s3",
            endpoint_url=endpoint_url or None,
            region_name=region,
            aws_access_key_id=access_key_id,
            aws_secret_access_key=secret_access_key,
            config=boto_cfg,
        )

    def create_presigned_upload(
        self,
        storage_key: str,
        content_type: str,
        size_bytes: int,
        expires_in: int = 600,
    ) -> PresignedTarget:
        url = self._client.generate_presigned_url(
            ClientMethod="put_object",
            Params={
                "Bucket": self._bucket,
                "Key": storage_key,
                "ContentType": content_type,
                "ContentLength": size_bytes,
            },
            ExpiresIn=expires_in,
        )
        return PresignedTarget(
            upload_url=str(url),
            method="PUT",
            headers={"Content-Type": content_type},
            storage_key=storage_key,
            expires_in_seconds=expires_in,
        )

    def get_bytes(self, storage_key: str) -> bytes:
        try:
            resp = self._client.get_object(Bucket=self._bucket, Key=storage_key)
            return bytes(resp["Body"].read())
        except Exception as exc:
            raise AppError(
                "upload_not_found", "Uploaded object was not found in storage.", status_code=404
            ) from exc

    def put_bytes(self, storage_key: str, data: bytes, content_type: str) -> None:
        self._client.put_object(
            Bucket=self._bucket,
            Key=storage_key,
            Body=data,
            ContentType=content_type,
            CacheControl="public, max-age=31536000, immutable",
        )

    def delete_object(self, storage_key: str) -> None:
        try:
            self._client.delete_object(Bucket=self._bucket, Key=storage_key)
        except Exception:
            logger.warning("Failed to delete S3 object %s", storage_key)

    def public_url(self, storage_key: str) -> str:
        return f"{self._public_base_url}/{storage_key.lstrip('/')}"


def build_storage_key(purpose: str, user_id: uuid.UUID, content_type: str) -> str:
    ext = ALLOWED_MIME_TO_EXT.get(content_type)
    if not ext:
        raise AppError(
            "unsupported_media_type",
            "Only JPEG, PNG, and WebP images are supported.",
            status_code=400,
        )
    return f"{purpose}/{user_id}/{uuid.uuid4().hex}.{ext}"


def validate_and_generate_thumbnail(
    adapter: BaseStorageAdapter,
    storage_key: str,
    max_size_bytes: int,
) -> ProcessedImageResult:
    """Server-side validation of magic bytes, dimensions, size, plus 400px thumbnail creation."""
    raw = adapter.get_bytes(storage_key)
    size_bytes = len(raw)
    if size_bytes == 0:
        adapter.delete_object(storage_key)
        raise AppError("empty_file", "Uploaded image is empty.", status_code=400)
    if size_bytes > max_size_bytes:
        adapter.delete_object(storage_key)
        raise AppError(
            "file_too_large",
            f"Image exceeds maximum size of {max_size_bytes // (1024 * 1024)} MB.",
            status_code=413,
        )

    try:
        with Image.open(io.BytesIO(raw)) as img:
            fmt = (img.format or "").upper()
            if fmt not in PIL_FORMAT_TO_MIME:
                adapter.delete_object(storage_key)
                raise AppError(
                    "invalid_image_format",
                    "Uploaded file is not a valid JPEG, PNG, or WebP image.",
                    status_code=400,
                )
            content_type = PIL_FORMAT_TO_MIME[fmt]
            normalized = ImageOps.exif_transpose(img)
            width, height = normalized.size

            # Generate 400px thumbnail (WebP for crisp small files)
            thumb = normalized.copy()
            thumb.thumbnail((480, 480))
            if thumb.mode not in ("RGB", "RGBA"):
                thumb = thumb.convert("RGB")
            thumb_buf = io.BytesIO()
            thumb.save(thumb_buf, format="WEBP", quality=82, method=4)
            thumb_bytes = thumb_buf.getvalue()
    except AppError:
        raise
    except (UnidentifiedImageError, OSError) as exc:
        adapter.delete_object(storage_key)
        raise AppError(
            "corrupt_image", "Uploaded file could not be decoded as an image.", 400
        ) from exc

    stem = storage_key.rsplit(".", 1)[0]
    thumbnail_key = f"{stem}_thumb.webp"
    adapter.put_bytes(thumbnail_key, thumb_bytes, "image/webp")

    return ProcessedImageResult(
        storage_key=storage_key,
        thumbnail_key=thumbnail_key,
        url=adapter.public_url(storage_key),
        thumbnail_url=adapter.public_url(thumbnail_key),
        width=width,
        height=height,
        size_bytes=size_bytes,
        content_type=content_type,
    )


_storage_adapter: BaseStorageAdapter | None = None


def get_storage_adapter() -> BaseStorageAdapter:
    global _storage_adapter
    if _storage_adapter is None:
        settings = get_settings()
        if settings.storage_backend == "s3" and settings.s3_bucket_name:
            _storage_adapter = S3StorageAdapter(
                endpoint_url=settings.s3_endpoint_url,
                region=settings.s3_region,
                bucket_name=settings.s3_bucket_name,
                access_key_id=settings.s3_access_key_id,
                secret_access_key=settings.s3_secret_access_key,
                public_base_url=settings.s3_public_base_url,
            )
        else:
            _storage_adapter = LocalDiskStorageAdapter(
                base_dir=settings.local_storage_path,
                api_public_url=settings.api_public_url,
            )
    return _storage_adapter


def reset_storage_adapter() -> None:
    global _storage_adapter
    _storage_adapter = None

from functools import lru_cache
from typing import Literal

from pydantic import field_validator
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
        case_sensitive=False,
    )

    environment: Literal["development", "test", "staging", "production"] = "development"
    app_name: str = "Bazaar Marketplace API"
    debug: bool = False
    log_level: str = "INFO"

    # Database
    database_url: str = "postgresql+asyncpg://bazaar:bazaar_dev_password@localhost:5433/bazaar"
    test_database_url: str = (
        "postgresql+asyncpg://bazaar:bazaar_dev_password@localhost:5433/bazaar_test"
    )
    db_pool_size: int = 5
    db_max_overflow: int = 5

    # Auth & JWT
    jwt_secret_key: str = "dev-only-change-me-in-production-use-openssl-rand-hex-32"
    jwt_algorithm: str = "HS256"
    access_token_expire_minutes: int = 15
    refresh_token_expire_days: int = 30
    upload_signing_secret: str = "dev-only-upload-signing-secret-change-me"

    # URLs & CORS
    api_public_url: str = "http://localhost:8000"
    web_app_url: str = "http://localhost:3000"
    cors_origins: str = (
        "http://localhost:3000,http://localhost:8080,http://127.0.0.1:3000,http://127.0.0.1:8080"
    )

    # Storage
    storage_backend: Literal["local", "s3"] = "local"
    local_storage_path: str = "./media"
    s3_endpoint_url: str = ""
    s3_region: str = "auto"
    s3_bucket_name: str = ""
    s3_access_key_id: str = ""
    s3_secret_access_key: str = ""
    s3_public_base_url: str = ""
    max_image_size_bytes: int = 8 * 1024 * 1024  # 8 MB
    max_images_per_listing: int = 8

    # Email
    email_provider: Literal["console", "smtp", "resend"] = "console"
    email_from: str = "noreply@bazaar.local"
    smtp_host: str = ""
    smtp_port: int = 587
    smtp_username: str = ""
    smtp_password: str = ""
    resend_api_key: str = ""

    # Push notifications
    fcm_credentials_json: str = ""

    # Rate limits & policies
    auth_rate_limit_per_minute: int = 20
    chat_rate_limit_per_minute: int = 40
    contact_reveal_limit_per_hour: int = 30
    default_listing_expiry_days: int = 60
    require_verified_email_to_post: bool = False
    enable_background_scheduler: bool = True

    # Monetization & Extension Feature Flags (off by default)
    feature_promoted_listings: bool = False
    feature_business_accounts: bool = False
    feature_online_payments: bool = False
    feature_analytics_enabled: bool = False

    @field_validator("database_url", "test_database_url", mode="before")
    @classmethod
    def normalize_async_pg_url(cls, value: str) -> str:
        """Accept standard postgresql:// or postgres:// URLs from Render/Neon."""
        if isinstance(value, str):
            if value.startswith("postgres://"):
                return value.replace("postgres://", "postgresql+asyncpg://", 1)
            if value.startswith("postgresql://") and "+asyncpg" not in value:
                return value.replace("postgresql://", "postgresql+asyncpg://", 1)
        return value

    @property
    def cors_origin_list(self) -> list[str]:
        return [origin.strip() for origin in self.cors_origins.split(",") if origin.strip()]


@lru_cache
def get_settings() -> Settings:
    return Settings()

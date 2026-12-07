from fastapi import APIRouter

from app.core.config import get_settings
from app.schemas.common import FeatureFlagsOut, PublicConfigOut

router = APIRouter(prefix="/config", tags=["Config"])


@router.get("", response_model=PublicConfigOut)
async def get_public_config() -> PublicConfigOut:
    settings = get_settings()
    return PublicConfigOut(
        app_name=settings.app_name,
        environment=settings.environment,
        max_images_per_listing=settings.max_images_per_listing,
        max_image_size_bytes=settings.max_image_size_bytes,
        default_listing_expiry_days=settings.default_listing_expiry_days,
        feature_flags=FeatureFlagsOut(
            promoted_listings_enabled=settings.feature_promoted_listings,
            business_accounts_enabled=settings.feature_business_accounts,
            online_payments_enabled=settings.feature_online_payments,
            analytics_enabled=settings.feature_analytics_enabled,
        ),
    )

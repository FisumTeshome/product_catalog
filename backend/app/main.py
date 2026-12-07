import asyncio
import html
import logging
import uuid
from collections.abc import AsyncIterator
from contextlib import asynccontextmanager, suppress
from pathlib import Path
from typing import Any

from fastapi import Depends, FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import HTMLResponse
from fastapi.staticfiles import StaticFiles
from sqlalchemy import select, text
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.api.v1 import api_v1_router
from app.core.config import get_settings
from app.core.errors import register_exception_handlers
from app.core.logging import RequestLoggingMiddleware, configure_logging
from app.core.security import SecurityHeadersMiddleware
from app.db.session import get_db
from app.jobs.expire_listings import scheduler_loop
from app.models.listing import Listing

settings = get_settings()
configure_logging(settings.log_level)
logger = logging.getLogger("bazaar.main")


@asynccontextmanager
async def lifespan(_app: FastAPI) -> AsyncIterator[None]:
    scheduler_task: asyncio.Task[None] | None = None
    if settings.enable_background_scheduler and settings.environment != "test":
        scheduler_task = asyncio.create_task(scheduler_loop(interval_seconds=3600))
        logger.info("Background maintenance scheduler started")
    try:
        yield
    finally:
        if scheduler_task is not None:
            scheduler_task.cancel()
            with suppress(asyncio.CancelledError):
                await scheduler_task


def create_app() -> FastAPI:
    app = FastAPI(
        title=settings.app_name,
        version="1.0.0",
        description=(
            "Commercial-grade classifieds marketplace API powering Bazaar Web, Android & iOS."
        ),
        docs_url="/docs",
        redoc_url="/redoc",
        lifespan=lifespan,
    )

    register_exception_handlers(app)

    app.add_middleware(SecurityHeadersMiddleware)
    app.add_middleware(RequestLoggingMiddleware)
    app.add_middleware(
        CORSMiddleware,
        allow_origins=settings.cors_origin_list,
        allow_credentials=True,
        allow_methods=["GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"],
        allow_headers=["Authorization", "Content-Type", "X-Request-ID"],
    )

    app.include_router(api_v1_router)

    if settings.storage_backend == "local":
        media_dir = Path(settings.local_storage_path).resolve()
        media_dir.mkdir(parents=True, exist_ok=True)
        app.mount("/media", StaticFiles(directory=str(media_dir)), name="media")

    @app.get("/health", tags=["Health"])
    async def health(db: AsyncSession = Depends(get_db)) -> dict[str, Any]:
        db_ok = True
        try:
            await db.execute(text("SELECT 1"))
        except Exception:
            db_ok = False
        return {
            "status": "ok" if db_ok else "degraded",
            "database": "connected" if db_ok else "error",
            "environment": settings.environment,
            "version": "1.0.0",
        }

    @app.get("/share/listing/{listing_id}", response_class=HTMLResponse, tags=["Share"])
    async def share_listing_preview(
        listing_id: uuid.UUID,
        db: AsyncSession = Depends(get_db),
    ) -> HTMLResponse:
        """Open Graph HTML preview page that redirects users to the Flutter web listing URL."""
        stmt = (
            select(Listing)
            .options(selectinload(Listing.images), selectinload(Listing.category))
            .where(Listing.id == listing_id)
        )
        listing = (await db.execute(stmt)).scalar_one_or_none()
        target_url = f"{settings.web_app_url.rstrip('/')}/listing/{listing_id}"

        if listing is None or listing.status in ("draft", "removed"):
            safe_target = html.escape(settings.web_app_url.rstrip("/"), quote=True)
            return HTMLResponse(
                status_code=404,
                content=(
                    "<!DOCTYPE html><html lang='en'><head>"
                    "<meta charset='utf-8'>"
                    "<title>Listing Not Found — Bazaar</title>"
                    f"<meta http-equiv='refresh' content='2;url={safe_target}'>"
                    "</head><body><p>This listing is no longer available. "
                    f"<a href='{safe_target}'>Browse Bazaar</a></p></body></html>"
                ),
            )

        images = list(listing.images or [])
        cover = next((img for img in images if img.is_cover), images[0] if images else None)
        price_str = f"{listing.currency} {listing.price:,.2f}"
        og_title = html.escape(f"{listing.title} — {price_str} | Bazaar", quote=True)
        og_desc = html.escape(
            f"{listing.city} · {listing.condition.replace('_', ' ').title()} · "
            f"{listing.description[:150]}",
            quote=True,
        )
        og_image = html.escape(cover.url if cover else "", quote=True)
        safe_url = html.escape(target_url, quote=True)
        safe_share_url = html.escape(
            f"{settings.api_public_url.rstrip('/')}/share/listing/{listing.id}", quote=True
        )

        image_tags = (
            f'<meta property="og:image" content="{og_image}">'
            f'<meta name="twitter:image" content="{og_image}">'
            if og_image
            else ""
        )

        page = f"""<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>{og_title}</title>
  <meta property="og:type" content="product">
  <meta property="og:site_name" content="Bazaar Marketplace">
  <meta property="og:title" content="{og_title}">
  <meta property="og:description" content="{og_desc}">
  <meta property="og:url" content="{safe_share_url}">
  <meta property="product:price:amount" content="{listing.price}">
  <meta property="product:price:currency" content="{html.escape(listing.currency, quote=True)}">
  <meta name="twitter:card" content="summary_large_image">
  <meta name="twitter:title" content="{og_title}">
  <meta name="twitter:description" content="{og_desc}">
  {image_tags}
  <meta http-equiv="refresh" content="0;url={safe_url}">
  <style>
    body {{ font-family: -apple-system, BlinkMacSystemFont, sans-serif; display:flex; align-items:center; justify-content:center; min-height:100vh; margin:0; background:#F8FAFC; color:#0F172A; }}
    .card {{ background:#fff; padding:24px; border-radius:16px; max-width:420px; text-align:center; box-shadow:0 10px 30px rgba(0,0,0,.08); }}
    a {{ display:inline-block; margin-top:16px; padding:12px 20px; background:#0F766E; color:#fff; border-radius:10px; text-decoration:none; font-weight:600; }}
  </style>
</head>
<body>
  <div class="card">
    <h2>{html.escape(listing.title)}</h2>
    <p><strong>{html.escape(price_str)}</strong> · {html.escape(listing.city)}</p>
    <p>Redirecting to Bazaar Marketplace…</p>
    <a href="{safe_url}">Open Listing</a>
  </div>
  <script>window.location.replace({target_url!r});</script>
</body>
</html>"""
        return HTMLResponse(content=page, status_code=200)

    return app


app = create_app()

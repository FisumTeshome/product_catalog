"""Scheduled job to expire overdue listings and send saved-search alerts.

Can run both inside FastAPI's background scheduler loop and as a standalone
cron command: `python -m app.jobs.expire_listings`.
"""

import asyncio
import logging
from datetime import UTC, datetime

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.db.session import AsyncSessionLocal
from app.models.community import Notification
from app.models.listing import Listing, SavedSearch
from app.services.push import get_push_service

logger = logging.getLogger("bazaar.jobs")


async def expire_overdue_listings(db: AsyncSession) -> int:
    now = datetime.now(UTC)
    stmt = select(Listing).where(Listing.status == "active", Listing.expires_at < now)
    expired = list((await db.execute(stmt)).scalars().all())
    for listing in expired:
        listing.status = "expired"
        db.add(
            Notification(
                user_id=listing.seller_id,
                type="listing_expired",
                title="Listing expired",
                body=f"Your listing '{listing.title}' expired after 60 days. Tap to renew it.",
                data={"listing_id": str(listing.id)},
            )
        )
    if expired:
        await db.commit()
        logger.info("Expired %d overdue listings", len(expired))
    return len(expired)


async def process_saved_search_alerts(db: AsyncSession) -> int:
    """Notify users when new active listings match their saved searches."""
    now = datetime.now(UTC)
    searches = list(
        (await db.execute(select(SavedSearch).where(SavedSearch.alerts_enabled.is_(True))))
        .scalars()
        .all()
    )
    alerts_sent = 0
    for saved in searches:
        since = saved.last_notified_at or saved.created_at
        params = saved.query_params or {}
        stmt = select(func.count(Listing.id)).where(
            Listing.status == "active",
            Listing.created_at > since,
            Listing.seller_id != saved.user_id,
        )
        if params.get("q"):
            stmt = stmt.where(Listing.title.ilike(f"%{params['q']}%"))
        if params.get("city"):
            stmt = stmt.where(Listing.city.ilike(f"%{params['city']}%"))
        if params.get("category_id"):
            stmt = stmt.where(Listing.category_id == params["category_id"])
        match_count = int((await db.scalar(stmt)) or 0)
        if match_count > 0:
            db.add(
                Notification(
                    user_id=saved.user_id,
                    type="saved_search_alert",
                    title=f"{match_count} new match(es) for '{saved.name}'",
                    body="Tap to browse the latest items matching your saved search.",
                    data={"saved_search_id": str(saved.id), "query_params": params},
                )
            )
            saved.last_notified_at = now
            alerts_sent += 1
            await get_push_service().notify_user(
                db=db,
                user_id=saved.user_id,
                title=f"New items for '{saved.name}'",
                body=f"{match_count} new listing(s) just posted on Bazaar.",
                data={"saved_search_id": str(saved.id)},
            )
    if alerts_sent:
        await db.commit()
        logger.info("Dispatched %d saved-search alerts", alerts_sent)
    return alerts_sent


async def run_maintenance_cycle() -> tuple[int, int]:
    async with AsyncSessionLocal() as db:
        expired_count = await expire_overdue_listings(db)
        alerts_count = await process_saved_search_alerts(db)
        return expired_count, alerts_count


async def scheduler_loop(interval_seconds: int = 3600) -> None:
    while True:
        try:
            await run_maintenance_cycle()
        except asyncio.CancelledError:
            raise
        except Exception as exc:
            logger.exception("Scheduled maintenance cycle failed: %s", exc)
        await asyncio.sleep(interval_seconds)


if __name__ == "__main__":
    expired, alerts = asyncio.run(run_maintenance_cycle())
    print(f"Maintenance complete: expired={expired}, saved_search_alerts={alerts}")

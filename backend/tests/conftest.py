import os
import tempfile
from collections.abc import AsyncGenerator
from pathlib import Path
from typing import Any

import pytest
import pytest_asyncio
from alembic.config import Config as AlembicConfig
from httpx import ASGITransport, AsyncClient
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker, create_async_engine

from alembic import command

# Configure test environment BEFORE importing app modules
TEST_DB_URL = os.environ.get(
    "TEST_DATABASE_URL",
    "postgresql+asyncpg://bazaar:bazaar_dev_password@localhost:5433/bazaar_test",
)
os.environ["ENVIRONMENT"] = "test"
os.environ["DATABASE_URL"] = TEST_DB_URL
os.environ["ENABLE_BACKGROUND_SCHEDULER"] = "false"
os.environ["STORAGE_BACKEND"] = "local"
_TEMP_MEDIA = tempfile.mkdtemp(prefix="bazaar_test_media_")
os.environ["LOCAL_STORAGE_PATH"] = _TEMP_MEDIA

from app.core.config import get_settings  # noqa: E402

get_settings.cache_clear()

import app.db.session as db_session_module  # noqa: E402
from app.core.rate_limit import rate_limiter  # noqa: E402
from app.main import app  # noqa: E402
from app.models.category import Category, CategoryAttribute  # noqa: E402
from app.seed import CATEGORY_TREE  # noqa: E402
from app.services.storage import reset_storage_adapter  # noqa: E402


@pytest.fixture(scope="session", autouse=True)
def run_migrations() -> None:
    """Apply Alembic migrations cleanly to the test PostgreSQL database."""
    backend_dir = Path(__file__).resolve().parent.parent
    alembic_cfg = AlembicConfig(str(backend_dir / "alembic.ini"))
    alembic_cfg.set_main_option("script_location", str(backend_dir / "alembic"))
    command.upgrade(alembic_cfg, "head")


@pytest_asyncio.fixture(scope="function")
async def db_session() -> AsyncGenerator[AsyncSession, None]:
    """Fresh engine + truncated tables per test function for isolation."""
    test_engine = create_async_engine(TEST_DB_URL, pool_pre_ping=True)
    session_factory = async_sessionmaker(
        bind=test_engine, class_=AsyncSession, expire_on_commit=False, autoflush=False
    )
    db_session_module.engine = test_engine
    db_session_module.AsyncSessionLocal = session_factory

    async with session_factory() as session:
        await session.execute(
            text(
                "TRUNCATE TABLE notifications, reports, reviews, messages, conversations, "
                "saved_searches, favorites, listing_images, listings, category_attributes, "
                "categories, device_tokens, blocks, refresh_tokens, users CASCADE"
            )
        )
        await session.commit()

    rate_limiter.reset()
    reset_storage_adapter()

    async with session_factory() as session:
        yield session

    await test_engine.dispose()


@pytest_asyncio.fixture(scope="function")
async def client(db_session: AsyncSession) -> AsyncGenerator[AsyncClient, None]:
    async def _override_get_db() -> AsyncGenerator[AsyncSession, None]:
        yield db_session

    app.dependency_overrides[db_session_module.get_db] = _override_get_db
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://testserver") as ac:
        yield ac
    app.dependency_overrides.clear()


async def seed_test_categories(db: AsyncSession) -> dict[str, Category]:
    by_slug: dict[str, Category] = {}
    for root_spec in CATEGORY_TREE:
        root = Category(
            slug=root_spec["slug"],
            name=root_spec["name"],
            icon=root_spec["icon"],
            sort_order=root_spec["sort_order"],
            is_active=True,
        )
        db.add(root)
        await db.flush()
        by_slug[root.slug] = root
        for idx, (sub_slug, sub_name, sub_icon) in enumerate(root_spec["children"], start=1):
            sub = Category(
                parent_id=root.id,
                slug=sub_slug,
                name=sub_name,
                icon=sub_icon,
                sort_order=idx,
                is_active=True,
            )
            db.add(sub)
            await db.flush()
            by_slug[sub.slug] = sub
        for attr in root_spec["attributes"]:
            db.add(
                CategoryAttribute(
                    category_id=root.id,
                    key=attr["key"],
                    label=attr["label"],
                    field_type=attr["field_type"],
                    options=attr.get("options"),
                    unit=attr.get("unit"),
                    is_required=False,
                    is_filterable=True,
                    sort_order=attr.get("sort_order", 0),
                )
            )
    await db.commit()
    return by_slug


async def register_and_auth(
    client: AsyncClient,
    *,
    email: str,
    password: str = "StrongPass123!",
    full_name: str = "Test User",
    city: str = "Austin",
) -> dict[str, Any]:
    resp = await client.post(
        "/api/v1/auth/register",
        json={
            "email": email,
            "password": password,
            "full_name": full_name,
            "phone": "+1-512-555-0199",
            "city": city,
        },
    )
    assert resp.status_code == 201, resp.text
    data = resp.json()
    return {
        "user": data["user"],
        "access_token": data["access_token"],
        "refresh_token": data["refresh_token"],
        "headers": {"Authorization": f"Bearer {data['access_token']}"},
    }

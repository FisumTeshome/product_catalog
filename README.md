# Bazaar — Commercial-Grade C2C Classifieds Marketplace

[![CI — Backend & Flutter](https://github.com/FisumTeshome/product_catalog/actions/workflows/ci.yml/badge.svg)](https://github.com/FisumTeshome/product_catalog/actions/workflows/ci.yml)
[![Deploy Flutter Web to Vercel](https://github.com/FisumTeshome/product_catalog/actions/workflows/deploy_vercel.yml/badge.svg)](https://github.com/FisumTeshome/product_catalog/actions/workflows/deploy_vercel.yml)

A full-stack, multi-platform classifieds marketplace (**Web, Android, and iOS** from one Flutter codebase) powered by a single **Python 3.12 / FastAPI / PostgreSQL** backend. Users create accounts, post items with category-specific attributes and direct-to-storage photos, browse and filter listings with full-text & geospatial search, reveal seller contacts securely on tap, and negotiate in real time via WebSocket chat.

> **Live Web Preview:** https://product-catalog-mauve.vercel.app/  
> **API OpenAPI Docs (local):** `http://localhost:8000/docs`  
> **Demo Credentials (seeded via `python -m app.seed`):**
> - **Buyer / Regular User:** `maya.buyer@bazaar.demo` / `Demo1234!`
> - **Verified Seller:** `alex.seller@bazaar.demo` / `Demo1234!`
> - **Administrator:** `admin@bazaar.demo` / `Admin1234!`

---

## Screenshots

> Captures generated from the live running Bazaar Web & Mobile responsive layouts (light & dark modes, RTL-ready).

| Desktop Web — Home Feed | Mobile — Home & Categories | Listing Detail & Seller Card |
| :---: | :---: | :---: |
| ![Desktop Web Home](docs/screenshots/web_home.png) | ![Mobile Home](docs/screenshots/mobile_home.png) | ![Listing Detail](docs/screenshots/listing_detail.png) |

| Search & Dynamic Filters | 5-Step Post Wizard | Real-Time Chat & Offers |
| :---: | :---: | :---: |
| ![Search & Filters](docs/screenshots/search_filters.png) | ![Post Wizard](docs/screenshots/post_wizard.png) | ![Real-Time Chat](docs/screenshots/chat_room.png) |

---

## System Architecture

```mermaid
flowchart LR
    subgraph Clients["Flutter Single Codebase (/app)"]
        Web["Web (Vercel SPA)"]
        Android["Android (APK / Play)"]
        iOS["iOS (App Store)"]
    end

    subgraph Backend["FastAPI API (/backend on Render)"]
        REST["REST API (/api/v1)\nAuth · Listings · Search · Reviews · Admin"]
        WS["WebSocket Gateway\n(/api/v1/ws/chat)"]
        OG["Open Graph Preview\n(/share/listing/{id})"]
        Jobs["Scheduled Jobs\n(Auto-Expiry · Saved Search Alerts)"]
    end

    subgraph Infra["Managed Infrastructure"]
        PG[("PostgreSQL 16 (Neon)\nJSONB · TSVECTOR · pg_trgm")]
        S3[("Object Storage\nCloudflare R2 / Supabase / LocalDisk")]
        FCM["Firebase Cloud Messaging"]
    end

    Web & Android & iOS -->|HTTPS + JWT / Dio| REST
    Web & Android & iOS <-->|WSS + JWT| WS
    Web & Android & iOS -->|Direct Presigned PUT| S3
    REST & WS & OG & Jobs --> PG
    REST --> S3
    WS & Jobs --> FCM
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md), [docs/ASSUMPTIONS.md](docs/ASSUMPTIONS.md), [docs/CURRENT_STATE.md](docs/CURRENT_STATE.md), and [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md) for full engineering documentation.

---

## Key Features

### Marketplace & Discovery
- **8 Hierarchical Categories + 32 Subcategories**: Electronics, Furniture, Clothes, Home & Kitchen, Accessories, Sports, Vehicles, Other — each with category-specific dynamic attributes (`category_attributes`).
- **Full-Text, Fuzzy & Geospatial Search**: PostgreSQL `tsvector` weighted full-text search + `pg_trgm` trigram similarity over title, description, and brand; filters for category, subcategory, min/max price, city, condition, size, negotiable, with-photos, and JSONB specs; sorting by newest, price low→high, price high→low, and **nearest** (SQL Haversine distance); cursor-based pagination.
- **Anti-Scraping Contact Protection**: Phone numbers, WhatsApp, and Telegram handles are omitted from public listing payloads and only returned to authenticated users via a rate-limited `POST /api/v1/listings/{id}/reveal-contact` endpoint on tap.
- **5-Step Post-a-Listing Wizard**: Photos first (camera/gallery, up to 8, client compression, drag-to-reorder, cover badge, per-image upload progress) → Category & Dynamic Details → Price & Condition → Location & Contact → Review & Publish, with local draft autosave.
- **Seller Lifecycle & Engagement**: My Listings dashboard (Active/Draft/Sold/Expired), Mark as Sold, 60-day auto-expiry with Renew, Favorites (optimistic heart toggle + offline cache), Recently Viewed, Saved Searches with new-listing alerts, Open Graph rich share links (`/share/listing/{id}`), post-sale buyer-to-seller reviews, verified-seller badges, report/block flows, and role-gated Admin Moderation Console (`/admin`).

### Security, Compliance & UX Polish
- **Auth & Sessions**: Argon2id password hashing (`pwdlib[argon2]`), email verification & password reset (pluggable email provider), short-lived JWT access tokens (15m) + rotating refresh tokens with reuse/family revocation, sliding-window rate limiting, strict CORS allowlist, Helmet-style security headers, and structured JSON request logging.
- **In-App Account Deletion**: Required by App Store & Google Play — `DELETE /api/v1/users/me` confirms password, anonymizes PII, revokes all tokens, removes active listings, and preserves chat/review referential integrity.
- **Adaptive Material 3 UI**: Custom Deep Teal (`#0F766E`) + Warm Coral-Orange (`#F97316`) Sell CTA theme in light & dark modes, 8-pt spacing scale, mobile bottom `NavigationBar` vs. desktop top navbar centered at `1200 px`, responsive 2/3/4/5-column grid, Hero transitions, shimmer skeletons, offline connectivity & Render cold-start *"Waking up the server…"* banners, English + Arabic RTL localization (`gen-l10n`), and AA contrast / 48 px tap targets.
- **Future Monetization Extension Points**: Feature flags (`promoted_listings_enabled`, `business_accounts_enabled`, `online_payments_enabled`), `is_featured`/`promoted_until` columns, and a clean `BasePaymentGateway` interface without implementing payments.

---

## Technical Highlights

### 1. Real-Time Chat Architecture (WebSocket + REST Fallback)
- **PostgreSQL as Source of Truth**: Every message (`text`, `image`, `offer`, `system`) is committed to Postgres before fan-out, guaranteeing zero message loss and ordered history with `sent → delivered → read` states.
- **One Thread per `(listing, buyer, seller)`**: Enforced via database unique constraint (`uq_conversation_tuple`).
- **Dual-Mode Auth & Resilient Client**: Authenticates WebSockets via `?token=<jwt>` (required for Flutter Web where browser `WebSocket` cannot send custom headers) or an initial JSON auth frame, while stripping query strings from HTTP logs. The Flutter `ChatHubNotifier` reconnects with capped exponential backoff (`1s → 30s`) and transparently falls back to `POST /api/v1/conversations/{id}/messages` + periodic sync whenever the socket is unavailable.
- **Horizontal Scaling Ready**: WebSocket delivery lives behind `BaseConnectionManager` (`InMemoryConnectionManager` for single-dyno Render; drop-in `RedisPubSubConnectionManager` for multi-instance deployments).

### 2. Presigned Direct-to-Storage Image Pipeline
- Client compresses images before requesting a presigned PUT URL (`POST /api/v1/uploads/presign`), keeping binary payloads off the 512 MB Render web dyno.
- Upon upload completion (`POST /api/v1/uploads/complete`), the backend verifies actual image magic bytes via Pillow (rejecting spoofed MIME types), generates a 480 px WebP thumbnail, records dimensions, and cleans up both original + thumbnail objects whenever an image or listing is deleted.
- `LocalDiskStorageAdapter` implements HMAC-signed local upload URLs (`/api/v1/uploads/local/{token}`) so local dev exercises the exact same client flow as Cloudflare R2 / Supabase Storage in production.

### 3. Category-Driven Dynamic Forms & JSONB Validation
- Each category owns typed attribute definitions in `category_attributes` (`select`, `text`, `number`, `boolean`, unit, filterable, required).
- The Flutter post-listing wizard and search filter panel dynamically render controls from the API's category schema, while the backend validates `listings.attributes` JSONB strictly against those definitions (`app/services/attributes.py`).

### 4. Search, Geospatial Distance & Cursor Pagination
- A Postgres trigger (`trg_listings_search_vector`) automatically maintains weighted `TSVECTOR` (`title` A, `brand` B, `description` C) alongside a `GIN (gin_trgm_ops)` trigram index for typo tolerance.
- `sort=nearest` computes Haversine great-circle distance directly in SQL and pairs seamlessly with URL-safe Base64 keyset cursors (`(sort_value, id)`) so infinite scroll never skips or duplicates rows.

---

## Quick Start

```bash
# 1. Start PostgreSQL 16
docker compose -f infra/docker-compose.yml up -d postgres

# 2. Backend: install, migrate, seed, run
cd backend
cp .env.example .env
python3 -m venv .venv && source .venv/bin/activate
pip install -e ".[dev]"
alembic upgrade head
python -m app.seed
uvicorn app.main:app --reload --port 8000

# 3. Flutter app (in a second terminal)
cd app
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
flutter run -d chrome --web-port 3000 --dart-define=API_BASE_URL=http://localhost:8000
```

### Running Tests & Linters
```bash
# Backend
cd backend
ruff check app tests
ruff format --check app tests
mypy app
pytest -v

# Flutter
cd app
flutter analyze
flutter test
```

---

## Repository Layout

```text
/
├── app/                 # Flutter app (Web, Android, iOS) — Riverpod, go_router, Dio, Freezed
├── backend/             # Python 3.12 FastAPI API, SQLAlchemy 2, Alembic, pytest
├── docs/                # CURRENT_STATE, ARCHITECTURE, ASSUMPTIONS, DEPLOYMENT, IMAGE_ATTRIBUTIONS
├── infra/               # Dockerfile, docker-compose.yml, render.yaml
├── .github/workflows/   # ci.yml & deploy_vercel.yml
└── vercel.json          # SPA deep-link rewrites + security headers
```

---

## License

MIT License — Built as a commercial-grade full-stack Flutter + Python showcase by **Fisum Teshome**.

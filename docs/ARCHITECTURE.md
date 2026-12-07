# Bazaar Marketplace — System Architecture

Bazaar is a commercial-grade C2C classifieds marketplace with a single Flutter codebase serving **Web, Android, and iOS**, backed by a **Python 3.12 / FastAPI / PostgreSQL** API supporting real-time WebSocket chat, presigned direct-to-storage image uploads, full-text & geospatial search, moderation, and push notifications.

---

## 1. High-Level Architecture

```mermaid
flowchart LR
    subgraph Clients["Flutter Clients (Single Codebase in /app)"]
        Web["Flutter Web\n(Vercel Static SPA)"]
        Android["Android App\n(APK / Play Store)"]
        iOS["iOS App\n(App Store)"]
    end

    subgraph Backend["FastAPI Backend (/backend on Render)"]
        API["REST API (/api/v1)\nAuth · Listings · Search · Reviews · Admin"]
        WS["WebSocket Gateway\n(/api/v1/ws/chat)"]
        OG["Open Graph Share Page\n(/share/listing/{id})"]
        Jobs["Background Jobs\n(Auto-Expiry · Saved Search Alerts)"]
        ConnMgr["ConnectionManager Interface\n(InMemory -> Redis Pub/Sub)"]
    end

    subgraph Data["Managed Data & External Services"]
        PG[("PostgreSQL 16 (Neon)\nRelational + JSONB + FTS + pg_trgm")]
        Obj[("Object Storage\nCloudflare R2 / Supabase / LocalDisk")]
        FCM["Firebase Cloud Messaging\n(Push Notifications)"]
        Email["Email Provider Interface\n(Console Dev / SMTP / Resend)"]
    end

    Web & Android & iOS -->|HTTPS + JWT / Dio| API
    Web & Android & iOS <-->|WSS + JWT| WS
    Web & Android & iOS -->|Direct Presigned PUT| Obj
    Clients -->|Open Graph Preview| OG

    API & WS & OG & Jobs --> PG
    WS --> ConnMgr
    API --> Obj
    API & WS --> FCM
    API --> Email
```

---

## 2. Repository Layout

```text
/
├── app/                     # Flutter app (Web + Android + iOS)
│   ├── lib/
│   │   ├── core/            # Config, Material 3 theme, Dio network, go_router, errors, storage, analytics, connectivity
│   │   ├── l10n/            # ARB localization (English + Arabic RTL-ready)
│   │   ├── shared/          # ListingCard, responsive shell, skeletons, empty/error widgets, report dialog
│   │   └── features/        # Feature-first modules:
│   │       ├── auth/
│   │       ├── listings/
│   │       ├── search/
│   │       ├── post_listing/
│   │       ├── favorites/
│   │       ├── chat/
│   │       ├── profile/
│   │       └── admin/
│   ├── test/                # Unit, widget, and integration-flow tests
│   └── android/, ios/, web/
├── backend/                 # Python 3.12 + FastAPI + SQLAlchemy 2 + Alembic
│   ├── app/
│   │   ├── api/v1/          # Versioned routers (auth, users, categories, listings, uploads, favorites, chat, reviews, reports, notifications, saved_searches, admin, config)
│   │   ├── core/            # Settings, security (Argon2, JWT, headers), logging, rate limiting, errors, feature flags
│   │   ├── db/              # Async SQLAlchemy engine, Base, session dependency
│   │   ├── models/          # 15 SQLAlchemy 2 ORM models
│   │   ├── schemas/         # Pydantic v2 request/response DTOs
│   │   ├── services/        # Storage adapters, email providers, push notifications, WS connection manager, attribute validator, image processor
│   │   ├── jobs/            # Listing auto-expiry & saved-search alert worker
│   │   └── seed.py          # Idempotent demo seeder (5 users, 8 root + 32 subcategories, 48 listings)
│   ├── alembic/             # Database migrations
│   └── tests/               # Pytest async test suite against PostgreSQL
├── docs/                    # Architecture, assumptions, current state, deployment, image attributions
├── infra/                   # Dockerfile, docker-compose.yml (Postgres 16), render.yaml
├── .github/workflows/       # CI (backend + Flutter) & Vercel Web deployment
└── vercel.json              # Vercel SPA routing configuration
```

---

## 3. Database Schema & Indexing Strategy

PostgreSQL 16 is the single source of truth across 15 core tables:

- **`users`**: Accounts, Argon2 password hashes, `role` (`user` | `admin`), `is_verified_email`, `is_verified_seller`, `is_banned`, soft-anonymization flags (`is_deleted`, `deleted_at`), denormalized `rating_avg` & `rating_count`, hashed verification/reset tokens.
- **`refresh_tokens`**: SHA-256 hashed rotating refresh tokens grouped by `family_id` with `revoked_at` & `replaced_by_id`. Reuse of a revoked token invalidates the entire family to neutralize token theft.
- **`categories`**: Hierarchical (`parent_id` self-FK) with `slug`, `name`, `icon`, `sort_order`. Seeded with 8 root categories (`Electronics`, `Furniture`, `Clothes`, `Home & Kitchen`, `Accessories`, `Sports`, `Vehicles`, `Other`) and 32 subcategories.
- **`category_attributes`**: Per-category dynamic field definitions (`key`, `label`, `field_type`, `options` JSONB, `unit`, `is_required`, `is_filterable`). Used both by the backend validator (validating `listings.attributes` JSONB) and by the Flutter post-listing wizard / search filters to render category-specific inputs dynamically.
- **`listings`**: Core classifieds entity with `price Numeric(12,2)`, `currency`, `negotiable`, `condition` (`new`, `like_new`, `used`), `quantity`, `brand`, `size`, `attributes` JSONB, `city`/`region`/`lat`/`lng`, seller contact fields (`contact_name`, `contact_phone`, `whatsapp_handle`, `telegram_handle`, `preferred_contact`), lifecycle `status` (`draft`, `active`, `sold`, `expired`, `removed`), `views_count`, `expires_at` (+60 days default), monetization extension columns (`is_featured`, `promoted_until`), and `search_vector` (`TSVECTOR`).
- **`listing_images`**: Up to 8 images per listing with `storage_key`, `url`, `thumbnail_url`, `width`, `height`, `size_bytes`, `content_type`, `sort_order`, `is_cover`.
- **`favorites`**: Composite PK `(user_id, listing_id)`.
- **`saved_searches`**: User-saved filter presets (`query_params` JSONB) with `alerts_enabled` and `last_notified_at`.
- **`conversations`**: Unique constraint on `(listing_id, buyer_id, seller_id)` enforcing one thread per buyer/seller/listing tuple, storing `last_message_at`, `last_message_preview`, `buyer_unread_count`, and `seller_unread_count` for fast inbox sorting.
- **`messages`**: Immutable message log with `message_type` (`text`, `image`, `offer`, `system`), `body`, `image_url`, `offer_amount`, delivery/read state (`sent`, `delivered`, `read`), `delivered_at`, `read_at`.
- **`reviews`**: Post-sale buyer-to-seller ratings (`1..5` + comment), unique per `(listing_id, reviewer_id)`, gated by listing `status == 'sold'` and verified conversation participation.
- **`reports`**: User-submitted abuse reports targeting either a `listing` or a `user`, with moderation `status` (`open`, `reviewed`, `resolved`, `dismissed`), `resolution_note`, and `resolved_by`.
- **`blocks`**: Composite PK `(blocker_id, blocked_id)` preventing chat initiation and message delivery between blocked parties.
- **`notifications`**: In-app notification inbox (new messages, listing expiry, saved-search matches, moderation actions).
- **`device_tokens`**: FCM push registration tokens per `(user_id, platform)`, automatically pruned on FCM `UnregisteredError`.

### Key Indexes
- Composite B-tree index on `listings (status, created_at DESC, id DESC)` for cursor-paginated feeds.
- B-tree indexes on `category_id`, `subcategory_id`, `price`, `city`, `condition`, `size`, `negotiable`, `seller_id`, `expires_at`.
- `GIN` index on `listings.search_vector` (weighted English full-text search: title A, brand B, description C).
- `GIN (gin_trgm_ops)` index on `listings.title` for typo-tolerant substring matching.
- `GIN` index on `listings.attributes` for JSONB attribute filtering.
- Composite index on `messages (conversation_id, created_at DESC, id DESC)` for fast chat history cursor pagination.

---

## 4. Security & Privacy Architecture

1. **Password Hashing**: Argon2id via `pwdlib[argon2]` (`argon2-cffi`).
2. **Token Lifecycle**:
   - Short-lived JWT access tokens (HS256, 15 min TTL, claims: `sub`, `role`, `typ`, `jti`, `iat`, `exp`).
   - Opaque high-entropy refresh tokens (30 days TTL), SHA-256 hashed at rest, rotated on every refresh with family revocation on replay.
3. **Contact Privacy / Anti-Scraping**:
   - Public listing responses return `has_phone: bool`, `contact_name`, and `preferred_contact`, omitting `contact_phone`, `whatsapp_handle`, and `telegram_handle`.
   - Authenticated users call `POST /api/v1/listings/{id}/reveal-contact` (rate-limited per user) to reveal seller contact details on explicit tap.
4. **Rate Limiting**:
   - Sliding-window limiter behind a `RateLimiter` interface (in-memory for single Render dyno, Redis-ready) protecting `/auth/*` (login, register, reset), `/reveal-contact`, and chat message sends.
5. **Security Headers & CORS**:
   - Strict CORS allowlist parsed from `CORS_ORIGINS`.
   - Middleware injects `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: strict-origin-when-cross-origin`, `Permissions-Policy`, `Strict-Transport-Security` (when HTTPS), and `Content-Security-Policy` (relaxed only for Swagger UI `/docs`).
6. **Account Deletion (App Store / Play Store Compliance)**:
   - `DELETE /api/v1/users/me` requires current password confirmation, anonymizes PII (`email`, `full_name`, `phone`, `bio`, `avatar_url`), revokes all refresh tokens, deletes device tokens, marks active listings `removed`, and preserves chat/review referential integrity.
7. **Authorization**:
   - Resource ownership checks enforce that only `listing.seller_id == current_user.id` (or `role == 'admin'`) can update, delete, mark sold, or renew a listing.
   - All `/api/v1/admin/*` endpoints require `role == 'admin'`.

---

## 5. Presigned Direct-to-Storage Image Pipeline

```mermaid
sequenceDiagram
    participant Client as Flutter Client
    participant API as FastAPI Backend
    participant Storage as R2 / Supabase / LocalDisk

    Client->>Client: Compress image (max 1600px, JPEG/WebP)
    Client->>API: POST /api/v1/uploads/presign (content_type, size_bytes, purpose)
    API->>API: Validate MIME & <= 8 MB limit
    API-->>Client: upload_url, storage_key, headers, upload_token
    Client->>Storage: PUT binary bytes directly to upload_url
    Storage-->>Client: 200 OK
    Client->>API: POST /api/v1/uploads/complete (storage_key, listing_id?)
    API->>Storage: Read object header & validate magic bytes
    API->>API: Generate 400px thumbnail (Pillow)
    API->>Storage: Store thumbnail alongside original
    API-->>Client: {url, thumbnail_url, width, height, size_bytes, storage_key}
```

- **Local Development**: `LocalDiskStorageAdapter` returns a short-lived HMAC-signed local upload URL (`/api/v1/uploads/local/{token}`) and serves uploaded files under `/media/{key}` — the client code path is 100% identical to production R2/S3!
- **Cleanup**: Deleting a listing or listing image removes both the original and thumbnail keys from storage.

---

## 6. Real-Time Chat Architecture

- **Source of Truth**: Every message is persisted to PostgreSQL before broadcasting; clients deduplicate by `client_temp_id` / server `id`.
- **WebSocket Protocol (`/api/v1/ws/chat`)**:
  - Authenticates via `?token=<jwt>` (required for Flutter Web where browser `WebSocket` cannot attach `Authorization` headers) or an initial `{"type": "auth", "token": "..."}` frame.
  - Client → Server events: `message.send`, `message.delivered`, `message.read`, `typing.start`, `typing.stop`, `ping`.
  - Server → Client events: `message.new`, `message.ack`, `message.status`, `typing`, `error`, `pong`.
- **Scaling Interface**: `BaseConnectionManager` abstracts `connect`, `disconnect`, `send_to_user`, and `publish_event`. Default `InMemoryConnectionManager` runs with zero extra infra on Render's single free dyno; swapping in a `RedisPubSubConnectionManager` requires no router changes.
- **Resilience & Fallback**: Flutter chat client reconnects with capped exponential backoff (1s → 2s → 4s → 8s → 16s → 30s). If the socket is down (e.g., Render waking up or flaky mobile network), sending automatically falls back to `POST /api/v1/conversations/{id}/messages` and periodic `GET` sync.

---

## 7. Search, Filtering & Pagination

- **Full-Text + Fuzzy Search**: Combines `search_vector @@ websearch_to_tsquery('english', :q)` with `pg_trgm` `similarity(title, :q) > 0.2` or `ILIKE` fallback for short queries.
- **Filters**: `category_id`/`category_slug`, `subcategory_id`, `price_min`, `price_max`, `city`, `condition`, `size`, `negotiable`, `has_photos`, and dynamic `attributes` JSONB containment.
- **Geospatial Sort (`sort=nearest`)**: Computes Haversine distance in SQL when `lat` and `lng` query parameters are provided and returns `distance_km` per item.
- **Cursor Pagination**: Encodes `(sort_value, created_at, id)` into an opaque URL-safe Base64 cursor so listings never duplicate or skip when new items are posted mid-scroll.

---

## 8. Flutter Client Architecture (`/app`)

- **State Management**: `flutter_riverpod` (`NotifierProvider` / `AsyncNotifierProvider` / `FutureProvider`), completely replacing `Provider`.
- **Routing**: `go_router` with `usePathUrlStrategy()` (clean URLs like `/listing/42`, `/seller/7`, `/chat/15`, `/admin`), ShellRoute with adaptive navigation:
  - Mobile (`< 900 px`): Material 3 `NavigationBar` (Home, Search, accented centered **Sell** button, Chats with unread badge, Profile).
  - Desktop Web (`>= 900 px`): Persistent top bar (Bazaar logo, full search bar, **Sell** CTA button, Chats badge, Favorites, Profile/Admin menu) with body centered at max width `1200 px`.
  - Responsive Grid: 2 cols (`< 600 px`), 3 cols (`600–899 px`), 4 cols (`900–1199 px`), 5 cols (`>= 1200 px`).
- **Networking**: `Dio` configured via `--dart-define=API_BASE_URL` with:
  1. `AuthInterceptor`: attaches JWT, locks & refreshes rotating token on `401`, retries queued requests once.
  2. `ColdStartInterceptor`: tracks slow initial requests (> 4s) and triggers a non-intrusive *"Waking up the server..."* banner tailored to Render's free-tier spin-down.
  3. Exponential retry on transient network/502/503/504 failures for idempotent GETs.
- **Offline Support**: `SharedPreferences` JSON cache for the latest Home feed, categories, favorites, and recently viewed items + `connectivity_plus` live banner + retry buttons on all error states.
- **Monetization & Payments Extension Points**:
  - Feature flags returned by `GET /api/v1/config` (`promoted_listings_enabled`, `business_accounts_enabled`, `online_payments_enabled` — all `false` by default).
  - `Listing` schema includes `is_featured` and `promoted_until`; `PaymentGateway` abstract contract documented without implementing checkout.

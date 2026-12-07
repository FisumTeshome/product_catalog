# Assumptions & Design Decisions

This document records the product, technical, security, and hosting decisions made during the transformation of `product_catalog` into **Bazaar**, without blocking for clarification.

---

## 1. Product & Domain Assumptions

1. **Marketplace Name & Identity**: Branded as **Bazaar** ("Buy & Sell Locally"), Android `applicationId` = `com.fisum.bazaar`, iOS bundle identifier = `com.fisum.bazaar`, Dart package name = `bazaar_app` inside `/app`.
2. **No In-App Payments / No Cart**: Consistent with classifieds marketplaces (OLX, Jiji, Facebook Marketplace), buyers and sellers negotiate via real-time chat or direct phone/WhatsApp/Telegram and complete transactions offline. A `PaymentGateway` interface and `feature_flags` (`online_payments_enabled`, `promoted_listings_enabled`, `business_accounts_enabled`) are wired as zero-cost extension points for future monetization.
3. **Default Currency**: `USD` (`$`) is the default currency for seeded items and the posting form, with multi-currency support (`USD`, `EUR`, `GBP`, `ETB`, `KES`, `NGN`, `AED`) stored per listing as a 3-letter ISO-4217 code so listings can support regional markets cleanly.
4. **Listing Lifecycle & Expiry**:
   - Published listings expire after **60 days** by default (`expires_at = now() + 60 days`).
   - Sellers can **Renew** an active or expired listing to reset `expires_at` by another 60 days (and restore status to `active`).
   - A scheduled job (`app/jobs/expire_listings.py`, also triggered periodically inside FastAPI lifespan when `ENABLE_BACKGROUND_SCHEDULER=true`) transitions overdue `active` listings to `expired` and creates an in-app notification.
5. **Email Verification Policy**:
   - Registration creates an active account and immediately issues JWT + refresh tokens so onboarding is frictionless in demos and mobile apps, while marking `is_verified_email = false` and logging/sending a verification link + 6-digit code.
   - An in-app verification banner prompts unverified users to verify; production deployments can toggle `REQUIRE_VERIFIED_EMAIL_TO_POST=true` via env var.
6. **Reviews Eligibility**:
   - Only a buyer who participated in a conversation with the seller on a listing whose status is `sold` may submit one review (`1..5` stars + optional comment) for that listing. Self-reviews are strictly rejected.
7. **Phone Number & Contact Protection**:
   - Seller phone numbers and WhatsApp/Telegram handles are stripped from public listing responses and only returned to authenticated users via `POST /api/v1/listings/{id}/reveal-contact` (rate-limited to 20 reveals/hour per user) when the user explicitly taps **"Show phone number"**.
8. **Safety & Legal Pages**:
   - In-app Terms of Service, Privacy Policy, and Safety Tips screens are included as clear placeholder templates with marketplace-specific guidance ("Meet in a well-lit public place", "Inspect before paying", "Never wire deposits to strangers"). They should be reviewed by counsel before commercial launch.

---

## 2. Technical & Security Assumptions

1. **Web Token Storage Trade-off**:
   - **Android & iOS**: Tokens are stored in hardware-backed Keystore / Keychain via `flutter_secure_storage`.
   - **Flutter Web**: `flutter_secure_storage` uses WebCrypto + `localStorage` under the hood, which remains accessible to any script running on the same origin (XSS risk). For this single-API SPA deployed on a separate origin from the backend (Vercel frontend → Render API), cross-site `SameSite=Strict` HttpOnly cookies are blocked or fragile in Safari/iOS ITP without a shared apex domain. Therefore, web uses an in-memory access token with `flutter_secure_storage` (WebCrypto) for the rotating refresh token, mitigated by:
     - Short-lived access tokens (15 min)
     - Strict refresh-token rotation with reuse/family revocation
     - Strict CSP headers and zero `innerHTML` usage in Flutter Web.
   - Production custom-domain deployments hosting frontend and API under the same apex domain (e.g., `bazaar.example.com` and `api.bazaar.example.com`) can upgrade web refresh tokens to `HttpOnly; Secure; SameSite=Lax` cookies.
2. **WebSocket Authentication on Flutter Web**:
   - Browser `WebSocket` APIs cannot send custom HTTP headers (`Authorization`). The WebSocket endpoint accepts the short-lived JWT via query parameter `?token=...` OR an initial `{"type": "auth", "token": "..."}` JSON frame immediately after connect. Access logs strip query strings on `/ws/chat` so tokens are not leaked to logs.
3. **Database Engine for Tests**:
   - Because the backend relies on PostgreSQL-specific capabilities (`JSONB`, `TSVECTOR`, `pg_trgm`, `GIN` indexes, `UUID`), tests run against a real PostgreSQL 16 database (local Docker container or GitHub Actions Postgres service) rather than SQLite mocks.
4. **Image Storage & Processing**:
   - Direct client-to-storage presigned PUT uploads keep binary traffic off the Render web dyno (512 MB RAM).
   - The Flutter client compresses and resizes photos to max 1600 px JPEG (`quality: 82`) inside a Dart `compute()` isolate via `package:image` before uploading — giving identical cross-platform compression on Android, iOS, and Web without platform-plugin Web gaps.
   - Server-side validation verifies content type, byte length (<= 8 MB), and image magic bytes (`Pillow` verification) and generates a 480 px WebP thumbnail upon upload completion.
   - `LocalDiskStorageAdapter` mirrors the exact presign → upload → complete lifecycle for zero-config local development.
5. **Firebase / Push Notifications & Analytics**:
   - `firebase_messaging` and analytics hooks are integrated behind clean interfaces and runtime flags (`ENABLE_FIREBASE=false` by default in dev/CI so builds succeed without private `google-services.json` / `GoogleService-Info.plist` secrets).
   - On the backend, if `FCM_CREDENTIALS_JSON` is absent, push sends are safely logged by `ConsolePushService`; once configured, `FCMPushService` sends real notifications and automatically removes `UnregisteredError` tokens from `device_tokens`.
6. **Localization & RTL**:
   - Flutter `gen-l10n` ARB files ship with **English (`en`)** as primary and **Arabic (`ar`)** included to verify RTL mirroring, typography, and directional icons (`EdgeInsetsDirectional`, `Icons.arrow_forward` mirroring) out of the box.

---

## 3. Verified Free-Tier Provider Limits (Checked for Deployment Design)

| Layer | Recommended Provider | Verified Free-Tier Limits | Architectural Impact |
| --- | --- | --- | --- |
| **Backend API** | **Render** (Web Service, Free) | 512 MB RAM, shared CPU, 750 free instance hrs/mo, 5 GB egress/mo, 500 build mins/mo. **Auto-sleeps after 15 min idle; 30–60s cold start.** | App displays a friendly *"Waking up the server…"* indicator when requests exceed 4s; WebSocket client auto-reconnects with exponential backoff and falls back to REST. Single-worker uvicorn (`--workers 1`) keeps RAM well under 512 MB. |
| **PostgreSQL** | **Neon** (Free) | **1 GB storage/project** (20 GB account-wide), **100 CU-hours/mo** (~400 active hrs at 0.25 CU), autoscales up to 2 CU, scales to zero after 5 min idle, 5 GB egress/mo, no credit card, **does not expire** (unlike Render's 30-day Postgres). | Preferred over Render Postgres (which deletes free DBs after 30 days). Uses pooled connection string + `pool_pre_ping=True` and small pool (`pool_size=5, max_overflow=5`) to handle scale-to-zero cleanly. |
| **Object Storage** | **Cloudflare R2** (Preferred) | **10 GB/mo storage**, 1M Class A (write) ops/mo, 10M Class B (read) ops/mo, **zero egress fees**. (Public `r2.dev` is rate-limited; attach custom domain for production). | Best fit for image-heavy classifieds feeds because zero egress prevents bandwidth surprises. |
| **Storage Alt 1** | **Supabase Storage** (Free) | 1 GB file storage, 5 GB egress/mo; **pauses after 7 days of inactivity**. | Supported via identical S3-compatible presign adapter; good if already using Supabase. |
| **Storage Alt 2** | **Cloudinary** (Free) | **25 shared credits/mo** (1 credit = 1 GB storage OR 1 GB bandwidth OR 1,000 transformations). | Documented in `DEPLOYMENT.md`; watch transformation counts on listing grids. |
| **Web Hosting** | **Vercel** (Hobby Free) | 100 GB Fast Data Transfer/mo, 100 deployments/day, 45 min build timeout, **non-commercial / hobby use only** (upgrade to Pro for commercial launch). | Flutter isn't preinstalled on Vercel build VMs, so GitHub Actions builds `flutter build web --release --dart-define=API_BASE_URL=...` and deploys the static `app/build/web` directory via Vercel CLI/Action with SPA rewrites. |

---

## 4. Seed Data & Image Attribution

- Seed data includes **5 demo accounts** (1 admin, 4 sellers/buyers), **8 root categories + 32 subcategories**, dynamic `category_attributes` definitions for every category, **48 realistic listings** across cities with lat/lng coordinates, plus demo conversations, messages, favorites, and seller reviews.
- All demo listing photos use free-to-use Unsplash License images; photographer/URL attributions are tracked in `/docs/IMAGE_ATTRIBUTIONS.md`.

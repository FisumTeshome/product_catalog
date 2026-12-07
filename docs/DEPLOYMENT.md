# Bazaar Marketplace — Production & Local Deployment Guide

This step-by-step guide walks through running Bazaar locally and deploying the entire stack on verified free tiers:

- **Database**: Neon Postgres (Free: 1 GB/project, 100 CU-hours/mo, scales to zero, does not expire)
- **Object Storage**: Cloudflare R2 (Preferred Free: 10 GB storage, 1M writes, 10M reads, **$0 egress**) — alternatives: Supabase Storage or Cloudinary
- **Backend API**: Render Web Service (Free: 512 MB RAM, 750 hrs/mo, auto-sleeps after 15 min idle)
- **Web App**: Vercel Static Hosting built via GitHub Actions (Hobby Free: 100 GB/mo bandwidth, non-commercial; Pro for commercial launch)
- **Android APK & Push**: Release keystore + Firebase Cloud Messaging (FCM)

---

## 1. Local Development Setup

### Prerequisites
- Docker & Docker Compose
- Python 3.12+
- Flutter 3.38+ / 3.41+ (stable channel)
- Android SDK + JDK 17 (only needed for Android APK builds)

### Step 1: Start Local PostgreSQL 16
```bash
docker compose -f infra/docker-compose.yml up -d postgres
```
Default credentials (`infra/docker-compose.yml`):
- Host: `localhost`, Port: `5433` (override via `POSTGRES_PORT`)
- DB: `bazaar`, User: `bazaar`, Password: `bazaar_dev_password`

### Step 2: Configure, Migrate & Seed the Backend
```bash
cd backend
cp .env.example .env
python3 -m venv .venv
source .venv/bin/activate
pip install -e ".[dev]"

# Apply Alembic schema migrations (creates 15 tables + FTS triggers + pg_trgm indexes)
alembic upgrade head

# Seed 5 demo users, 8 root + 32 subcategories, 48 listings, sample chats & reviews
python -m app.seed

# Start FastAPI dev server (API at /api/v1, Swagger docs at /docs, Health at /health)
uvicorn app.main:app --reload --port 8000
```

### Step 3: Run the Flutter App (Web / Android / iOS)
```bash
cd app
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n

# Web (Chrome)
flutter run -d chrome --web-port 3000 --dart-define=API_BASE_URL=http://localhost:8000

# Android Emulator (10.0.2.2 maps to host localhost)
flutter run -d android --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

---

## 2. Database Deployment — Neon Postgres (Free Tier)

> **Why Neon instead of Render Postgres?** Render's free PostgreSQL databases expire and are deleted after **30 days**. Neon's free tier does not expire and provides **1 GB storage per project** and **100 CU-hours/month** (~400 active hours at 0.25 CU, with automatic scale-to-zero after 5 min idle).

1. Create a free account at [neon.tech](https://neon.tech) and create a project named `bazaar-prod` in the region closest to your Render deployment (e.g., Frankfurt or Virginia).
2. Copy the **Pooled connection string** (ends with `?sslmode=require`).
3. Convert the scheme for SQLAlchemy AsyncPG (or leave `postgresql://` — `app/core/config.py` normalizes `postgres://` and `postgresql://` to `postgresql+asyncpg://` automatically):
   ```text
   postgresql+asyncpg://<user>:<pass>@<endpoint>-pooler.<region>.aws.neon.tech/neondb?ssl=require
   ```
4. Migrations run automatically on every Render container boot via `infra/Dockerfile`'s entrypoint (`alembic upgrade head && exec uvicorn ...`).
5. Seed initial categories and optional demo listings once from your local machine:
   ```bash
   DATABASE_URL="postgresql+asyncpg://..." python -m app.seed
   ```

---

## 3. Image Storage Setup (Pick One)

### Option A (Recommended): Cloudflare R2
- **Verified Free Tier**: 10 GB storage/mo, 1,000,000 Class A (write) ops/mo, 10,000,000 Class B (read) ops/mo, **$0 egress fees**.
- **Setup**:
  1. In Cloudflare Dashboard → **R2 Object Storage** → Create bucket `bazaar-media`.
  2. Attach a custom domain (e.g. `media.yourdomain.com`) OR enable `r2.dev` public URL for testing (note: `r2.dev` is rate-limited; use a custom domain for production).
  3. Configure **CORS Policy** on the R2 bucket to allow browser direct `PUT` uploads from your Vercel origin:
     ```json
     [
       {
         "AllowedOrigins": ["https://your-app.vercel.app", "http://localhost:3000"],
         "AllowedMethods": ["GET", "PUT", "HEAD"],
         "AllowedHeaders": ["Content-Type", "Content-Length"],
         "MaxAgeSeconds": 3600
       }
     ]
     ```
  4. Create an **R2 API Token** with *Object Read & Write* scoped to `bazaar-media`.
  5. Set these Render env vars:
     - `STORAGE_BACKEND=s3`
     - `S3_ENDPOINT_URL=https://<ACCOUNT_ID>.r2.cloudflarestorage.com`
     - `S3_REGION=auto`
     - `S3_BUCKET_NAME=bazaar-media`
     - `S3_ACCESS_KEY_ID=<token access key>`
     - `S3_SECRET_ACCESS_KEY=<token secret key>`
     - `S3_PUBLIC_BASE_URL=https://media.yourdomain.com`

### Option B: Supabase Storage (S3-Compatible)
- **Verified Free Tier**: 1 GB file storage, 5 GB egress/mo. *Caveat: Free Supabase projects pause after 7 days of inactivity.*
- Enable S3 Protocol in **Supabase → Project Settings → Storage**, create a public bucket `bazaar-media`, and plug the Supabase S3 endpoint, region, access key, and public bucket URL (`https://<ref>.supabase.co/storage/v1/object/public/bazaar-media`) into the exact same `S3_*` variables above.

### Option C: Cloudinary
- **Verified Free Tier**: 25 shared monthly credits (1 credit = 1 GB storage OR 1 GB bandwidth OR 1,000 transformations).
- Because transformations draw from the same 25-credit pool, avoid dynamic on-the-fly resize query parameters per grid card; serve fixed preset thumbnails.

---

## 4. Backend API Deployment — Render (Free Tier)

- **Verified Free Tier**: 512 MB RAM, shared CPU, 750 instance hours/mo, 5 GB outbound bandwidth/mo.
- **Cold-Start Behavior**: Free Render web services spin down after **15 minutes of inactivity** and take **30–60 seconds** to wake on the next request.
  - Bazaar's Flutter client automatically shows a non-intrusive *"Waking up the server…"* banner whenever an API call takes > 4 seconds, retries transient `502/503/504` GET responses, and automatically reconnects chat WebSockets with exponential backoff (falling back to REST `POST` so messages never drop).
- **Deploy Steps**:
  1. Connect this GitHub repo in [dashboard.render.com](https://dashboard.render.com) → **New → Blueprint** (reads `infra/render.yaml`) OR **New → Web Service → Docker** (`Dockerfile Path: ./infra/Dockerfile`, `Docker Context: .`).
  2. Set the secret environment variables:
     - `DATABASE_URL` (Neon pooled URL)
     - `JWT_SECRET_KEY` (`openssl rand -hex 32`)
     - `UPLOAD_SIGNING_SECRET` (`openssl rand -hex 32`)
     - `CORS_ORIGINS` (`https://your-app.vercel.app`)
     - `WEB_APP_URL` (`https://your-app.vercel.app`)
     - `API_PUBLIC_URL` (`https://bazaar-api.onrender.com`)
     - Storage vars (`STORAGE_BACKEND=s3`, `S3_*`)
     - Optional email (`EMAIL_PROVIDER=resend`, `RESEND_API_KEY=...`, `EMAIL_FROM=...`)
     - Optional push (`FCM_CREDENTIALS_JSON=...`)
  3. Verify `GET https://bazaar-api.onrender.com/health` returns `{"status":"ok","database":"connected"}` and `GET /docs` renders the OpenAPI documentation.

---

## 5. Flutter Web Deployment — Vercel (via GitHub Actions CI)

Vercel's build environment does not preinstall the Flutter SDK. Therefore, `.github/workflows/deploy_vercel.yml` compiles the release web bundle in GitHub Actions and deploys the static `app/build/web` directory to Vercel.

### SPA Routing (`vercel.json`)
`vercel.json` rewrites every client-side route (such as `/listing/42`, `/seller/7`, `/chats/12`, `/admin`) to `/index.html` while keeping static assets (`/assets/*`, `/canvaskit/*`, `/icons/*`, `/favicon.ico`) served directly. Combined with `usePathUrlStrategy()` in `app/lib/main.dart`, deep links work cleanly without `#` hashes.

### Setup Steps
1. Create a Vercel project linked to your account and note your **Org ID**, **Project ID**, and a **Vercel Personal Token**.
2. In GitHub → **Repository Settings → Secrets and variables → Actions**, add:
   - `VERCEL_TOKEN`
   - `VERCEL_ORG_ID`
   - `VERCEL_PROJECT_ID`
   - `API_BASE_URL` (e.g., `https://bazaar-api.onrender.com`)
3. Push to `main` (or trigger **Run workflow** in GitHub Actions).
4. **Local manual web build**:
   ```bash
   cd app
   flutter build web --release --dart-define=API_BASE_URL=https://bazaar-api.onrender.com
   cp ../vercel.json build/web/vercel.json
   ```

---

## 6. Android Release Signing & APK Build

### Step 1: Generate an Untracked Release Keystore (Never Commit!)
```bash
keytool -genkey -v \
  -keystore app/android/bazaar-release-key.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias bazaar-release
```

### Step 2: Create `app/android/key.properties` (Git-Ignored)
Copy `app/android/key.properties.example` to `app/android/key.properties`:
```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=bazaar-release
storeFile=../bazaar-release-key.jks
```
Verify `.gitignore` excludes both `**/key.properties` and `**/*.jks`.

### Step 3: Build Release APK (or App Bundle for Play Store)
```bash
cd app
flutter build apk --release --dart-define=API_BASE_URL=https://bazaar-api.onrender.com
# Output: app/build/app/outputs/flutter-apk/app-release.apk

# For Google Play Store uploads:
flutter build appbundle --release --dart-define=API_BASE_URL=https://bazaar-api.onrender.com
```

---

## 7. Firebase Cloud Messaging (Push Notifications) Setup

Push notifications are gated behind `--dart-define=ENABLE_FIREBASE=true` so builds succeed out of the box without committing Firebase secrets.

1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com).
2. **Android**: Register app `com.fisum.bazaar`, download `google-services.json`, and place it at `app/android/app/google-services.json` (git-ignored). Add the Google Services Gradle plugin to `app/android/app/build.gradle.kts` when enabling.
3. **iOS**: Register bundle ID `com.fisum.bazaar`, download `GoogleService-Info.plist` to `app/ios/Runner/GoogleService-Info.plist` (git-ignored), upload your APNs key in Firebase Cloud Messaging settings.
4. **Backend**: In Firebase Project Settings → **Service accounts** → **Generate new private key**. Store the JSON content in Render's `FCM_CREDENTIALS_JSON` secret (and install optional `pip install ".[fcm]"`).
5. Build Flutter with `--dart-define=ENABLE_FIREBASE=true`. Invalid/unregistered tokens are automatically pruned from `device_tokens` on FCM `UnregisteredError`.

# Current State Analysis (`product_catalog` Baseline)

**Inspected Commit:** `d93b09b` (`Add working link to preview the app in README`)  
**Flutter SDK (environment):** Flutter 3.41.9 (stable), Dart 3.11.5  
**Target Transformation:** E-commerce mock catalog → Full-stack C2C Classifieds Marketplace (**Bazaar**)

---

## 1. Repository Structure (Pre-Migration)

The repository is currently a flat single-app Flutter template located at the repository root with no backend, no infrastructure definitions, and no technical documentation outside `README.md`.

```text
.
├── .github/workflows/deploy_vercel.yml   # CI builds Flutter web & deploys to Vercel
├── android/                              # Default com.example.product_catalog scaffold
├── ios/                                  # Default Runner scaffold
├── linux/, macos/, windows/              # Default desktop scaffolds
├── web/                                  # index.html, manifest.json, favicon.png/.ico
├── lib/
│   ├── main.dart                         # MaterialApp + ChangeNotifierProvider(CartProvider)
│   ├── models/
│   │   ├── product.dart                  # Immutable Product model (9 fields)
│   │   └── cart_item.dart                # Mutable quantity CartItem wrapper
│   ├── services/
│   │   └── product_service.dart          # Hardcoded list of 10 mock products w/ Future.delayed
│   ├── state/
│   │   └── cart_provider.dart            # In-memory ChangeNotifier shopping cart
│   ├── pages/
│   │   ├── product_list_page.dart        # Search + category dropdown + 2/3-col MasonryGridView
│   │   ├── product_detail_page.dart      # Single image, rating, stock, Add to Cart CTA
│   │   └── cart_page.dart                # Cart list + fake checkout snackbar
│   └── widgets/
│       ├── product_card.dart             # Card with CachedNetworkImage, price, stock, Add to Cart
│       ├── search_bar.dart               # Rounded grey TextField with clear button
│       └── filter_dropdown.dart          # Category DropdownButton with null-safe containment check
├── test/widget_test.dart                 # Broken default Flutter counter smoke test
├── pubspec.yaml                          # provider, http, cached_network_image, go_router, staggered_grid, intl
├── vercel.json                           # Static build + SPA catch-all rewrite
└── scripts/copy_favicon.ps1              # Windows helper to copy favicon.png -> favicon.ico
```

---

## 2. Widgets, Pages & State Audit

### State Management
- **Provider (`CartProvider`)**: In-memory `ChangeNotifier` holding `List<CartItem>`. No persistence across reloads; no user authentication; no backend sync.
- **Local `StatefulWidget` state**: `ProductListPage` owns `_products`, `_filteredProducts`, `_categories`, `_selectedCategory`, `_searchQuery`, and `_isLoading` directly inside `_ProductListPageState` with client-side `.where(...)` filtering.

### Routing & Navigation
- `go_router: ^16.2.4` is listed in `pubspec.yaml`, **but never used**. Navigation relies on `MaterialApp.routes` (`/cart`) and imperative `Navigator.push(MaterialPageRoute(...))`.
- Deep links to individual items (e.g., `/listing/123`) are not supported.

### UI & Widgets
- **Reusable / Keep & Evolve**:
  - Responsive multi-column grid concept (`ProductListPage` switches 2 vs 3 columns at 600 px; we will expand to 2 / 3 / 4 / 5 columns across mobile/tablet/desktop with a 1200 px max-width centered container).
  - `CachedNetworkImage` with placeholder and error fallback icon (`product_card.dart`, `product_detail_page.dart`).
  - Search input UX with clear icon (`widgets/search_bar.dart`) — note bug: `suffixIcon` checks `controller.text.isNotEmpty` without a `ValueListenableBuilder`, so visibility only updates when parent calls `setState`.
  - Defensive category dropdown value check (`widgets/filter_dropdown.dart`) preventing crashes when selected category isn't in the list.
  - Empty-state pattern (`_buildEmptyState` in `product_list_page.dart`) and snackbar feedback.
- **Remove / Replace**:
  - `CartProvider`, `CartItem`, `CartPage`, and the fake `"Checkout functionality would be implemented here"` flow — this marketplace connects buyers and sellers directly via chat and contact reveal rather than an in-app shopping cart.
  - `ProductService` hardcoded mock catalog (10 items) and stock/cart concepts.
  - Unused `http` package (replaced by `dio` with auth/refresh/retry interceptors) and `provider` (migrated to `flutter_riverpod`).
  - Default `Colors.blue` seed theme (replaced with custom Material 3 light/dark Bazaar brand theme: deep teal + warm coral-orange Sell CTA).

---

## 3. Deploy & Platform Configuration Audit

| Area | Current State | Gaps |
| --- | --- | --- |
| **Web / Vercel** | `vercel.json` points to `build/web/**` with catch-all route `/index.html`; `.github/workflows/deploy_vercel.yml` builds web on push to `main` using `subosito/flutter-action@v2` and deploys `build/web` via `amondnet/vercel-action@v20`. | No `--dart-define=API_BASE_URL` injection; `vercel.json` uses legacy v2 `builds`/`routes` format and needs adjustment for `/app` monorepo layout + clean path URL strategy; `web/index.html` and `manifest.json` still have default `product_catalog` titles and blue `#0175C2` theme color; `pubspec.yaml` declares `assets/images/` which does not exist on disk. |
| **Android** | `applicationId = "com.example.product_catalog"`, `android:label="product_catalog"`, debug signing used for release builds, default Flutter icon, no runtime permissions declared. | Needs unique app ID (`com.fisum.bazaar`), display name (`Bazaar`), adaptive launcher icon, splash styling, permissions (`INTERNET`, `CAMERA`, `READ_MEDIA_IMAGES`, `POST_NOTIFICATIONS`), deep-link intent filters, and keystore-based release signing via untracked `key.properties`. |
| **iOS** | Default `Info.plist` with `CFBundleDisplayName = Product Catalog`, no camera/photo library usage descriptions, no deep-link URL types. | Needs display name `Bazaar`, `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSLocationWhenInUseUsageDescription`, and Universal Links documentation. |
| **Backend & DB** | None. | Full FastAPI + PostgreSQL + Alembic + S3/R2/Local storage + WebSocket chat + FCM push backend required under `/backend`. |
| **Tests & CI** | `test/widget_test.dart` tests the template Counter app (fails against `MyApp`); CI runs no analyzer or tests before deploying. | Needs full Python test/lint/typecheck pipeline (`ruff`, `mypy`, `pytest`) and Flutter lint/unit/widget/integration tests in GitHub Actions. |

---

## 4. Known Bugs & Gaps Found During Inspection

1. **Broken `test/widget_test.dart`**: Still looks for `'0'` and `Icons.add` from `flutter create`; fails immediately on `flutter test`.
2. **Stale cart button in `ProductCard`**: Uses `Provider.of<CartProvider>(context, listen: false)` so button label `"In Cart (N)"` does not reactively rebuild when cart changes elsewhere.
3. **Missing `assets/images/` directory**: Declared in `pubspec.yaml` but absent from the repository.
4. **Unused dependencies**: `go_router` and `http` are installed in `pubspec.yaml` without being imported anywhere.
5. **No dark theme, no localization, no accessibility semantics, no offline caching, no security headers or authentication**.
6. **Hardcoded Unsplash URLs with no attribution record** and non-marketplace stock quantities.

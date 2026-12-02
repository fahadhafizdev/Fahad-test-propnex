# Product Catalog App (Flutter + Provider + Clean Architecture)

Mobile catalog and inventory manager built with Flutter using Clean Architecture, `Provider` state management, `http`, and the public DummyJSON Products API (`https://dummyjson.com`).

**Flutter Version:**
Flutter 3.47.6 • channel stable • https://github.com/flutter/flutter.git
Framework • revision 5fc346839b (9 weeks ago) • 2026-09-30 15:02:49 -0700
Engine • hash b8c8d3d8d5d0095127057f8a29ca8cc53da2167c (revision 692136cb65)
(2 months ago) • 2026-09-30 00:56:59.000Z
Tools • Dart 3.13.5 • DevTools 2.60.0

## Features

- **Clean Architecture (3-Layer):** Explicit separation into `domain` (entities, repository contracts, use cases), `data` (models, remote data sources, repository implementations), and `presentation` (providers, pages, widgets, validators, helpers).
- **State Management:** Global `ProductProvider` and scoped `ProductDetailProvider` using `provider`.
- **Networking:** Reusable `ApiService` built on `http` supporting JSON requests, timeouts, structured error mapping (`AppException`), and `multipart/form-data` uploads.
- **Product List & Discovery:**
  - Responsive 2-column editorial gallery grid (`1` column on narrow screens).
  - Pull-to-refresh (`RefreshIndicator`).
  - Infinite scroll pagination plus manual `Load more` and inline `Retry`.
  - Live search with 400ms debounce, race-condition sequence guard, result summary strip, and automatic keyboard dismissal.
- **CRUD & Form Validation:**
  - Create, Read, Update, and Delete products with local state sync.
  - Photo selection from gallery or camera using `image_picker` with Android runtime permission checks (`permission_handler`) and Settings fallback dialog.
  - Dynamic category selector and field/image validation (`ProductFormValidator`).
- **Detail Screen & Share:** Product overview, availability badge, sticky action bar (`Edit` / `Delete`), and native share via `share_plus` (text summary, product link, and local image attachment when available).
- **Skeleton Loaders & Responsive UI:** Warm Atelier Retail `skeletonizer` placeholders for initial load, search, pagination, and detail loading, plus responsive sizing via `flutter_screenutil` and centralized theme tokens (`lib/core/theme/`).

## Project Structure

```text
lib/
├── main.dart                         # Dependency injection & ScreenUtilInit root
├── app.dart                          # MaterialApp & SkeletonizerConfig shell
├── core/
│   ├── constants/                    # API base URL, endpoints, timeouts
│   ├── errors/                       # AppException hierarchy
│   ├── services/                     # ApiService (http) & AppPermissionService
│   ├── theme/                        # AppColor, AppDimen, AppFont, AppTheme
│   └── widgets/                      # Cached ProductImage widget
└── features/
    ├── splash/                       # Splash screen with catalog prefetch
    └── products/
        ├── domain/                   # Entities, repository contract, use cases
        ├── data/                     # JSON models, remote data source, repo impl
        └── presentation/             # Providers, pages, widgets, validators, helpers
```

## Getting Started

1. Install dependencies:
   ```bash
   flutter pub get
   ```
2. Run static analysis:
   ```bash
   flutter analyze
   ```
3. Run the application:
   ```bash
   flutter run
   ```
4. Build Android APK:
   ```bash
   flutter build apk --release
   ```

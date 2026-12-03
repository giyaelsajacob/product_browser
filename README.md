# Product Browser

A Flutter app for browsing products from the [DummyJSON Products API](https://dummyjson.com/docs/products) and viewing each product's details. Products you've already loaded stay available offline.

| Listing | Details | Gallery | Specifications |
| --- | --- | --- | --- |
| ![Product listing](screenshots/product_list.png) | ![Product details](screenshots/product_details.png) | ![Image gallery](screenshots/product_gallery.png) | ![Specifications](screenshots/product_specs.png) |

Dark theme (follows the system setting):

| Listing | Details |
| --- | --- |
| ![Product listing, dark](screenshots/product_list_dark.png) | ![Product details, dark](screenshots/product_details_dark.png) |

> The screenshots come from the web build in a phone-sized viewport (412×892). Android and iOS render the same widgets.

## Features

- **Product listing**: a responsive grid showing each product's image, title, price (with the original price struck through when discounted), category and star rating.
  - Infinite scroll (pages of 20, using `limit`/`skip`) and pull-to-refresh.
  - Separate **loading**, **empty** and **error** states. The error state has a **Retry** button. If loading the next page fails, the items already shown stay, and a "Try again" button appears under them.
- **Product details**: a swipeable image gallery with selectable thumbnails and a counter, plus the title, description, price, discount, rating with review count, brand, category, stock and availability, tags, and a specification table (SKU, weight, dimensions, minimum order, warranty, shipping, return policy, barcode). Customer reviews are listed at the bottom.
- **Smooth navigation**: a Hero animation carries the product image from the grid into the details gallery.
- **Offline support** (the optional enhancement):
  - Every product page fetched successfully is saved on the device.
  - With no connection, the app shows the saved products and an "You're offline" banner.
  - Product images are cached on disk, so images you've already seen also work offline.

## Requirements

- Flutter **3.41** or newer (stable channel), which includes Dart 3.11
- For Android: Android Studio or the Android SDK, plus an emulator or device
- For iOS: macOS with Xcode
- The app also runs on Chrome (`-d chrome`) and Windows (`-d windows`)

Check your setup with:

```bash
flutter doctor
```

## Setup and run

```bash
git clone <this-repo-url>
cd product_browser
flutter pub get
flutter run            # choose a device, or pass -d <device-id>
```

The app needs no API keys or secrets: DummyJSON is a public API.

### Release builds

```bash
flutter build apk --release      # Android
flutter build ios --release      # iOS (macOS only)
flutter build web --release      # Web
```

> **Windows note:** if a build fails with `IconTreeShakerException: Font subsetting failed`, the project is probably in a very long path. Move it to a shorter path, or add `--no-tree-shake-icons` to the build command.

## Running the tests

```bash
flutter test               # run every test
flutter test --coverage    # also write coverage/lcov.info
flutter analyze            # static analysis (lints)
```

The tests **never touch the network**:

- HTTP calls go through `package:http`'s `MockClient`.
- The cache uses `SharedPreferences.setMockInitialValues`.
- Widget tests use a fake repository and swap network images for a placeholder.

| Test file | Covers |
| --- | --- |
| `test/data/product_model_test.dart` | JSON parsing, missing or loosely typed fields, derived values (original price, gallery fallback), round-trip serialisation |
| `test/data/product_remote_data_source_test.dart` | Request URL and query, mapping of HTTP errors, timeouts and malformed bodies to typed exceptions |
| `test/data/offline_cache_test.dart` | Cache ordering and slicing, refresh invalidation, corrupt cache, and the repository's network-first behaviour with offline fallback |
| `test/features/product_list_controller_test.dart` | State transitions: loading/success/empty/error, retry, pagination, refresh failure, offline flag |
| `test/features/product_list_screen_test.dart` | Loading/empty/error UI, Retry, offline banner, infinite scroll, navigating to details and back |
| `test/features/product_detail_screen_test.dart` | Every detail field is rendered, gallery thumbnails and swiping, single-image products |

## Architecture

The code is layered, and dependencies only point inward: UI → state → repository → data sources.

```
lib/
├── main.dart                     # Builds the dependencies (http client, SharedPreferences) and runs the app
├── app.dart                      # Root widget: providers, theme, home screen
├── core/
│   ├── app_exception.dart        # Typed errors with user-facing messages
│   ├── app_theme.dart            # Material 3 light/dark theme and spacing scale
│   └── formatters.dart           # Price, percent, date and label formatting
├── data/
│   ├── models/                   # Product, Review, Dimensions, ProductMeta, ProductPage
│   ├── datasources/
│   │   ├── product_remote_data_source.dart   # HTTP calls to dummyjson.com, errors → AppException
│   │   └── product_local_data_source.dart    # Offline cache in SharedPreferences
│   └── repositories/
│       └── product_repository.dart           # Interface + network-first, cache-fallback implementation
├── features/products/
│   ├── state/product_list_controller.dart    # ChangeNotifier: status, pagination, refresh, offline flag
│   └── screens/                              # ProductListScreen, ProductDetailScreen (+ gallery)
└── shared/widgets/               # Reusable UI: ProductCard, PriceTag, DiscountBadge, RatingStars,
                                  # AppNetworkImage, SectionCard/InfoRow/InfoPill, Loading/Empty/Error views
```

**Key decisions**

- **State management: `provider` + `ChangeNotifier`.** One small controller owns the listing state. This keeps the app easy to follow and lets the controller be tested without widgets. The details screen needs no controller: it shows the product it is given.
- **Repository behind an interface.** The UI depends only on `ProductRepository`, so tests can supply a scripted `FakeProductRepository`.
- **Network first, then cache.** `CachedProductRepository`:
  - Always tries the API first, so data stays fresh.
  - Saves each page it gets back.
  - Falls back to the cached slice only on a network or server error.
  - Lets malformed-data errors through instead of hiding them behind stale data.
- **The cache mirrors pagination.** Products are stored as one ordered list. Saving the page at `skip = N` replaces everything from index N onward, so a pull-to-refresh can't leave stale pages behind.
- **No extra request for details.** DummyJSON's list response already contains every product field, so the details screen opens instantly and also works offline.
- **Images are injectable.** Every image goes through `AppNetworkImage`, which takes its builder from a provider. The app uses `cached_network_image` (disk cache), and tests use a placeholder.
- **Typed errors.** `NetworkException`, `ServerException` and `DataFormatException` each carry a user-facing message, so the UI never shows a raw exception.

## Dependencies

| Package | Purpose |
| --- | --- |
| `http` | REST calls (and `MockClient` in tests) |
| `provider` | Dependency injection and state notification |
| `shared_preferences` | Offline product cache |
| `cached_network_image` | Image disk cache for offline viewing |
| `flutter_lints` (dev) | Static analysis rules |

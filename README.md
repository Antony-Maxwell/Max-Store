# Product Explorer

A Flutter application that allows users to browse products, view detailed product information, and access previously loaded data when offline.

Built as part of the Flutter Developer Machine Test for **Abel Techsoft Pvt. Ltd.**

## Features

### Product Listing
- Fetches products from the DummyJSON Products API.
- Displays product image, title, price, category and rating.
- Responsive product grid layout.
- Loading shimmer effects.
- Error handling with retry functionality.
- Pull-to-refresh support.

### Product Details
- Displays detailed product information.
- Product image gallery.
- Product title, description, price and discount.
- Rating and stock availability.
- Brand, category and product ID.
- Smooth navigation between listing and details.

### Offline Support
- Uses Hive for local product data caching.
- Previously fetched product data is available when the API is unavailable.
- Uses Cached Network Image for local image caching.
- Previously downloaded images can be displayed offline.

## Screenshots

Add your screenshots to the `screenshots/` directory.

| Product Listing | Product Details |
|---|---|
| ![Product Listing](screenshots/product_listing.png) | ![Product Details](screenshots/product_details.png) |

## Tech Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform UI development |
| Dart | Programming language |
| BLoC | State management |
| Dio | REST API communication |
| GoRouter | Application navigation |
| Hive CE | Local data caching |
| Cached Network Image | Image caching |
| GetIt | Dependency injection |
| Equatable | Value equality |
| Shimmer | Loading placeholders |

### Development and Testing
- `flutter_test`
- `bloc_test`
- `mocktail`
- `flutter_lints`

## API

Product data is fetched from the DummyJSON API.

**Base URL:** `https://dummyjson.com`

| Endpoint | Description |
|---|---|
| `GET /products` | Fetch product list |
| `GET /products/{id}` | Fetch individual product details |

No API key or authentication is required.

## Architecture

The application follows a **Feature-First Clean Architecture** approach, with BLoC used for presentation-layer state management.

```text
lib/
├── core/
│   ├── constants/
│   ├── di/
│   ├── error/
│   ├── network/
│   └── router/
│
├── features/
│   └── products/
│       ├── data/
│       │   ├── datasources/
│       │   ├── models/
│       │   └── repositories/
│       │
│       ├── domain/
│       │   ├── entities/
│       │   ├── repositories/
│       │   └── usecases/
│       │
│       └── presentation/
│           ├── bloc/
│           ├── pages/
│           └── widgets/
│
└── main.dart

test/
├── features/
│   └── products/
│       ├── data/
│       └── presentation/
└── widget_test.dart
```

### Architecture Layers

**Presentation Layer**
- Contains product listing and details screens.
- Uses BLoC to manage application states.
- Handles user interactions and UI updates.

**Domain Layer**
- Contains product entities.
- Defines repository contracts.
- Contains use cases for fetching products and product details.

**Data Layer**
- Handles API communication through Dio.
- Converts API responses into product models.
- Implements local caching through Hive.
- Implements the product repository.

**Core Layer**
- Contains shared networking configuration, dependency injection, routing, constants and exceptions.

## Data and Offline Caching Flow

The application follows a network-first approach.

1. The repository attempts to fetch product data from the API.
2. When the request succeeds, the returned data is saved in Hive.
3. The application displays the latest API response.
4. When the API request fails, the repository attempts to retrieve previously cached data from Hive.
5. If cached data is unavailable, an error state is displayed with a retry option.

Product images are cached separately using Cached Network Image.

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- Android emulator, iOS simulator or physical device

### Installation

Clone the repository:

```bash
git clone https://github.com/Antony-Maxwell/Max-Store.git
```

Navigate to the project directory:

```bash
cd Max-Store
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

## Running Tests

Run all automated tests:

```bash
flutter test
```

Run static analysis:

```bash
flutter analyze
```

The automated tests are designed to run without depending on the live DummyJSON API. External dependencies are mocked where appropriate.

## Building the Application

To generate a release APK:

```bash
flutter build apk --release
```

The generated APK will be available at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Error Handling

The application handles common scenarios, including:

- API request failures.
- Empty product responses.
- Missing cached data.
- Local cache read and write failures.
- Image loading failures.

Cache write failures do not prevent successfully fetched API data from being displayed.

## Future Improvements

- Category-based browsing.
- Pagination or infinite scrolling.
- Improved offline cache management.
- Product favourites.

## Author

**Maxwell V J**

Flutter Developer

- Portfolio: https://antony-maxwell.github.io/maxwell-portfolio/
- GitHub: https://github.com/Antony-Maxwell

---

**Note:** This project was developed as a Flutter Developer Machine Test for Abel Techsoft Pvt. Ltd.
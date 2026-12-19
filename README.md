# ShopHub

**ShopHub** is a Flutter-based shopping application developed as a final project for the Mobile Development course at Narxoz University. The app demonstrates REST API integration, Provider-based state management, local persistence, product browsing, and a demo checkout flow.

> **Note:** ShopHub is an educational demo. Checkout does not process real payments, submit orders to a production backend, or arrange delivery.

## Features

### Product catalog
- Fetches products from the [Fake Store API](https://fakestoreapi.com/).
- Displays loading, success, and error states.
- Supports retry and pull-to-refresh.
- Filters products by category.
- Includes debounced product search (400 ms).
- Uses cached products when the network is unavailable.

### Product details
- Displays product image, title, category, rating, description, and price.
- Uses a Hero transition from the catalog.
- Allows products to be added to the shared cart.
- Provides a share action with a product deep link.

The Fake Store API supplies one image URL per product. ShopHub displays that image rather than repeating it to imitate a multi-image gallery.

### Cart and checkout
- Uses `CartProvider` to keep cart data synchronized across screens.
- Supports increasing/decreasing quantities, removing items, and clearing the cart.
- Recalculates item totals and the cart total when quantities change.
- Saves the cart locally using `SharedPreferences`.
- Validates the checkout form: name, email, city, address, and terms acceptance.
- Shows an order summary and a confirmation screen after demo checkout.
- Can optionally remember checkout details using `flutter_secure_storage`.

### Settings and persistence
- Material 3 light and dark themes.
- Restores the saved theme preference when the app starts.
- Stores the display name and optional checkout email in secure platform storage.
- Allows the product cache to be cleared for testing offline and error states.

## Tech stack

| Technology | Purpose |
|---|---|
| Flutter / Dart | Cross-platform application |
| Provider | Application state management |
| `http` | REST API requests |
| Fake Store API | Product data |
| `shared_preferences` | Cart, theme, and product-cache persistence |
| `flutter_secure_storage` | Secure storage for selected user details |
| `flutter_test` | Unit and widget tests |

## Project structure


```text
lib/
├── main.dart
├── models/
│   ├── cart_item.dart
│   └── product.dart
├── providers/
│   ├── cart_provider.dart
│   ├── product_provider.dart
│   └── theme_provider.dart
├── screens/
│   ├── cart_screen.dart
│   ├── catalog_screen.dart
│   ├── checkout_screen.dart
│   ├── order_success_screen.dart
│   ├── product_by_id_screen.dart
│   ├── product_detail_screen.dart
│   └── settings_screen.dart
├── services/
│   ├── api_service.dart
│   └── storage_service.dart
├── utils/
│   ├── app_theme.dart
│   └── deep_link.dart
└── widgets/
    ├── cart_badge_button.dart
    ├── error_view.dart
    └── product_card.dart

assets/
└── branding/
    ├── app_icon.png
    └── splash_logo.png

test/
screenshots/

```

## Getting started

### Requirements
- Flutter SDK (stable; Flutter 3.33 or newer recommended).
- Dart SDK compatible with the version constraint in `pubspec.yaml`.
- Android Studio with the Android SDK for Android builds, or Xcode for iOS builds.
- Internet connection to load products from the API.

Check your Flutter installation:

```bash
flutter doctor
```

### Install and run

Clone the repository:

```bash
git clone https://github.com/Zhibekaaaaass/ShopHub-Flutter.git
cd ShopHub-Flutter
```

Install dependencies:

```bash
flutter pub get
```

Run on a connected device or emulator:

```bash
flutter run
```

To run in Chrome:

```bash
flutter config --enable-web
flutter run -d chrome
```

## Build an Android APK

Create a release APK:

```bash
flutter build apk --release
```

The generated file is located at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Install it on a connected Android device with:

```bash
flutter install
```

Or transfer the APK to an Android phone and open it to install. Android may ask you to allow installation from that source.

## Tests and code analysis

ShopHub uses Flutter's testing tools to check application behavior.

Run static analysis:

```bash
flutter analyze
```

Run automated tests:

```bash
flutter test
```

The test suite covers:
- Product model parsing.
- API service behavior.
- Provider state management.
- Cart calculations and persistence.
- Checkout interface.
- Deep-link parsing.

The latest verified project checks completed successfully:
- `flutter analyze` — no issues found.
- `flutter test` — all 18 tests passed.

## Architecture

ShopHub separates UI, application state, data models, and services:

```text
User Interface
      |
      v
   Providers
   /      \
  v        v
ApiService  StorageService
  |          |
  v          +--> SharedPreferences
Fake Store   +--> Secure Storage
API
```

- **Screens and widgets** render the interface and handle user interaction.
- **Providers** hold shared application state and notify the UI when it changes.
- **ApiService** handles product API requests and JSON parsing.
- **StorageService** manages local persistence and the product cache.
- **SecureStorageService** stores selected personal details using the platform's secure storage.

## Deep links

The Dart route parser supports product paths such as:

```text
/product/5
narxox://store/product/5
```

For an external `narxox://` link to open the installed app, the corresponding URL scheme must also be registered in the native Android or iOS project. The route parser by itself does not register the scheme with the operating system.

Example Android intent filter (inside the main activity in `android/app/src/main/AndroidManifest.xml`):

```xml
<intent-filter>
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data android:scheme="narxox" android:host="store" />
</intent-filter>
```

## Screenshots

The following screenshots demonstrate the main application interface.

| Screenshot | Description |
|---|---|
| ![Screenshot 1](screenshots/photo_5273888135328771096_w.jpg) | Application screen |
| ![Screenshot 2](screenshots/photo_5273888135328771097_w.jpg) | Application screen |
| ![Screenshot 3](screenshots/photo_5273888135328771098_w.jpg) | Application screen |
| ![Screenshot 4](screenshots/photo_5273888135328771099_w.jpg) | Application screen |
| ![Screenshot 5](screenshots/photo_5273888135328771100_w.jpg) | Application screen |
```

## Demo flow

1. Open the catalog and wait for products to load.
2. Search for a product and filter by category.
3. Open a product and add it to the cart.
4. Open the cart, change quantities, and verify that totals update.
5. Continue to checkout and demonstrate form validation.
6. Complete the demo checkout and show the order confirmation.
7. Return to the catalog and verify that the cart has been cleared.
8. Change the theme in Settings, restart the app, and verify that the preference is saved.
9. Load the catalog while online, turn off the network, and demonstrate the cached product data.
10. Demonstrate the product share link. Test external deep-link launching only on a build where the native URL scheme is registered.

## Project status

- Flutter application implemented with Provider state management.
- REST API integration with Fake Store API.
- Local cart and theme persistence.
- Product caching for offline access.
- Demo checkout with form validation.
- Android release APK successfully built and tested.
- Static analysis completed without issues.
- Automated test suite: 18 tests passed.

This project is intended for educational purposes. It does not include real payment processing or production order management.

## Repository

GitHub: [https://github.com/Zhibekaaaaass/ShopHub-Flutter](https://github.com/Zhibekaaaaass/ShopHub-Flutter)

---

Developed as an educational final project at **Narxoz University**.

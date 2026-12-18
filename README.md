# ShopHub

ShopHub is a Flutter shopping-app demo prepared for the Narxoz Mobile Development final project. It demonstrates a product catalog, REST API integration, Provider state management, persistent cart and theme settings, search/filtering, secure local storage, and a demo checkout flow.

> **Important:** Checkout is a local demonstration only. It does not charge a card, contact a payment provider, create a server-side order, or arrange delivery.

## Implemented features

### Product catalog
- Loads products from `https://fakestoreapi.com/products`.
- Shows loading, success, and error states.
- Provides retry and pull-to-refresh.
- Supports category filtering.
- Search uses a 400 ms debounce.
- Uses cached products when the network is unavailable.

### Product details
- Shows the product image, title, category, rating, description, and price.
- Uses a Hero transition from the catalog.
- Allows the user to add the product to the shared cart.
- Provides a share sheet with a copyable deep link.

The Fake Store API provides one image URL per product. The app intentionally displays that real image rather than repeating it and presenting duplicates as a multi-photo gallery.

### Cart and checkout
- Cart is shared through `CartProvider`.
- Users can increment, decrement, remove, or clear items.
- Quantity and totals update immediately.
- Cart state is persisted with `SharedPreferences`.
- Checkout validates name, email, city, address, and terms acceptance.
- Order Summary is calculated from the current cart.
- Optional email remembering uses `flutter_secure_storage`.
- A successful demo submission opens an Order Confirmation screen and clears the cart after the local write completes.

### Settings and persistence
- Material 3 light and dark themes.
- Theme preference restored before the first frame.
- Securely stored display name and optional checkout email.
- Product cache can be cleared from Settings for an offline/error-state demonstration.

## Architecture

```text
lib/
  main.dart
  models/
    product.dart
    cart_item.dart
  providers/
    cart_provider.dart
    product_provider.dart
    theme_provider.dart
  services/
    api_service.dart
    storage_service.dart
  screens/
    catalog_screen.dart
    product_detail_screen.dart
    product_by_id_screen.dart
    cart_screen.dart
    checkout_screen.dart
    order_success_screen.dart
    settings_screen.dart
  widgets/
    product_card.dart
    cart_badge_button.dart
    error_view.dart
  utils/
    app_theme.dart
    deep_link.dart
assets/
  branding/
test/
```

Data flow:

```text
Screen / Widget
      |
      v
Provider (application state)
      |
      +------> ApiService ------> Fake Store REST API
      |
      +------> StorageService --> SharedPreferences
      |
      +------> SecureStorageService --> platform secure storage
```

Widgets do not make product HTTP requests directly. Providers own application state and notify listening widgets after changes.

## Requirements

- Flutter SDK (stable channel; Flutter 3.33 or newer recommended).
- Dart SDK compatible with the `environment` constraint in `pubspec.yaml`.
- Chrome for web development, or Android Studio / Xcode for native builds.

## Run in Chrome on Windows

Open PowerShell in the folder containing `pubspec.yaml` and run:

```powershell
flutter doctor
flutter config --enable-web
flutter create --platforms=web .
flutter pub get
flutter run -d chrome
```

The archive includes a web host folder. If Flutter reports that the web platform is not enabled, run `flutter config --enable-web` and then `flutter create --platforms=web .`.

## Run tests and static analysis

```powershell
flutter analyze
flutter test
```

The tests cover product JSON parsing, API success/error responses, Provider loading and offline-cache behavior, cart calculations and persistence, checkout rendering, and deep-link parsing.

## Generate native branding

Generate the native platform folders when you need an Android or iOS build:

```powershell
flutter create --platforms=android,ios .
```

After generating the Android/iOS platform folders:

```powershell
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

The source artwork is in `assets/branding/`. Generated native resources must be included in the final submission if the rubric requires the generated app icon and splash screen.

## Deep links

The app route parser understands:

```text
narxoz://store/product/5
/product/5
```

For Android, generate the platform folder first, then add the following intent filter inside the main activity in `android/app/src/main/AndroidManifest.xml`:

```xml
<intent-filter>
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data android:scheme="narxoz" android:host="store" />
</intent-filter>
```

For iOS, register the `narxoz` URL scheme in `ios/Runner/Info.plist` under `CFBundleURLTypes`.

Android test command:

```powershell
adb shell am start -a android.intent.action.VIEW -d "narxoz://store/product/5"
```

A custom scheme must be registered in the native platform project before the operating system can launch the app from an external link. The Dart route parser alone does not register the scheme.

## Screenshots for submission

Save real screenshots from the running app into `screenshots/` using these names:

- `catalog.png`
- `product-detail.png`
- `cart.png`
- `checkout.png`
- `order-success.png`
- `settings-dark.png`

Do not use mockups in place of screenshots from the running application.

## Git history

Commit work as it is developed. Do not manufacture a commit history by splitting the finished project into artificial commits. A reviewer should be able to see meaningful changes over time.

## Demo flow for the examiner

1. Open the catalog while online and show the product list.
2. Search for a product and select a category.
3. Open a product detail page and add the product to the cart.
4. Return to the catalog and show the live cart badge.
5. Open the cart, change quantity, remove an item, and show the recalculated total.
6. Open Checkout, demonstrate validation, complete the demo form, and show Order Confirmation.
7. Return to the catalog and confirm the cart is empty.
8. Change the theme in Settings and restart the app to demonstrate persistence.
9. Load the catalog online once, disable the network, and demonstrate the cached offline state.
10. Demonstrate the shareable product link and the registered native deep link on a configured Android/iOS build.

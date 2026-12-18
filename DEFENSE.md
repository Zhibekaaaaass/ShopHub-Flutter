# ShopHub — defense notes

## Important accuracy note

This project uses Fake Store API for product data. The checkout is a **local demo flow**: it validates the form, creates a local confirmation object, clears the locally persisted cart, and displays an order confirmation screen. It does not process payments or send orders to a backend.

The Fake Store API returns one image URL per product. The detail screen displays that image and does not claim to provide multiple real product photos.

## 5–7 minute demonstration

1. **Catalog:** show products loaded from `https://fakestoreapi.com/products`.
2. **Search and filters:** type a query; filtering is applied after 400 ms. Select a category.
3. **Product details:** open a product, point out title, price, rating, category, description, and Hero transition.
4. **Provider:** add the product and show the cart badge update. Add another product.
5. **Cart:** increment/decrement quantity, remove an item with swipe, and show the total update.
6. **Checkout:** show required-field validation, email validation, city/address fields, terms checkbox, and calculated Order Summary.
7. **Confirmation:** place the demo order and show order number, delivery details, items, and total. Explain that this is not a real payment.
8. **Persistence:** change the theme, restart, and show the selected theme. Add products, restart, and show the restored cart.
9. **Offline mode:** load catalog once online, clear cache from Settings, disable network and demonstrate the error/retry state; separately demonstrate cached mode after the cache has been populated.
10. **Bonus:** show secure email remembering, debounced search, and a native deep link on a platform where the `narxoz` scheme has been registered.

## Five likely oral questions

### 1. What is Provider and why is it used?

`Provider` exposes shared application state to widgets. `ChangeNotifier` notifies listening widgets when state changes. The cart is shared between the catalog, product details, cart, and cart badge, so a single `CartProvider` keeps them synchronized.

### 2. What is the difference between `context.watch` and `context.read`?

`context.watch<T>()` subscribes the widget to changes and rebuilds it when the provider notifies listeners. It is used while building UI. `context.read<T>()` gets the provider without subscribing; it is suitable inside button callbacks when the callback only needs to call a method.

### 3. Why parse a JSON price using `num`?

JSON can decode a whole-number price as `int` and a fractional price as `double`. Both are subclasses of `num`. `(json['price'] as num).toDouble()` accepts either representation and normalizes the model field to `double`.

### 4. What happens if the API request fails?

`ApiService` applies a timeout and converts HTTP, timeout, malformed-response, and connection failures into `ApiException`. `ProductProvider` then tries the saved product cache. If cached products exist, it displays them in offline mode. If not, it exposes the error state and the UI offers Retry.

### 5. How is the cart saved?

`CartProvider` owns cart mutations. After each mutation it notifies listeners and queues a `SharedPreferences` write. Writes are serialized so rapid quantity changes do not complete out of order. On startup, `StorageService` decodes the saved JSON into `CartItem` objects before the first screen is shown.

## Code locations to open during defense

| Topic | File |
|---|---|
| App initialization and routes | `lib/main.dart` |
| Product model and JSON parsing | `lib/models/product.dart` |
| API requests and error mapping | `lib/services/api_service.dart` |
| Loading/offline state | `lib/providers/product_provider.dart` |
| Shared cart state and persistence | `lib/providers/cart_provider.dart` |
| Theme state | `lib/providers/theme_provider.dart` |
| Local and secure storage | `lib/services/storage_service.dart` |
| Checkout validation and summary | `lib/screens/checkout_screen.dart` |
| Order confirmation | `lib/screens/order_success_screen.dart` |

## Final checklist before submission

- [ ] Run `flutter pub get`.
- [ ] Run `flutter analyze` and resolve all errors and project warnings.
- [ ] Run `flutter test`; all tests must pass.
- [ ] Run the app in Chrome and on the required native target.
- [ ] Verify Checkout from a non-empty cart.
- [ ] Verify invalid email, missing fields, and unchecked terms are rejected.
- [ ] Verify successful demo order clears the cart and shows confirmation.
- [ ] Verify cart and theme survive a full restart.
- [ ] Verify offline cache and no-cache error/retry scenarios.
- [ ] Generate app icons and native splash after platform folders exist.
- [ ] Register and test the native deep link.
- [ ] Add actual screenshots from the running app.
- [ ] Push the final code and meaningful commit history to the required repository.

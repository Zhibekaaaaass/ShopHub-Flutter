/// Extracts a product id from routes such as:
///   narxoz://store/product/5   |   /store/product/5   |   /product/5
int? productIdFromRoute(String route) {
  final segments = Uri.tryParse(route)?.pathSegments ?? const <String>[];
  final index = segments.indexOf('product');
  if (index != -1 && index + 1 < segments.length) {
    return int.tryParse(segments[index + 1]);
  }
  return null;
}

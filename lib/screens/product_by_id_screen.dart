import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/product_provider.dart';
import '../widgets/error_view.dart';
import 'product_detail_screen.dart';

/// Target of the deep link narxoz://store/product/<id>.
/// Waits for the catalog to be loaded, then shows the product.
class ProductByIdScreen extends StatelessWidget {
  const ProductByIdScreen({super.key, required this.productId});

  final int productId;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProductProvider>();

    if (vm.status == LoadStatus.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (vm.status == LoadStatus.error) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          message: vm.error,
          onRetry: () => context.read<ProductProvider>().loadProducts(),
        ),
      );
    }

    final product = vm.findById(productId);
    if (product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Product not found')),
      );
    }
    return ProductDetailScreen(product: product);
  }
}

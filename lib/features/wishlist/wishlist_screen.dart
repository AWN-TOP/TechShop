import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/product_row_card.dart';
import '../cart/cart_provider.dart';
import '../catalog/catalog_service.dart';
import '../catalog/models/category.dart';
import '../catalog/models/product.dart';
import 'wishlist_provider.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final wishlist = context.watch<WishlistProvider>();
    final service = CatalogService();

    return StreamBuilder<List<Product>>(
      stream: service.productsStream(),
      builder: (context, productSnap) {
        final products = (productSnap.data ?? [])
            .where((p) => wishlist.contains(p.id))
            .toList();
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: palette.text),
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/catalog');
                }
              },
            ),
            title: Text('${tr(context, 'favorites')} (${products.length})'),
          ),
          body: StreamBuilder<List<ProductCategory>>(
            stream: service.categoriesStream(),
            builder: (context, categorySnap) {
              if (productSnap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final categories = categorySnap.data ?? [];
              final categoryNames = {for (final c in categories) c.id: c.name};
              if (products.isEmpty) {
                return EmptyState(
                  icon: Icons.favorite_border_rounded,
                  title: tr(context, 'wishlist_empty'),
                  subtitle: tr(context, 'wishlist_empty_sub'),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(defaultPadding),
                itemCount: products.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: defaultPadding),
                itemBuilder: (context, i) {
                  final product = products[i];
                  return ProductRowCard(
                    image: product.imageUrl,
                    heroTag: 'product-${product.id}',
                    categoryName:
                        categoryNames[product.categoryId] ??
                        tr(context, 'nav_shop'),
                    title: product.name,
                    price: product.price,
                    stock: product.stock,
                    oldPrice: product.oldPrice,
                    badge: product.badge,
                    isFavorite: true,
                    onToggleFavorite: () =>
                        context.read<WishlistProvider>().toggle(product.id),
                    onAddToCart: product.stock <= 0
                        ? null
                        : () {
                            context.read<CartProvider>().addProduct(product);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  tr(
                                    context,
                                    'added_to_cart',
                                  ).replaceAll('{name}', product.name),
                                ),
                                duration: const Duration(milliseconds: 1200),
                              ),
                            );
                          },
                    press: () =>
                        context.push('/product/${product.id}', extra: product),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/product_card.dart';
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

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: palette.text),
          onPressed: () => context.go('/catalog'),
        ),
        title: Text('${tr(context, 'favorites')} (${wishlist.count})'),
      ),
      body: StreamBuilder<List<Product>>(
        stream: service.productsStream(),
        builder: (context, productSnap) {
          return StreamBuilder<List<ProductCategory>>(
            stream: service.categoriesStream(),
            builder: (context, categorySnap) {
              if (productSnap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final categories = categorySnap.data ?? [];
              final categoryNames = {
                for (final c in categories) c.id: c.name,
              };
              final products = (productSnap.data ?? [])
                  .where((p) => wishlist.contains(p.id))
                  .toList();
              if (products.isEmpty) {
                return EmptyState(
                  icon: Icons.favorite_border_rounded,
                  title: tr(context, 'wishlist_empty'),
                  subtitle: tr(context, 'wishlist_empty_sub'),
                );
              }
              return GridView.builder(
                padding: const EdgeInsets.all(defaultPadding),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: defaultPadding,
                  crossAxisSpacing: defaultPadding,
                  childAspectRatio: 0.66,
                ),
                itemCount: products.length,
                itemBuilder: (context, i) {
                  final product = products[i];
                  return ProductCard(
                    image: product.imageUrl,
                    heroTag: 'product-${product.id}',
                    categoryName: categoryNames[product.categoryId] ??
                        tr(context, 'nav_shop'),
                    title: product.name,
                    price: product.price,
                    oldPrice: product.oldPrice,
                    badge: product.badge,
                    isFavorite: true,
                    onToggleFavorite: () =>
                        context.read<WishlistProvider>().toggle(product.id),
                    onAddToCart: product.stock <= 0
                        ? null
                        : () {
                            context
                                .read<CartProvider>()
                                .addProduct(product);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(tr(context, 'added_to_cart')
                                    .replaceAll('{name}', product.name)),
                                duration: const Duration(milliseconds: 1200),
                              ),
                            );
                          },
                    press: () => context.push(
                      '/product/${product.id}',
                      extra: product,
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

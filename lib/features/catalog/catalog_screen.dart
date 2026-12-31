import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../cart/cart_provider.dart';
import 'catalog_service.dart';
import 'models/category.dart';
import 'models/product.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final CatalogService _service = CatalogService();
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  String? _categoryId;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Catalogue',
          style: TextStyle(fontWeight: FontWeight.bold, color: scheme.onSurface),
        ),
      ),
      body: StreamBuilder<List<Product>>(
        stream: _service.productsStream(),
        builder: (context, productSnap) {
          if (productSnap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (productSnap.hasError) {
            return const _EmptyState(
              icon: Icons.cloud_off_outlined,
              title: 'Impossible de charger les produits',
              subtitle: 'Vérifiez la configuration Firebase et votre connexion.',
            );
          }
          return StreamBuilder<List<ProductCategory>>(
            stream: _service.categoriesStream(),
            builder: (context, categorySnap) {
              final categories = categorySnap.data ?? [];
              final products = productSnap.data ?? [];
              final filtered = products.where((p) {
                final matchesQuery = _query.isEmpty ||
                    p.name.toLowerCase().contains(_query.toLowerCase());
                final matchesCategory =
                    _categoryId == null || p.categoryId == _categoryId;
                return matchesQuery && matchesCategory;
              }).toList();

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _query = v),
                      decoration: const InputDecoration(
                        hintText: 'Rechercher un produit...',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                  ),
                  if (categories.isNotEmpty)
                    SizedBox(
                      height: 44,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: const Text('Tous'),
                              selected: _categoryId == null,
                              onSelected: (_) =>
                                  setState(() => _categoryId = null),
                            ),
                          ),
                          for (final c in categories)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(c.name),
                                selected: _categoryId == c.id,
                                onSelected: (_) =>
                                    setState(() => _categoryId = c.id),
                              ),
                            ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: filtered.isEmpty
                        ? _EmptyState(
                            icon: Icons.inventory_2_outlined,
                            title: products.isEmpty
                                ? 'Aucun produit disponible'
                                : 'Aucun résultat',
                            subtitle: products.isEmpty
                                ? 'L\'administrateur n\'a pas encore ajouté de produits.'
                                : 'Essayez une autre recherche ou catégorie.',
                          )
                        : GridView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              childAspectRatio: 0.72,
                            ),
                            itemCount: filtered.length,
                            itemBuilder: (context, i) =>
                                _ProductCard(product: filtered[i]),
                          ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/product/${product.id}', extra: product),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: scheme.surfaceContainerHighest,
                child: _ProductImage(url: product.imageUrl),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${product.price.toStringAsFixed(2)} MAD',
                          style: TextStyle(
                            color: scheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: Icon(Icons.add_shopping_cart, color: scheme.primary),
                        tooltip: 'Ajouter au panier',
                        onPressed: product.stock <= 0
                            ? null
                            : () {
                                context
                                    .read<CartProvider>()
                                    .addProduct(product);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${product.name} ajouté au panier',
                                    ),
                                    duration:
                                        const Duration(milliseconds: 1200),
                                  ),
                                );
                              },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  final String url;
  const _ProductImage({required this.url});

  @override
  Widget build(BuildContext context) {
    if (url.trim().isEmpty) {
      return const Center(
        child: Icon(Icons.image_outlined, size: 42, color: Colors.black26),
      );
    }
    return Image.network(
      url,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, _, _) => const Center(
        child: Icon(Icons.broken_image_outlined, size: 42, color: Colors.black26),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: scheme.outline),
            const SizedBox(height: 12),
            Text(title,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../shared/widgets/category_btn.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/product_card.dart';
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

  void _addToCart(Product product) {
    context.read<CartProvider>().addProduct(product);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} ajouté au panier'),
        duration: const Duration(milliseconds: 1200),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: StreamBuilder<List<Product>>(
        stream: _service.productsStream(),
        builder: (context, productSnap) {
          if (productSnap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (productSnap.hasError) {
            return const EmptyState(
              icon: Icons.cloud_off_outlined,
              title: 'Impossible de charger les produits',
              subtitle:
                  'Vérifiez la configuration Firebase et votre connexion.',
            );
          }
          return StreamBuilder<List<ProductCategory>>(
            stream: _service.categoriesStream(),
            builder: (context, categorySnap) {
              final categories = categorySnap.data ?? [];
              final products = productSnap.data ?? [];
              final categoryNames = <String, String>{
                for (final c in categories) c.id: c.name,
              };
              final filtered = products.where((p) {
                final matchesQuery = _query.isEmpty ||
                    p.name.toLowerCase().contains(_query.toLowerCase());
                final matchesCategory =
                    _categoryId == null || p.categoryId == _categoryId;
                return matchesQuery && matchesCategory;
              }).toList();

              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                          defaultPadding, defaultPadding, defaultPadding, 0),
                      child: Text(
                        'TechShop',
                        style: TextStyle(
                          fontFamily: grandisExtendedFont,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: blackColor,
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(defaultPadding),
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: (v) => setState(() => _query = v),
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Rechercher un produit...',
                          prefixIcon: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: defaultPadding),
                            child: SvgPicture.asset(
                              'assets/icons/Search.svg',
                              height: 22,
                              colorFilter: const ColorFilter.mode(
                                  blackColor40, BlendMode.srcIn),
                            ),
                          ),
                          prefixIconConstraints:
                              const BoxConstraints(minWidth: 48),
                        ),
                      ),
                    ),
                  ),
                  if (categories.isNotEmpty)
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 40,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                              horizontal: defaultPadding),
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: CategoryBtn(
                                category: 'Tous',
                                isActive: _categoryId == null,
                                press: () =>
                                    setState(() => _categoryId = null),
                              ),
                            ),
                            for (final c in categories)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: CategoryBtn(
                                  category: c.name,
                                  isActive: _categoryId == c.id,
                                  press: () =>
                                      setState(() => _categoryId = c.id),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(defaultPadding,
                          defaultPadding, defaultPadding, defaultPadding / 2),
                      child: Text(
                        _query.isNotEmpty
                            ? 'Résultats de recherche'
                            : 'Produits populaires',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                  ),
                  if (filtered.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyState(
                        icon: Icons.inventory_2_outlined,
                        title: products.isEmpty
                            ? 'Aucun produit disponible'
                            : 'Aucun résultat',
                        subtitle: products.isEmpty
                            ? 'L\'administrateur n\'a pas encore ajouté de produits.'
                            : 'Essayez une autre recherche ou catégorie.',
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(defaultPadding, 0,
                          defaultPadding, defaultPadding * 1.5),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: defaultPadding,
                          crossAxisSpacing: defaultPadding,
                          childAspectRatio: 0.66,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, i) {
                            final product = filtered[i];
                            return ProductCard(
                              image: product.imageUrl,
                              categoryName:
                                  categoryNames[product.categoryId] ??
                                      'Produit',
                              title: product.name,
                              price: product.price,
                              onAddToCart: product.stock <= 0
                                  ? null
                                  : () => _addToCart(product),
                              press: () => _openDetails(product),
                            );
                          },
                          childCount: filtered.length,
                        ),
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

  void _openDetails(Product product) {
    context.push('/product/${product.id}', extra: product);
  }
}

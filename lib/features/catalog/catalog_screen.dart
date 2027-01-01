import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../../shared/widgets/app_menu_sheet.dart';
import '../../shared/widgets/awn_logo.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/product_row_card.dart';
import '../../shared/widgets/top_controls.dart';
import '../../shared/widgets/press_scale.dart';
import '../../shared/widgets/hero_carousel.dart';
import '../../shared/widgets/store_footer.dart';
import '../cart/cart_provider.dart';
import '../wishlist/wishlist_provider.dart';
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
  Timer? _searchDebounce;
  late final Stream<List<Product>> _productsStream;
  late final Stream<List<ProductCategory>> _categoriesStream;
  String _query = '';
  String _searchText = '';
  final Set<String> _categoryNames = {};
  final Set<String> _promoFilters = {};

  @override
  void initState() {
    super.initState();
    _productsStream = _service.productsStream();
    _categoriesStream = _service.categoriesStream();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    setState(() => _searchText = value);
    _searchDebounce = Timer(mediumDuration, () {
      if (!mounted) return;
      final q = value.trim();
      if (q != _query) setState(() => _query = q);
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchCtrl.clear();
    setState(() {
      _searchText = '';
      _query = '';
    });
  }

  void _addToCart(Product product) {
    context.read<CartProvider>().addProduct(product);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            tr(context, 'added_to_cart').replaceAll('{name}', product.name)),
        duration: const Duration(milliseconds: 1200),
      ),
    );
  }

  void _toggleCategory(String name, List<ProductCategory> categories) {
    setState(() {
      if (!_categoryNames.add(name)) _categoryNames.remove(name);
    });
  }

  void _setCategories(Set<String> names) {
    setState(() {
      _categoryNames
        ..clear()
        ..addAll(names);
    });
  }

  void _togglePromo(String filter) {
    setState(() {
      if (!_promoFilters.add(filter)) _promoFilters.remove(filter);
    });
  }

  String get _filterKey =>
      '$_query|${(_categoryNames.toList()..sort()).join(',')}|${(_promoFilters.toList()..sort()).join(',')}';

  bool _matchesCategory(Product p,
      List<ProductCategory> categories, Map<String, String> categoryNames) {
    if (_categoryNames.isEmpty) return true;
    final name = categoryNames[p.categoryId] ?? '';
    return _categoryNames.any((selected) {
      final id = _categoryIdForName(selected, categories);
      return id != null
          ? p.categoryId == id
          : name.toLowerCase() == selected.toLowerCase();
    });
  }

  bool _matchesPromo(Product p) {
    if (_promoFilters.isEmpty) return true;
    final badge = _effectiveBadge(p);
    if (_promoFilters.contains('flash') && badge == 'flash') return true;
    if (_promoFilters.contains('promo') && badge != null) return true;
    return false;
  }

  void _openMenu(List<ProductCategory> categories) {
    showAppMenuSheet(
      context,
      categories: categories,
      selectedNames: _categoryNames,
      onSelectionChanged: _setCategories,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final wishlist = context.watch<WishlistProvider>();
    return SafeArea(
      child: StreamBuilder<List<Product>>(
        stream: _productsStream,
        builder: (context, productSnap) {
          if (productSnap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (productSnap.hasError) {
            return EmptyState(
              icon: Icons.cloud_off_outlined,
              title: tr(context, 'load_products_error'),
              subtitle: tr(context, 'load_products_error_sub'),
            );
          }
          return StreamBuilder<List<ProductCategory>>(
            stream: _categoriesStream,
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
                    _matchesCategory(p, categories, categoryNames);
                final matchesPromo = _matchesPromo(p);
                return matchesQuery && matchesCategory && matchesPromo;
              }).toList();

              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                          defaultPadding, defaultPadding / 2, defaultPadding, 0),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const AwnLogo(size: 30),
                              const Spacer(),
                              const TopControls(),
                              IconButton(
                                tooltip: tr(context, 'favorites'),
                                onPressed: () => context.push('/wishlist'),
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                    minWidth: 34, minHeight: 34),
                                icon: Icon(Icons.favorite_border_rounded,
                                    size: 22, color: palette.text),
                              ),
                              IconButton(
                                tooltip: tr(context, 'nav_orders'),
                                onPressed: () => context.go('/orders'),
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                    minWidth: 34, minHeight: 34),
                                icon: Icon(Icons.notifications_none_rounded,
                                    size: 22, color: palette.text),
                              ),
                            ],
                          ),
                          const SizedBox(height: defaultPadding / 2),
                          TextField(
                            controller: _searchCtrl,
                            onChanged: _onSearchChanged,
                            textInputAction: TextInputAction.search,
                            decoration: InputDecoration(
                              hintText: tr(context, 'search_hint'),
                              hintStyle: TextStyle(
                                  color: palette.faint, fontSize: 13),
                              filled: true,
                              fillColor: palette.fieldBg,
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              prefixIcon: Padding(
                                padding: const EdgeInsets.only(left: 14),
                                child: Icon(Icons.search,
                                    size: 20, color: palette.faint),
                              ),
                              prefixIconConstraints: const BoxConstraints(
                                  minWidth: 40, minHeight: 40),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: BorderSide(color: palette.border),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: BorderSide(color: palette.border),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide:
                                    const BorderSide(color: primaryColor),
                              ),
                              suffixIcon: AnimatedSwitcher(
                                duration: fastDuration,
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                transitionBuilder: (child, animation) =>
                                    ScaleTransition(
                                  scale: Tween<double>(begin: 0.7, end: 1)
                                      .animate(animation),
                                  child: FadeTransition(
                                      opacity: animation, child: child),
                                ),
                                child: _searchText.isEmpty
                                    ? const SizedBox.shrink(
                                        key: ValueKey('search-clear-hidden'))
                                    : IconButton(
                                        key: const ValueKey('search-clear'),
                                        onPressed: _clearSearch,
                                        visualDensity: VisualDensity.compact,
                                        padding: EdgeInsets.zero,
                                        icon: Icon(Icons.close_rounded,
                                            size: 18, color: palette.faint),
                                      ),
                              ),
                              suffixIconConstraints: const BoxConstraints(
                                  minWidth: 40, minHeight: 40),
                            ),
                          ),
                          const SizedBox(height: defaultPadding),
                          HeroCarousel(
                            onTapCategory: (name) =>
                                _toggleCategory(name, categories),
                          ),
                          const SizedBox(height: defaultPadding),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _QuickChip(
                                  icon: Icons.bolt,
                                  label: tr(context, 'vente_flash'),
                                  color: const Color(0xFFF59E0B),
                                  active: _promoFilters.contains('flash'),
                                  onTap: () => _togglePromo('flash'),
                                ),
                                const SizedBox(width: 8),
                                _QuickChip(
                                  icon: Icons.local_offer_outlined,
                                  label: tr(context, 'promotion'),
                                  color: const Color(0xFFEF4444),
                                  active: _promoFilters.contains('promo'),
                                  onTap: () => _togglePromo('promo'),
                                ),
                                const SizedBox(width: 8),
                                _QuickChip(
                                  icon: Icons.event_available_outlined,
                                  label: tr(context, 'services'),
                                  color: primaryColor,
                                  onTap: () => context.push('/services'),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: defaultPadding / 1.2),
                          Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  onTap: () => _openMenu(categories),
                                  borderRadius: BorderRadius.circular(
                                      defaultBorderRadius),
                                  child: Container(
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: primaryColor,
                                      borderRadius: BorderRadius.circular(
                                          defaultBorderRadius),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.menu,
                                            color: Colors.white, size: 20),
                                        const SizedBox(width: 8),
                                        Text(
                                          tr(context, 'menu'),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      context.push('/configurator'),
                                  icon: const Icon(Icons.handyman_outlined,
                                      size: 17),
                                  label: Text(
                                    tr(context, 'configurateur'),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(0, 44),
                                    foregroundColor: palette.text,
                                    side: BorderSide(color: palette.border),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (_categoryNames.isNotEmpty ||
                              _promoFilters.isNotEmpty) ...[
                            const SizedBox(height: defaultPadding),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                for (final name in _categoryNames)
                                  _ActiveFilterChip(
                                    icon: Icons.category_outlined,
                                    label: name,
                                    color: primaryColor,
                                    onRemove: () => _toggleCategory(
                                        name, categories),
                                  ),
                                for (final filter in _promoFilters)
                                  _ActiveFilterChip(
                                    icon: filter == 'flash'
                                        ? Icons.bolt
                                        : Icons.local_offer_outlined,
                                    label: filter == 'flash'
                                        ? tr(context, 'vente_flash')
                                        : tr(context, 'promotion'),
                                    color: filter == 'flash'
                                        ? const Color(0xFFF59E0B)
                                        : const Color(0xFFEF4444),
                                    onRemove: () => _togglePromo(filter),
                                  ),
                                TextButton.icon(
                                  onPressed: () {
                                    _clearSearch();
                                    setState(() {
                                      _categoryNames.clear();
                                      _promoFilters.clear();
                                    });
                                  },
                                  icon: const Icon(Icons.restart_alt_rounded,
                                      size: 16),
                                  label: Text(tr(context, 'clear_all')),
                                  style: TextButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8),
                                    textStyle: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: defaultPadding),
                        ],
                      ),
                    ),
                  ),
                  if (filtered.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyState(
                        icon: Icons.inventory_2_outlined,
                        title: products.isEmpty
                            ? tr(context, 'no_products')
                            : tr(context, 'no_results'),
                        subtitle: products.isEmpty
                            ? tr(context, 'no_products_sub')
                            : tr(context, 'no_results_sub'),
                      )
                          .animate(key: ValueKey('empty-$_filterKey'))
                          .fadeIn(duration: mediumDuration),
                    )
                  else
                    SliverPadding(
                      key: ValueKey('grid-$_filterKey'),
                      padding: const EdgeInsets.fromLTRB(defaultPadding, 0,
                          defaultPadding, defaultPadding * 1.5),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, i) {
                            final product = filtered[i];
                            final delay =
                                Duration(milliseconds: i.clamp(0, 8) * 35);
                            return Padding(
                              padding: const EdgeInsets.only(
                                  bottom: defaultPadding),
                              child: ProductRowCard(
                                image: product.imageUrl,
                                heroTag: 'product-${product.id}',
                                categoryName:
                                    categoryNames[product.categoryId] ??
                                        tr(context, 'nav_shop'),
                                title: product.name,
                                price: product.price,
                                stock: product.stock,
                                oldPrice: _effectiveOldPrice(product),
                                badge: _effectiveBadge(product),
                                isFavorite: wishlist.contains(product.id),
                                onToggleFavorite: () => context
                                    .read<WishlistProvider>()
                                    .toggle(product.id),
                                onAddToCart: product.stock <= 0
                                    ? null
                                    : () => _addToCart(product),
                                press: () => _openDetails(product),
                              )
                                  .animate(key: ValueKey(product.id))
                                  .fadeIn(
                                      delay: delay,
                                      duration: mediumDuration,
                                      curve: Curves.easeOutCubic)
                                  .slideY(
                                      delay: delay,
                                      duration: mediumDuration,
                                      begin: 0.08,
                                      end: 0,
                                      curve: Curves.easeOutCubic),
                            );
                          },
                          childCount: filtered.length,
                        ),
                      ),
                    ),
                  const SliverToBoxAdapter(child: StoreFooter()),
                ],
              );
            },
          );
        },
      ),
    );
  }

  String? _effectiveBadge(Product p) {
    if (p.badge != null && p.badge!.isNotEmpty) return p.badge;
    final h = p.name.hashCode.abs();
    if (h % 5 == 0) return 'flash';
    if (h % 3 == 0) return 'promo';
    return null;
  }

  double? _effectiveOldPrice(Product p) {
    if (p.oldPrice != null) return p.oldPrice;
    return _effectiveBadge(p) != null
        ? (p.price * 1.25).roundToDouble()
        : null;
  }

  String? _categoryIdForName(
      String name, List<ProductCategory> categories) {
    for (final c in categories) {
      if (c.name.toLowerCase() == name.toLowerCase()) return c.id;
    }
    return null;
  }

  void _openDetails(Product product) {
    context.push('/product/${product.id}', extra: product);
  }
}

class _ActiveFilterChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onRemove;
  const _ActiveFilterChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.only(left: 10, right: 4),
      height: 34,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: palette.text,
            ),
          ),
          const SizedBox(width: 2),
          InkWell(
            onTap: onRemove,
            customBorder: const CircleBorder(),
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: Icon(Icons.close_rounded, size: 14, color: palette.text),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool active;

  const _QuickChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return PressScale(
      onTap: onTap,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: active ? color.withValues(alpha: 0.14) : palette.card,
          border: Border.all(
              color: active ? color : palette.border,
              width: active ? 1.4 : 1),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: active ? color : palette.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

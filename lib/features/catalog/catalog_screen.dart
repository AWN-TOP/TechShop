import 'dart:async';
import 'dart:math';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../../shared/widgets/app_menu_sheet.dart';
import '../../shared/widgets/awn_logo.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/network_image_with_loader.dart';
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
import 'recently_viewed_store.dart';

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
  String _sort = 'default';
  List<String> _recentSearches = [];
  List<String> _recentIds = [];

  @override
  void initState() {
    super.initState();
    _productsStream = _service.productsStream();
    _categoriesStream = _service.categoriesStream();
    _loadRecentSearches();
    _loadRecentlyViewed();
  }

  Future<void> _loadRecentSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList('recent_searches') ?? const [];
      if (mounted) setState(() => _recentSearches = list);
    } catch (_) {}
  }

  Future<void> _saveRecentSearch(String term) async {
    final q = term.trim();
    if (q.length < 2) return;
    final list = [
      q,
      ..._recentSearches.where((e) => e.toLowerCase() != q.toLowerCase()),
    ].take(5).toList();
    if (mounted) setState(() => _recentSearches = list);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('recent_searches', list);
    } catch (_) {}
  }

  Future<void> _clearRecentSearches() async {
    setState(() => _recentSearches = []);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('recent_searches');
    } catch (_) {}
  }

  Future<void> _loadRecentlyViewed() async {
    final ids = await RecentlyViewedStore.load();
    if (!mounted) return;
    setState(() => _recentIds = ids);
  }

  void _applyRecent(String term) {
    _searchDebounce?.cancel();
    _searchCtrl.text = term;
    _searchCtrl.selection = TextSelection.collapsed(offset: term.length);
    setState(() {
      _searchText = term;
      _query = term;
    });
    _saveRecentSearch(term);
  }

  double _ratingFor(Product p) {
    final seed = p.name.hashCode.abs();
    return 4.0 + (seed % 10) / 10;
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
      if (q.isNotEmpty) _saveRecentSearch(q);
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

  PopupMenuItem<String> _sortItem(BuildContext context, String value) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(
            _sort == value
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 18,
            color: _sort == value ? primaryColor : context.palette.faint,
          ),
          const SizedBox(width: 8),
          Text(tr(context, 'sort_$value')),
        ],
      ),
    );
  }

  void _addToCart(Product product) {
    context.read<CartProvider>().addProduct(product);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tr(context, 'added_to_cart').replaceAll('{name}', product.name),
        ),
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

  bool _matchesCategory(
    Product p,
    List<ProductCategory> categories,
    Map<String, String> categoryNames,
  ) {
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
              final recentProducts = <Product>[];
              for (final id in _recentIds) {
                for (final product in products) {
                  if (product.id == id) {
                    recentProducts.add(product);
                    break;
                  }
                }
              }
              final filtered = products.where((p) {
                final matchesQuery =
                    _query.isEmpty ||
                    p.name.toLowerCase().contains(_query.toLowerCase());
                final matchesCategory = _matchesCategory(
                  p,
                  categories,
                  categoryNames,
                );
                final matchesPromo = _matchesPromo(p);
                return matchesQuery && matchesCategory && matchesPromo;
              }).toList();
              if (_sort == 'price_asc') {
                filtered.sort((a, b) => a.price.compareTo(b.price));
              } else if (_sort == 'price_desc') {
                filtered.sort((a, b) => b.price.compareTo(a.price));
              } else if (_sort == 'rating') {
                filtered.sort((a, b) => _ratingFor(b).compareTo(_ratingFor(a)));
              }

              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        defaultPadding,
                        defaultPadding / 2,
                        defaultPadding,
                        0,
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const AwnLogo(size: 40),
                              const Spacer(),
                              const TopControls(),
                              IconButton(
                                tooltip: tr(context, 'favorites'),
                                onPressed: () => context.push('/wishlist'),
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 34,
                                  minHeight: 34,
                                ),
                                icon: Icon(
                                  Icons.favorite_border_rounded,
                                  size: 22,
                                  color: palette.text,
                                ),
                              ),
                              IconButton(
                                tooltip: tr(context, 'notifications'),
                                onPressed: () => context.push('/notifications'),
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 34,
                                  minHeight: 34,
                                ),
                                icon: Icon(
                                  Icons.notifications_none_rounded,
                                  size: 22,
                                  color: palette.text,
                                ),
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
                                color: palette.faint,
                                fontSize: 13,
                              ),
                              filled: true,
                              fillColor: palette.fieldBg,
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              prefixIcon: Padding(
                                padding: const EdgeInsets.only(left: 14),
                                child: Icon(
                                  Icons.search,
                                  size: 20,
                                  color: palette.faint,
                                ),
                              ),
                              prefixIconConstraints: const BoxConstraints(
                                minWidth: 40,
                                minHeight: 40,
                              ),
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
                                borderSide: const BorderSide(
                                  color: primaryColor,
                                ),
                              ),
                              suffixIcon: AnimatedSwitcher(
                                duration: fastDuration,
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                transitionBuilder: (child, animation) =>
                                    ScaleTransition(
                                      scale: Tween<double>(
                                        begin: 0.7,
                                        end: 1,
                                      ).animate(animation),
                                      child: FadeTransition(
                                        opacity: animation,
                                        child: child,
                                      ),
                                    ),
                                child: _searchText.isEmpty
                                    ? const SizedBox.shrink(
                                        key: ValueKey('search-clear-hidden'),
                                      )
                                    : IconButton(
                                        key: const ValueKey('search-clear'),
                                        onPressed: _clearSearch,
                                        visualDensity: VisualDensity.compact,
                                        padding: EdgeInsets.zero,
                                        icon: Icon(
                                          Icons.close_rounded,
                                          size: 18,
                                          color: palette.faint,
                                        ),
                                      ),
                              ),
                              suffixIconConstraints: const BoxConstraints(
                                minWidth: 40,
                                minHeight: 40,
                              ),
                            ),
                          ),
                          if (_searchText.isEmpty &&
                              _query.isEmpty &&
                              _recentSearches.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        tr(context, 'recent_searches'),
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: palette.muted,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      for (final term in _recentSearches)
                                        InkWell(
                                          onTap: () => _applyRecent(term),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: palette.card,
                                              border: Border.all(
                                                color: palette.border,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.history_rounded,
                                                  size: 13,
                                                  color: palette.faint,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  term,
                                                  style: TextStyle(
                                                    fontSize: 11.5,
                                                    color: palette.text,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                TextButton(
                                  onPressed: _clearRecentSearches,
                                  style: TextButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  child: Text(
                                    tr(context, 'clear_history'),
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: defaultPadding),
                          HeroCarousel(
                            onTapCategory: (name) =>
                                _toggleCategory(name, categories),
                          ),
                          if (recentProducts.isNotEmpty) ...[
                            const SizedBox(height: defaultPadding),
                            _RecentlyViewedRail(
                              products: recentProducts,
                              onTap: _openDetails,
                            ),
                          ],
                          const SizedBox(height: defaultPadding),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _QuickChip(
                                  icon: Icons.explore_outlined,
                                  label: tr(context, 'discover'),
                                  color: const Color(0xFF31B0D8),
                                  onTap: () => _discover(products),
                                ),
                                const SizedBox(width: 8),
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
                                    defaultBorderRadius,
                                  ),
                                  child: Container(
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: primaryColor,
                                      borderRadius: BorderRadius.circular(
                                        defaultBorderRadius,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.menu,
                                          color: Colors.white,
                                          size: 20,
                                        ),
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
                              const SizedBox(width: 8),
                              Container(
                                height: 44,
                                width: 46,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(
                                    defaultBorderRadius,
                                  ),
                                  border: Border.all(color: palette.border),
                                ),
                                child: PopupMenuButton<String>(
                                  tooltip: tr(context, 'sort_by'),
                                  padding: EdgeInsets.zero,
                                  icon: Icon(
                                    Icons.sort_rounded,
                                    size: 21,
                                    color: palette.text,
                                  ),
                                  onSelected: (value) =>
                                      setState(() => _sort = value),
                                  itemBuilder: (context) => [
                                    _sortItem(context, 'default'),
                                    _sortItem(context, 'price_asc'),
                                    _sortItem(context, 'price_desc'),
                                    _sortItem(context, 'rating'),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      context.push('/configurator'),
                                  icon: const Icon(
                                    Icons.handyman_outlined,
                                    size: 17,
                                  ),
                                  label: Text(
                                    tr(context, 'configurateur'),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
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
                                    onRemove: () =>
                                        _toggleCategory(name, categories),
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
                                  icon: const Icon(
                                    Icons.restart_alt_rounded,
                                    size: 16,
                                  ),
                                  label: Text(tr(context, 'clear_all')),
                                  style: TextButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    textStyle: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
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
                      child:
                          EmptyState(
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
                      padding: const EdgeInsets.fromLTRB(
                        defaultPadding,
                        0,
                        defaultPadding,
                        defaultPadding * 1.5,
                      ),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((context, i) {
                          final product = filtered[i];
                          final delay = Duration(
                            milliseconds: i.clamp(0, 8) * 35,
                          );
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: defaultPadding,
                            ),
                            child:
                                ProductRowCard(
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
                                      curve: Curves.easeOutCubic,
                                    )
                                    .slideY(
                                      delay: delay,
                                      duration: mediumDuration,
                                      begin: 0.08,
                                      end: 0,
                                      curve: Curves.easeOutCubic,
                                    ),
                          );
                        }, childCount: filtered.length),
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
    return _effectiveBadge(p) != null ? (p.price * 1.25).roundToDouble() : null;
  }

  String? _categoryIdForName(String name, List<ProductCategory> categories) {
    for (final c in categories) {
      if (c.name.toLowerCase() == name.toLowerCase()) return c.id;
    }
    return null;
  }

  Future<void> _openDetails(Product product) async {
    await context.push('/product/${product.id}', extra: product);
    if (!mounted) return;
    await _loadRecentlyViewed();
  }

  void _discover(List<Product> products) {
    final available = products.where((p) => p.stock > 0).toList();
    if (available.isEmpty) return;
    _openDetails(available[Random().nextInt(available.length)]);
  }
}

class _RecentlyViewedRail extends StatelessWidget {
  final List<Product> products;
  final ValueChanged<Product> onTap;

  const _RecentlyViewedRail({required this.products, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.history_rounded, size: 17, color: primaryColor),
            const SizedBox(width: 6),
            Text(
              tr(context, 'recently_viewed'),
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 184,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final product = products[i];
              return SizedBox(
                width: 142,
                child: HoverLift(
                  hoverScale: 1.025,
                  pressedScale: 0.975,
                  child: Material(
                    color: palette.card,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => onTap(product),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: palette.border),
                        ),
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AspectRatio(
                              aspectRatio: 1.17,
                              child: NetworkImageWithLoader(
                                product.imageUrl,
                                radius: 11,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              product.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                height: 1.2,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${product.price.toStringAsFixed(0)} MAD',
                              style: TextStyle(
                                color: palette.price,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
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
            width: active ? 1.4 : 1,
          ),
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

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../../shared/widgets/network_image_with_loader.dart';
import '../../shared/widgets/press_scale.dart';
import '../auth/auth_provider.dart';
import '../cart/cart_provider.dart';
import '../wishlist/wishlist_provider.dart';
import 'catalog_service.dart';
import 'models/product.dart';
import 'recently_viewed_store.dart';
import 'reviews_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final PageController _pageCtrl = PageController();
  final TextEditingController _reviewCtrl = TextEditingController();
  final ReviewsService _reviewsService = ReviewsService();
  late final Stream<List<ProductReview>> _reviewsStream;
  int _quantity = 1;
  int _page = 0;
  int _rating = 0;
  bool _submittingReview = false;
  bool _prefilledReview = false;

  @override
  void initState() {
    super.initState();
    _reviewsStream = _reviewsService.reviewsStream(widget.product.id);
    RecentlyViewedStore.add(widget.product.id);
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _reviewCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitReview(List<ProductReview> reviews) async {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    if (user == null) return;
    if (_rating == 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(tr(context, 'rating_required'))));
      return;
    }
    setState(() => _submittingReview = true);
    try {
      await _reviewsService.submitReview(
        productId: widget.product.id,
        userId: user.uid,
        userName: auth.displayName,
        rating: _rating.toDouble(),
        comment: _reviewCtrl.text.trim(),
      );
      if (!mounted) return;
      _reviewCtrl.clear();
      setState(() {
        _rating = 0;
        _submittingReview = false;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(tr(context, 'review_added'))));
    } catch (_) {
      if (!mounted) return;
      setState(() => _submittingReview = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(tr(context, 'review_error'))));
    }
  }

  void _openImage(List<String> images, int index) {
    if (images.isEmpty) return;
    showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Center(
                  child: NetworkImageWithLoader(
                    images[index.clamp(0, images.length - 1)],
                    fit: BoxFit.contain,
                    radius: 0,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 40,
              right: 16,
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _prefillReview(String userId, List<ProductReview> reviews) {
    if (_prefilledReview) return;
    _prefilledReview = true;
    final mine = reviews.where((r) => r.userId == userId).toList();
    if (mine.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _rating = mine.first.rating.round().clamp(1, 5);
        _reviewCtrl.text = mine.first.comment;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final palette = context.palette;
    final outOfStock = product.stock <= 0;
    final auth = context.watch<AuthProvider>();
    final wishlist = context.watch<WishlistProvider>();
    final isFavorite = wishlist.contains(product.id);
    final images = product.galleryImages;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 340,
            pinned: true,
            backgroundColor: palette.surface,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: palette.card,
                child: IconButton(
                  icon: Icon(Icons.arrow_back, color: palette.text),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: CircleAvatar(
                  backgroundColor: palette.card,
                  child: IconButton(
                    tooltip: tr(context, 'favorites'),
                    icon: Icon(
                      isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: isFavorite ? errorColor : palette.text,
                      size: 21,
                    ),
                    onPressed: () => wishlist.toggle(product.id),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Padding(
                padding: const EdgeInsets.all(defaultPadding),
                child: SafeArea(
                  child: Hero(
                    tag: 'product-${product.id}',
                    child: images.isEmpty
                        ? Container(
                            decoration: BoxDecoration(
                              color: palette.fieldBg,
                              borderRadius: BorderRadius.circular(
                                defaultBorderRadius,
                              ),
                            ),
                            child: Icon(
                              Icons.image_outlined,
                              color: palette.faint,
                              size: 48,
                            ),
                          )
                        : Stack(
                            children: [
                              PageView.builder(
                                controller: _pageCtrl,
                                itemCount: images.length,
                                onPageChanged: (i) => setState(() => _page = i),
                                itemBuilder: (context, i) => GestureDetector(
                                  onTap: () => _openImage(images, i),
                                  child: NetworkImageWithLoader(
                                    images[i],
                                    radius: defaultBorderRadius,
                                  ),
                                ),
                              ),
                              if (images.length > 1)
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: 10,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      for (var i = 0; i < images.length; i++)
                                        AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 200,
                                          ),
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 3,
                                          ),
                                          width: i == _page ? 18 : 6,
                                          height: 6,
                                          decoration: BoxDecoration(
                                            color: i == _page
                                                ? Colors.white
                                                : Colors.white54,
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: defaultPadding / 2),
                  Row(
                    children: [
                      Text(
                        '${product.price.toStringAsFixed(2)} MAD',
                        style: TextStyle(
                          color: palette.price,
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                        ),
                      ),
                      if (product.oldPrice != null &&
                          product.oldPrice! > product.price) ...[
                        const SizedBox(width: 8),
                        Text(
                          '${product.oldPrice!.toStringAsFixed(0)} MAD',
                          style: TextStyle(
                            color: palette.faint,
                            fontSize: 13,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: outOfStock
                              ? errorColor.withValues(alpha: 0.12)
                              : (product.stock <= 3
                                    ? warningColor.withValues(alpha: 0.12)
                                    : successColor.withValues(alpha: 0.12)),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          outOfStock
                              ? tr(context, 'out_of_stock')
                              : product.stock <= 3
                              ? '${tr(context, 'low_stock')} • ${product.stock}'
                              : tr(
                                  context,
                                  'in_stock',
                                ).replaceAll('{count}', '${product.stock}'),
                          style: TextStyle(
                            fontSize: 12,
                            color: outOfStock
                                ? errorColor
                                : (product.stock <= 3
                                      ? warningColor
                                      : successColor),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: defaultPadding * 1.5),
                  Text(
                    tr(context, 'product_details'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: defaultPadding / 2),
                  Text(
                    product.description.isEmpty
                        ? tr(context, 'description_none')
                        : product.description,
                    style: TextStyle(height: 1.5, color: palette.muted),
                  ),
                  if (product.specs.isNotEmpty) ...[
                    const SizedBox(height: defaultPadding * 1.5),
                    Text(
                      tr(context, 'specs'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: defaultPadding / 2),
                    Container(
                      decoration: BoxDecoration(
                        color: palette.card,
                        borderRadius: BorderRadius.circular(
                          defaultBorderRadius,
                        ),
                        border: Border.all(color: palette.border),
                      ),
                      child: Column(
                        children: [
                          for (final entry in product.specs.entries)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: defaultPadding,
                                vertical: 10,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      entry.key,
                                      style: TextStyle(
                                        color: palette.muted,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      entry.value,
                                      textAlign: TextAlign.end,
                                      style: TextStyle(
                                        color: palette.text,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: defaultPadding * 2),
                  _SimilarProducts(product: product),
                  const SizedBox(height: defaultPadding * 2),
                  StreamBuilder<List<ProductReview>>(
                    stream: _reviewsStream,
                    builder: (context, snap) {
                      final reviews = snap.data ?? [];
                      final average = reviews.isEmpty
                          ? 0.0
                          : reviews.fold<double>(0, (a, r) => a + r.rating) /
                                reviews.length;
                      final user = auth.user;
                      if (user != null) _prefillReview(user.uid, reviews);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                tr(context, 'reviews'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              const Spacer(),
                              if (reviews.isNotEmpty) ...[
                                const Icon(
                                  Icons.star_rounded,
                                  size: 18,
                                  color: Color(0xFFF5B301),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${average.toStringAsFixed(1)} (${reviews.length})',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: defaultPadding / 2),
                          if (snap.connectionState == ConnectionState.waiting)
                            const Padding(
                              padding: EdgeInsets.all(defaultPadding),
                              child: Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          else if (reviews.isEmpty)
                            Text(
                              tr(context, 'no_reviews'),
                              style: TextStyle(
                                color: palette.muted,
                                fontSize: 12.5,
                              ),
                            )
                          else
                            for (final review in reviews)
                              Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: palette.card,
                                  borderRadius: BorderRadius.circular(
                                    defaultBorderRadius,
                                  ),
                                  border: Border.all(color: palette.border),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          review.userName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Row(
                                          children: [
                                            for (var i = 1; i <= 5; i++)
                                              Icon(
                                                i <= review.rating.round()
                                                    ? Icons.star_rounded
                                                    : Icons.star_border_rounded,
                                                size: 13,
                                                color: const Color(0xFFF5B301),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    if (review.comment.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        review.comment,
                                        style: TextStyle(
                                          color: palette.muted,
                                          fontSize: 12.5,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                          const SizedBox(height: defaultPadding),
                          Text(
                            tr(context, 'write_review'),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            tr(context, 'your_rating'),
                            style: TextStyle(
                              color: palette.muted,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              for (var i = 1; i <= 5; i++)
                                IconButton(
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                    minWidth: 36,
                                    minHeight: 36,
                                  ),
                                  onPressed: () => setState(() => _rating = i),
                                  icon: Icon(
                                    i <= _rating
                                        ? Icons.star_rounded
                                        : Icons.star_border_rounded,
                                    color: const Color(0xFFF5B301),
                                    size: 28,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _reviewCtrl,
                            maxLines: 3,
                            decoration: InputDecoration(
                              hintText: tr(context, 'your_review'),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _submittingReview || user == null
                                  ? null
                                  : () => _submitReview(reviews),
                              child: _submittingReview
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(tr(context, 'submit_review')),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .08),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: palette.border),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _quantity > 1
                          ? () => setState(() => _quantity--)
                          : null,
                      icon: const Icon(Icons.remove, size: 19),
                    ),
                    Text(
                      '$_quantity',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    IconButton(
                      onPressed: !outOfStock && _quantity < product.stock
                          ? () => setState(() => _quantity++)
                          : null,
                      icon: const Icon(Icons.add, size: 19),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: HoverLift(
                  hoverScale: 1.015,
                  pressedScale: 0.985,
                  child: ElevatedButton.icon(
                    onPressed: outOfStock
                        ? null
                        : () {
                            context.read<CartProvider>().addProduct(
                              product,
                              quantity: _quantity,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  tr(context, 'added_qty_to_cart')
                                      .replaceAll('{qty}', '$_quantity')
                                      .replaceAll('{name}', product.name),
                                ),
                              ),
                            );
                            Navigator.of(context).pop();
                          },
                    icon: const Icon(Icons.shopping_bag_outlined, size: 20),
                    label: Text(
                      outOfStock
                          ? tr(context, 'unavailable')
                          : tr(context, 'add_to_cart'),
                    ),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 50),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SimilarProducts extends StatelessWidget {
  final Product product;
  const _SimilarProducts({required this.product});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final service = CatalogService();
    return StreamBuilder<List<Product>>(
      stream: service.productsStream(),
      builder: (context, snap) {
        final similar = (snap.data ?? [])
            .where(
              (p) => p.id != product.id && p.categoryId == product.categoryId,
            )
            .take(8)
            .toList();
        if (similar.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(context, 'similar_products'),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            const SizedBox(height: defaultPadding / 2),
            SizedBox(
              height: 196,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: similar.length,
                itemBuilder: (context, i) {
                  final p = similar[i];
                  return GestureDetector(
                    onTap: () => context.push('/product/${p.id}', extra: p),
                    child: Container(
                      width: 132,
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: palette.card,
                        borderRadius: BorderRadius.circular(
                          defaultBorderRadius,
                        ),
                        border: Border.all(color: palette.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AspectRatio(
                            aspectRatio: 1.1,
                            child: NetworkImageWithLoader(
                              p.imageUrl,
                              radius: defaultBorderRadius,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: palette.text,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${p.price.toStringAsFixed(0)} MAD',
                            style: TextStyle(
                              color: palette.price,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

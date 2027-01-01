import 'package:material_ui/material_ui.dart';

import '../../core/app_palette.dart';
import '../../core/constants.dart';
import 'network_image_with_loader.dart';

/// Carte produit (style sombre violet, avis étoilé, bouton Ajouter).
class ProductCard extends StatefulWidget {
  const ProductCard({
    super.key,
    required this.image,
    required this.categoryName,
    required this.title,
    required this.price,
    required this.press,
    this.onAddToCart,
    this.heroTag,
    this.oldPrice,
    this.badge,
    this.ratingSeed,
    this.isFavorite = false,
    this.onToggleFavorite,
  });

  final String image, categoryName, title;
  final double price;
  final VoidCallback press;
  final VoidCallback? onAddToCart;
  final String? heroTag;
  final double? oldPrice;
  final String? badge;
  final String? ratingSeed;
  final bool isFavorite;
  final VoidCallback? onToggleFavorite;

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  double get _rating {
    final seed = (widget.ratingSeed ?? widget.title).hashCode.abs();
    return 4.0 + (seed % 10) / 10;
  }

  int get _reviews => 40 + (widget.title.hashCode.abs() % 460);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final hasDiscount =
        widget.oldPrice != null && widget.oldPrice! > widget.price;
    final discountPercent = hasDiscount
        ? ((widget.oldPrice! - widget.price) / widget.oldPrice! * 100).round()
        : null;
    final image = NetworkImageWithLoader(
      widget.image,
      radius: defaultBorderRadius,
    );
    return AnimatedScale(
      scale: _pressed ? 0.965 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Material(
        color: palette.card,
        borderRadius: BorderRadius.circular(defaultBorderRadius * 1.3),
        child: InkWell(
          onTap: widget.press,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          borderRadius: BorderRadius.circular(defaultBorderRadius * 1.3),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: palette.border),
              borderRadius: BorderRadius.circular(defaultBorderRadius * 1.3),
            ),
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 1.12,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: widget.heroTag == null
                            ? image
                            : Hero(tag: widget.heroTag!, child: image),
                      ),
                      if (discountPercent != null)
                        Positioned(
                          left: 6,
                          top: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: errorColor,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '-$discountPercent%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      if (widget.badge == 'flash')
                        Positioned(
                          left: 6,
                          top: discountPercent != null ? 32 : 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF59E0B),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(Icons.bolt,
                                size: 12, color: Colors.white),
                          ),
                        ),
                      if (widget.onToggleFavorite != null)
                        Positioned(
                          right: 4,
                          top: 4,
                          child: _FavoriteButton(
                            isFavorite: widget.isFavorite,
                            onTap: widget.onToggleFavorite!,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.categoryName.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9,
                    letterSpacing: 0.3,
                    fontWeight: FontWeight.w600,
                    color: palette.faint,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: palette.text,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(Icons.star_rounded,
                        size: 13, color: Color(0xFFF5B301)),
                    const SizedBox(width: 2),
                    Text(
                      _rating.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: palette.text,
                      ),
                    ),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(
                        '($_reviews)',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 9.5, color: palette.faint),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (hasDiscount)
                            Text(
                              '${widget.oldPrice!.toStringAsFixed(0)} MAD',
                              style: TextStyle(
                                color: palette.faint,
                                fontSize: 9.5,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          Text(
                            '${widget.price.toStringAsFixed(0)} MAD',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: hasDiscount ? errorColor : palette.price,
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.onAddToCart != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: SizedBox(
                          height: 28,
                          child: ElevatedButton(
                            onPressed: widget.onAddToCart,
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(0, 28),
                              padding: const EdgeInsets.symmetric(horizontal: 9),
                              backgroundColor:
                                  hasDiscount ? errorColor : primaryColor,
                              foregroundColor: Colors.white,
                              textStyle: const TextStyle(
                                  fontSize: 10, fontWeight: FontWeight.w700),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text('Ajouter'),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  final bool isFavorite;
  final VoidCallback onTap;
  const _FavoriteButton({required this.isFavorite, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.38),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: Tween<double>(begin: 0.6, end: 1).animate(animation),
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: Icon(
              isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              key: ValueKey(isFavorite),
              size: 16,
              color: isFavorite ? const Color(0xFFFF4D6D) : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

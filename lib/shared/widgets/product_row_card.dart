import 'package:material_ui/material_ui.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import 'network_image_with_loader.dart';
import 'press_scale.dart';

/// Carte produit horizontale façon Amazon : une image par ligne.
class ProductRowCard extends StatelessWidget {
  const ProductRowCard({
    super.key,
    required this.image,
    required this.categoryName,
    required this.title,
    required this.price,
    required this.press,
    this.stock = 0,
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
  final int stock;
  final VoidCallback press;
  final VoidCallback? onAddToCart;
  final String? heroTag;
  final double? oldPrice;
  final String? badge;
  final String? ratingSeed;
  final bool isFavorite;
  final VoidCallback? onToggleFavorite;

  double get _rating {
    final seed = (ratingSeed ?? title).hashCode.abs();
    return 4.0 + (seed % 10) / 10;
  }

  int get _reviews => 40 + (title.hashCode.abs() % 460);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final hasDiscount = oldPrice != null && oldPrice! > price;
    final discountPercent = hasDiscount
        ? ((oldPrice! - price) / oldPrice! * 100).round()
        : null;
    final imageWidget = NetworkImageWithLoader(
      image,
      radius: defaultBorderRadius,
    );

    return HoverLift(
      hoverScale: 1.012,
      pressedScale: 0.988,
      child: Material(
        color: palette.card,
        borderRadius: BorderRadius.circular(defaultBorderRadius * 1.3),
        child: InkWell(
          onTap: press,
          borderRadius: BorderRadius.circular(defaultBorderRadius * 1.3),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: palette.border),
              borderRadius: BorderRadius.circular(defaultBorderRadius * 1.3),
            ),
            padding: const EdgeInsets.all(10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 126,
                  height: 138,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: heroTag == null
                            ? imageWidget
                            : Hero(tag: heroTag!, child: imageWidget),
                      ),
                      if (discountPercent != null)
                        Positioned(
                          left: 6,
                          top: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: errorColor,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '-$discountPercent%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      if (badge == 'flash')
                        Positioned(
                          left: 6,
                          bottom: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF59E0B),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(
                              Icons.bolt,
                              size: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              categoryName.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 9,
                                letterSpacing: 0.3,
                                fontWeight: FontWeight.w600,
                                color: palette.faint,
                              ),
                            ),
                          ),
                          if (onToggleFavorite != null)
                            InkWell(
                              onTap: onToggleFavorite,
                              borderRadius: BorderRadius.circular(20),
                              child: Padding(
                                padding: const EdgeInsets.all(2),
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  transitionBuilder: (child, animation) =>
                                      ScaleTransition(
                                        scale: Tween<double>(
                                          begin: 0.6,
                                          end: 1,
                                        ).animate(animation),
                                        child: child,
                                      ),
                                  child: Icon(
                                    isFavorite
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    key: ValueKey(isFavorite),
                                    size: 18,
                                    color: isFavorite
                                        ? const Color(0xFFFF4D6D)
                                        : palette.faint,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                          color: palette.text,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 14,
                            color: Color(0xFFF5B301),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            _rating.toStringAsFixed(1),
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: palette.text,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              '($_reviews)',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 9.5,
                                color: palette.faint,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (hasDiscount)
                                  Text(
                                    '${oldPrice!.toStringAsFixed(0)} MAD',
                                    style: TextStyle(
                                      color: palette.faint,
                                      fontSize: 9.5,
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                Text(
                                  '${price.toStringAsFixed(0)} MAD',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: hasDiscount
                                        ? errorColor
                                        : palette.price,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        stock <= 0
                            ? tr(context, 'out_of_stock')
                            : tr(
                                context,
                                'in_stock',
                              ).replaceAll('{count}', '$stock'),
                        style: TextStyle(
                          fontSize: 10,
                          color: stock <= 0 ? errorColor : successColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        height: 34,
                        child: ElevatedButton(
                          onPressed: onAddToCart,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 34),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            disabledBackgroundColor: palette.fieldBg,
                            disabledForegroundColor: palette.faint,
                            backgroundColor: hasDiscount
                                ? errorColor
                                : primaryColor,
                            foregroundColor: Colors.white,
                            textStyle: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.shopping_bag_outlined, size: 15),
                              const SizedBox(width: 6),
                              Text(tr(context, 'add_to_cart')),
                            ],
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
    );
  }
}

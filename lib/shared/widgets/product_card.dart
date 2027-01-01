import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import 'network_image_with_loader.dart';

/// Carte produit inspirée du kit UI (image, catégorie, titre, prix).
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.image,
    required this.categoryName,
    required this.title,
    required this.price,
    required this.press,
    this.onAddToCart,
  });

  final String image, categoryName, title;
  final double price;
  final VoidCallback press;
  final VoidCallback? onAddToCart;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(defaultBorderRadius),
      child: InkWell(
        onTap: press,
        borderRadius: BorderRadius.circular(defaultBorderRadius),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: blackColor10),
            borderRadius: BorderRadius.circular(defaultBorderRadius),
          ),
          padding: const EdgeInsets.all(defaultPadding / 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 1.15,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: NetworkImageWithLoader(
                        image,
                        radius: defaultBorderRadius,
                      ),
                    ),
                    if (onAddToCart != null)
                      Positioned(
                        right: 6,
                        bottom: 6,
                        child: SizedBox(
                          height: 36,
                          width: 36,
                          child: ElevatedButton(
                            onPressed: onAddToCart,
                            style: ElevatedButton.styleFrom(
                              minimumSize: Size.zero,
                              padding: EdgeInsets.zero,
                              backgroundColor: Colors.white,
                              foregroundColor: primaryColor,
                              elevation: 2,
                              shape: const CircleBorder(),
                            ),
                            child: const Icon(Icons.add_shopping_cart,
                                size: 18),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: defaultPadding / 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        categoryName.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium!
                            .copyWith(fontSize: 10),
                      ),
                      const SizedBox(height: defaultPadding / 4),
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall!
                            .copyWith(fontSize: 12),
                      ),
                      const Spacer(),
                      Text(
                        '${price.toStringAsFixed(2)} MAD',
                        style: const TextStyle(
                          color: priceColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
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

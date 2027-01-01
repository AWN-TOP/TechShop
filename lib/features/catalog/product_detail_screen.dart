import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../shared/widgets/network_image_with_loader.dart';
import '../cart/cart_provider.dart';
import 'models/product.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final outOfStock = product.stock <= 0;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 340,
            pinned: true,
            backgroundColor: Colors.white,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: Colors.white,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: blackColor),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Padding(
                padding: const EdgeInsets.all(defaultPadding),
                child: SafeArea(
                  child: NetworkImageWithLoader(
                    product.imageUrl,
                    radius: defaultBorderRadius,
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
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: defaultPadding / 2),
                  Row(
                    children: [
                      Text(
                        '${product.price.toStringAsFixed(2)} MAD',
                        style: const TextStyle(
                          color: priceColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: outOfStock
                              ? errorColor.withValues(alpha: 0.12)
                              : successColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          outOfStock
                              ? 'Rupture de stock'
                              : 'En stock : ${product.stock}',
                          style: TextStyle(
                            fontSize: 12,
                            color: outOfStock ? errorColor : successColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: defaultPadding),
                  Text(
                    product.description.isEmpty
                        ? 'Aucune description fournie.'
                        : product.description,
                    style:
                        const TextStyle(height: 1.5, color: blackColor60),
                  ),
                  const SizedBox(height: defaultPadding * 1.5),
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: blackColor10),
                          borderRadius:
                              BorderRadius.circular(defaultBorderRadius),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: _quantity > 1
                                  ? () => setState(() => _quantity--)
                                  : null,
                              icon: const Icon(Icons.remove, size: 20),
                            ),
                            Text(
                              '$_quantity',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600),
                            ),
                            IconButton(
                              onPressed: !outOfStock &&
                                      _quantity < product.stock
                                  ? () => setState(() => _quantity++)
                                  : null,
                              icon: const Icon(Icons.add, size: 20),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: defaultPadding),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: outOfStock
                              ? null
                              : () {
                                  context
                                      .read<CartProvider>()
                                      .addProduct(product,
                                          quantity: _quantity);
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(
                                    SnackBar(
                                      content: Text(
                                          '$_quantity × ${product.name} ajouté(s) au panier'),
                                    ),
                                  );
                                  Navigator.of(context).pop();
                                },
                          icon: const Icon(Icons.shopping_bag_outlined,
                              size: 20),
                          label: Text(
                              outOfStock ? 'Indisponible' : 'Ajouter au panier'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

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
    final scheme = Theme.of(context).colorScheme;
    final outOfStock = product.stock <= 0;

    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 4 / 3,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  color: scheme.surfaceContainerHighest,
                  child: product.imageUrl.trim().isEmpty
                      ? const Icon(Icons.image_outlined,
                          size: 64, color: Colors.black26)
                      : Image.network(
                          product.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Icon(
                              Icons.broken_image_outlined,
                              size: 64,
                              color: Colors.black26),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              product.name,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '${product.price.toStringAsFixed(2)} MAD',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              outOfStock ? 'Rupture de stock' : 'En stock : ${product.stock}',
              style: TextStyle(
                color: outOfStock ? scheme.error : Colors.green.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              product.description.isEmpty
                  ? 'Aucune description fournie.'
                  : product.description,
              style: const TextStyle(height: 1.5),
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                IconButton.outlined(
                  onPressed: _quantity > 1
                      ? () => setState(() => _quantity--)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    '$_quantity',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton.outlined(
                  onPressed: !outOfStock && _quantity < product.stock
                      ? () => setState(() => _quantity++)
                      : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: outOfStock
                  ? null
                  : () {
                      context
                          .read<CartProvider>()
                          .addProduct(product, quantity: _quantity);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '$_quantity × ${product.name} ajouté(s) au panier',
                          ),
                        ),
                      );
                      Navigator.of(context).pop();
                    },
              icon: const Icon(Icons.add_shopping_cart),
              label: Text(outOfStock ? 'Indisponible' : 'Ajouter au panier'),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/network_image_with_loader.dart';
import '../auth/auth_provider.dart';
import '../orders/orders_service.dart';
import 'cart_provider.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _submitting = false;

  Future<void> _checkout() async {
    final cart = context.read<CartProvider>();
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    if (user == null || cart.isEmpty) return;

    setState(() => _submitting = true);
    try {
      await OrdersService().placeOrder(
        userId: user.uid,
        userName: auth.displayName,
        items: cart.items,
        total: cart.total,
      );
      await cart.clear();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Commande passée avec succès !')),
      );
      context.go('/orders');
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Erreur lors de la commande. Réessayez.')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Panier (${cart.itemCount})'),
      ),
      body: cart.isEmpty
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const EmptyState(
                  icon: Icons.shopping_bag_outlined,
                  title: 'Votre panier est vide',
                  subtitle: 'Ajoutez des produits depuis la boutique.',
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: defaultPadding),
                  child: OutlinedButton(
                    onPressed: () => context.go('/catalog'),
                    child: const Text('Parcourir la boutique'),
                  ),
                ),
              ],
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(defaultPadding),
                    itemCount: cart.items.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: defaultPadding),
                    itemBuilder: (context, i) {
                      final item = cart.items[i];
                      return Row(
                        children: [
                          SizedBox(
                            width: 88,
                            height: 88,
                            child: NetworkImageWithLoader(
                              item.imageUrl,
                              radius: defaultBorderRadius,
                            ),
                          ),
                          const SizedBox(width: defaultPadding),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${item.price.toStringAsFixed(2)} MAD',
                                  style: const TextStyle(
                                      color: priceColor,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    _QuantityBtn(
                                      icon: Icons.remove,
                                      onTap: () => cart.updateQuantity(
                                          item.productId,
                                          item.quantity - 1),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12),
                                      child: Text('${item.quantity}'),
                                    ),
                                    _QuantityBtn(
                                      icon: Icons.add,
                                      onTap: () => cart.updateQuantity(
                                          item.productId,
                                          item.quantity + 1),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                cart.removeItem(item.productId),
                            icon: const Icon(Icons.delete_outline,
                                color: errorColor),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(defaultPadding),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border:
                        Border(top: BorderSide(color: blackColor5)),
                  ),
                  child: SafeArea(
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total',
                                style: TextStyle(color: blackColor60)),
                            Text(
                              '${cart.total.toStringAsFixed(2)} MAD',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: blackColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: defaultPadding),
                        ElevatedButton(
                          onPressed: _submitting ? null : _checkout,
                          child: _submitting
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white),
                                )
                              : const Text('Valider la commande'),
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

class _QuantityBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QuantityBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          border: Border.all(color: blackColor10),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 16),
      ),
    );
  }
}

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/network_image_with_loader.dart';
import 'cart_provider.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _promoCtrl = TextEditingController();
  bool _promoInvalid = false;

  @override
  void dispose() {
    _promoCtrl.dispose();
    super.dispose();
  }

  void _applyPromo(CartProvider cart) {
    final ok = cart.applyPromo(_promoCtrl.text);
    setState(() => _promoInvalid = !ok);
    if (ok) {
      FocusScope.of(context).unfocus();
      _promoCtrl.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final palette = context.palette;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.home_outlined, color: palette.text),
          onPressed: () => context.go('/catalog'),
        ),
        title: Text('${tr(context, 'cart')} (${cart.itemCount})'),
      ),
      body: cart.isEmpty
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                EmptyState(
                  icon: Icons.shopping_bag_outlined,
                  title: tr(context, 'empty_cart'),
                  subtitle: tr(context, 'empty_cart_sub'),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: defaultPadding),
                  child: OutlinedButton(
                    onPressed: () => context.go('/catalog'),
                    child: Text(tr(context, 'browse_shop')),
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
                                  style: TextStyle(
                                      color: palette.price,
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
                  decoration: BoxDecoration(
                    color: palette.card,
                    border:
                        Border(top: BorderSide(color: palette.border)),
                  ),
                  child: SafeArea(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _promoCtrl,
                                textCapitalization:
                                    TextCapitalization.characters,
                                onSubmitted: (_) => _applyPromo(cart),
                                decoration: InputDecoration(
                                  hintText: tr(context, 'promo_code_hint'),
                                  isDense: true,
                                  errorText:
                                      _promoInvalid ? tr(context, 'promo_invalid') : null,
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 10),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              height: 44,
                              child: FilledButton(
                                onPressed: () => _applyPromo(cart),
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(0, 44),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                ),
                                child: Text(tr(context, 'apply')),
                              ),
                            ),
                          ],
                        ),
                        if (cart.hasPromo) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(Icons.check_circle_rounded,
                                  size: 16, color: successColor),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  tr(context, 'promo_applied')
                                      .replaceAll('{code}', cart.promoCode ?? ''),
                                  style: TextStyle(
                                      color: successColor, fontSize: 12),
                                ),
                              ),
                              TextButton(
                                onPressed: cart.clearPromo,
                                child: Text(tr(context, 'remove')),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: defaultPadding / 2),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(tr(context, 'subtotal'),
                                style: TextStyle(color: palette.muted)),
                            Text(
                              '${cart.total.toStringAsFixed(2)} MAD',
                              style: TextStyle(color: palette.text),
                            ),
                          ],
                        ),
                        if (cart.discount > 0) ...[
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${tr(context, 'discount')} (${cart.promoCode})',
                                style: TextStyle(color: palette.muted),
                              ),
                              Text(
                                '-${cart.discount.toStringAsFixed(2)} MAD',
                                style: const TextStyle(color: successColor),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(tr(context, 'total'),
                                style: TextStyle(color: palette.muted)),
                            Text(
                              '${cart.grandTotal.toStringAsFixed(2)} MAD',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: palette.text,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: defaultPadding),
                        ElevatedButton(
                          onPressed: cart.isEmpty
                              ? null
                              : () => context.push('/checkout'),
                          child: Text(tr(context, 'checkout')),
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
    final palette = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          border: Border.all(color: palette.border),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 16),
      ),
    );
  }
}

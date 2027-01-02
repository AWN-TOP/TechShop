import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/network_image_with_loader.dart';
import '../../shared/widgets/press_scale.dart';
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

  Future<void> _applyPromo(CartProvider cart) async {
    final ok = await cart.applyPromo(_promoCtrl.text);
    if (!mounted) return;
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: defaultPadding,
                  ),
                  child: OutlinedButton(
                    onPressed: () => context.go('/catalog'),
                    child: Text(tr(context, 'browse_shop')),
                  ),
                ),
              ],
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
              children: [
                Text(
                  tr(context, 'review_order'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < cart.items.length; i++) ...[
                  _CartItemCard(item: cart.items[i], cart: cart),
                  if (i != cart.items.length - 1) const SizedBox(height: 12),
                ],
                const SizedBox(height: 22),
                Text(
                  tr(context, 'coupon_section'),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: palette.fieldBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 14),
                      Icon(
                        Icons.local_offer_outlined,
                        size: 19,
                        color: palette.faint,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _promoCtrl,
                          textCapitalization: TextCapitalization.characters,
                          onSubmitted: (_) => _applyPromo(cart),
                          decoration: InputDecoration(
                            hintText: tr(context, 'promo_code_hint'),
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 15,
                            ),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => _applyPromo(cart),
                        child: Text(tr(context, 'apply')),
                      ),
                    ],
                  ),
                ),
                if (_promoInvalid)
                  Padding(
                    padding: const EdgeInsets.only(top: 7, left: 4),
                    child: Text(
                      tr(context, 'promo_invalid'),
                      style: const TextStyle(color: errorColor, fontSize: 12),
                    ),
                  ),
                if (cart.hasPromo) ...[
                  const SizedBox(height: 9),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: successColor.withValues(alpha: .10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 17,
                          color: successColor,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            tr(
                              context,
                              'promo_applied',
                            ).replaceAll('{code}', cart.promoCode ?? ''),
                            style: const TextStyle(
                              color: successColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: cart.clearPromo,
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                          ),
                          child: Text(tr(context, 'remove')),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                _OrderSummaryCard(cart: cart),
                const SizedBox(height: 18),
                HoverLift(
                  hoverScale: 1.015,
                  pressedScale: 0.985,
                  child: FilledButton(
                    onPressed: () => context.push('/checkout'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: Text(tr(context, 'checkout')),
                  ),
                ),
              ],
            ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final CartItem item;
  final CartProvider cart;

  const _CartItemCard({required this.item, required this.cart});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            height: 92,
            child: NetworkImageWithLoader(item.imageUrl, radius: 13),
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
                      child: Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          item.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            height: 1.25,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 28,
                      height: 28,
                      child: IconButton(
                        onPressed: () => cart.removeItem(item.productId),
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                        tooltip: tr(context, 'remove'),
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: palette.faint,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  _formatMoney(item.price),
                  style: const TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    _QuantityControl(item: item, cart: cart),
                    const Spacer(),
                    Text(
                      _formatMoney(item.subtotal),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: palette.muted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantityControl extends StatelessWidget {
  final CartItem item;
  final CartProvider cart;

  const _QuantityControl({required this.item, required this.cart});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      height: 30,
      decoration: BoxDecoration(
        border: Border.all(color: palette.border),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _QuantityBtn(
            icon: Icons.remove_rounded,
            onTap: () => cart.updateQuantity(item.productId, item.quantity - 1),
          ),
          SizedBox(
            width: 26,
            child: Text(
              '${item.quantity}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
          _QuantityBtn(
            icon: Icons.add_rounded,
            onTap: () => cart.updateQuantity(item.productId, item.quantity + 1),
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
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        width: 28,
        height: 28,
        child: Icon(icon, size: 15, color: palette.text),
      ),
    );
  }
}

class _OrderSummaryCard extends StatelessWidget {
  final CartProvider cart;

  const _OrderSummaryCard({required this.cart});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr(context, 'order_summary'),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          _SummaryRow(
            label: tr(context, 'subtotal'),
            value: _formatMoney(cart.total),
          ),
          const SizedBox(height: 12),
          _SummaryRow(
            label: tr(context, 'shipping'),
            value: cart.shipping == 0
                ? tr(context, 'ship_free')
                : _formatMoney(cart.shipping),
            valueColor: cart.shipping == 0 ? successColor : null,
          ),
          if (cart.shipping > 0) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (cart.total / CartProvider.freeShippingThreshold).clamp(
                  0.0,
                  1.0,
                ),
                minHeight: 5,
                backgroundColor: palette.fieldBg,
                valueColor: const AlwaysStoppedAnimation(primaryColor),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              tr(context, 'free_shipping_progress').replaceAll(
                '{amount}',
                '${cart.remainingForFreeShipping.ceil()}',
              ),
              style: TextStyle(color: palette.muted, fontSize: 11),
            ),
          ],
          if (cart.discount > 0) ...[
            const SizedBox(height: 12),
            _SummaryRow(
              label: '${tr(context, 'discount')} (${cart.promoCode})',
              value: '-${_formatMoney(cart.discount)}',
              valueColor: successColor,
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1),
          ),
          _SummaryRow(
            label: tr(context, 'total'),
            value: _formatMoney(cart.grandTotal),
            bold: true,
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: bold ? 14 : 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
              color: bold ? palette.text : palette.muted,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 16 : 13,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
            color: valueColor ?? palette.text,
          ),
        ),
      ],
    );
  }
}

String _formatMoney(double value) {
  final fixed = value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(2);
  return '$fixed MAD';
}

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../auth/auth_provider.dart';

import 'dart:async';

import '../profile/address_store.dart';
import '../profile/wallet_service.dart';
import '../cart/cart_provider.dart';
import '../orders/orders_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _addressCtrl = TextEditingController();
  final TextEditingController _cityCtrl = TextEditingController();
  final WalletService _walletService = WalletService();
  StreamSubscription<WalletData>? _walletSub;
  double _walletBalance = 0;
  bool _useWallet = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(
      text: context.read<AuthProvider>().displayName,
    );
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid != null) {
      _walletSub = _walletService.walletStream(uid).listen((w) {
        if (mounted) setState(() => _walletBalance = w.balance);
      });
    }
    AddressStore.load().then((list) {
      if (!mounted || list.isEmpty) return;
      final a = list.first;
      if (_phoneCtrl.text.isEmpty && a.phone.isNotEmpty) {
        _phoneCtrl.text = a.phone;
      }
      if (_addressCtrl.text.isEmpty && a.line.isNotEmpty) {
        _addressCtrl.text = a.line;
      }
      if (_cityCtrl.text.isEmpty && a.city.isNotEmpty) {
        _cityCtrl.text = a.city;
      }
      if (_nameCtrl.text.isEmpty && a.name.isNotEmpty) {
        _nameCtrl.text = a.name;
      }
    });
  }

  @override
  void dispose() {
    _walletSub?.cancel();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? tr(context, 'required_field') : null;

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    final cart = context.read<CartProvider>();
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    if (user == null || cart.isEmpty) return;

    if (_useWallet && _walletBalance < cart.grandTotal) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(context, 'wallet_insufficient'))),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      final ordersService = OrdersService();
      final orderId = await ordersService.placeOrder(
        userId: user.uid,
        userName: _nameCtrl.text.trim(),
        items: cart.items,
        total: cart.grandTotal,
        address: _addressCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        email: user.email ?? '',
        city: _cityCtrl.text.trim(),
        paymentMethod: _useWallet ? 'Portefeuille AWN' : 'CMI à la livraison',
        promoCode: cart.promoCode ?? '',
        discount: cart.discount,
        shipping: cart.shipping,
      );
      if (_useWallet) {
        final ok = await _walletService.debit(
          user.uid,
          cart.grandTotal,
          'order',
        );
        if (!ok) {
          await ordersService.cancelOrder(orderId);
          throw StateError('wallet');
        }
      }
      await cart.clear();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(tr(context, 'order_success'))));
      context.go('/orders');
    } catch (e) {
      if (!mounted) return;
      final msg = e is StateError && e.message == 'wallet'
          ? tr(context, 'wallet_insufficient')
          : (e is StateError && e.message.startsWith('out_of_stock')
                ? tr(context, 'out_of_stock_error')
                : tr(context, 'order_error'));
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final palette = context.palette;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: palette.text),
          onPressed: () => context.pop(),
        ),
        title: Text(tr(context, 'checkout_title')),
      ),
      body: cart.isEmpty
          ? Center(child: Text(tr(context, 'empty_cart')))
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(defaultPadding),
                children: [
                  Text(
                    tr(context, 'delivery_details'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: defaultPadding / 1.5),
                  TextFormField(
                    controller: _nameCtrl,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: tr(context, 'full_name'),
                    ),
                    validator: _required,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: tr(context, 'phone'),
                    ),
                    validator: _required,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _addressCtrl,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: tr(context, 'address'),
                    ),
                    validator: _required,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _cityCtrl,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(labelText: tr(context, 'city')),
                    validator: _required,
                  ),
                  const SizedBox(height: defaultPadding * 1.5),
                  Text(
                    tr(context, 'payment_method'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: defaultPadding / 1.5),
                  Container(
                    padding: const EdgeInsets.all(defaultPadding),
                    decoration: BoxDecoration(
                      color: palette.card,
                      borderRadius: BorderRadius.circular(defaultBorderRadius),
                      border: Border.all(color: palette.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 64,
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Image.asset(
                            'assets/payments/cmi.png',
                            width: 42,
                            height: 24,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr(context, 'cmi_on_delivery'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                tr(context, 'secure_payment'),
                                style: TextStyle(
                                  color: palette.muted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.verified_rounded,
                          color: successColor,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: defaultPadding,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: palette.card,
                      borderRadius: BorderRadius.circular(defaultBorderRadius),
                      border: Border.all(color: palette.border),
                    ),
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: Icon(
                        Icons.account_balance_wallet_outlined,
                        color: palette.text,
                      ),
                      title: Text(
                        tr(context, 'pay_with_wallet'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13.5,
                        ),
                      ),
                      subtitle: Text(
                        _walletBalance >= cart.grandTotal
                            ? '${_walletBalance.toStringAsFixed(2)} MAD'
                            : tr(context, 'wallet_insufficient').replaceAll(
                                '{amount}',
                                _walletBalance.toStringAsFixed(2),
                              ),
                        style: TextStyle(
                          fontSize: 11.5,
                          color: _walletBalance >= cart.grandTotal
                              ? successColor
                              : palette.muted,
                        ),
                      ),
                      value: _useWallet && _walletBalance >= cart.grandTotal,
                      onChanged: _walletBalance >= cart.grandTotal
                          ? (v) => setState(() => _useWallet = v)
                          : null,
                    ),
                  ),
                  const SizedBox(height: defaultPadding * 1.5),
                  Text(
                    tr(context, 'order_summary'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: defaultPadding / 1.5),
                  Container(
                    padding: const EdgeInsets.all(defaultPadding),
                    decoration: BoxDecoration(
                      color: palette.card,
                      borderRadius: BorderRadius.circular(defaultBorderRadius),
                      border: Border.all(color: palette.border),
                    ),
                    child: Column(
                      children: [
                        for (final item in cart.items)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${item.quantity} × ${item.name}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: palette.text,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${item.subtotal.toStringAsFixed(2)} MAD',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: palette.text,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        Divider(color: palette.border),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              tr(context, 'subtotal'),
                              style: TextStyle(color: palette.muted),
                            ),
                            Text('${cart.total.toStringAsFixed(2)} MAD'),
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
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              tr(context, 'shipping'),
                              style: TextStyle(color: palette.muted),
                            ),
                            Text(
                              cart.shipping == 0
                                  ? tr(context, 'ship_free')
                                  : '${cart.shipping.toStringAsFixed(0)} MAD',
                              style: TextStyle(
                                color: cart.shipping == 0
                                    ? successColor
                                    : palette.text,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              tr(context, 'total'),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${cart.grandTotal.toStringAsFixed(2)} MAD',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: defaultPadding * 1.5),
                  ElevatedButton(
                    onPressed: _submitting ? null : _placeOrder,
                    child: _submitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(tr(context, 'place_order')),
                  ),
                  const SizedBox(height: defaultPadding * 2),
                ],
              ),
            ),
    );
  }
}

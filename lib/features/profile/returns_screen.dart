import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../auth/auth_provider.dart';
import '../orders/order_model.dart';
import '../orders/orders_service.dart';
import 'returns_service.dart';

class ReturnsScreen extends StatefulWidget {
  const ReturnsScreen({super.key});

  @override
  State<ReturnsScreen> createState() => _ReturnsScreenState();
}

class _ReturnsScreenState extends State<ReturnsScreen> {
  final ReturnsService _returnsService = ReturnsService();
  late final Stream<List<Order>> _ordersStream;
  late final Stream<List<ReturnRequest>> _returnsStream;
  final TextEditingController _productCtrl = TextEditingController();
  final TextEditingController _reasonCtrl = TextEditingController();
  String? _orderId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final uid = context.read<AuthProvider>().user?.uid ?? '';
    if (uid.isEmpty) {
      _ordersStream = const Stream.empty();
      _returnsStream = const Stream.empty();
    } else {
      _ordersStream = OrdersService().userOrders(uid);
      _returnsStream = _returnsService.userReturns(uid);
    }
  }

  @override
  void dispose() {
    _productCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    if (user == null || _orderId == null) return;
    if (_productCtrl.text.trim().isEmpty || _reasonCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(context, 'required_field'))),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await _returnsService.submit(
        userId: user.uid,
        userName: auth.displayName,
        orderId: _orderId!,
        productName: _productCtrl.text.trim(),
        reason: _reasonCtrl.text.trim(),
      );
      if (!mounted) return;
      _productCtrl.clear();
      _reasonCtrl.clear();
      setState(() {
        _orderId = null;
        _saving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(context, 'return_submitted'))),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(context, 'return_error'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: palette.text),
          onPressed: () => context.pop(),
        ),
        title: Text(tr(context, 'returns')),
      ),
      body: StreamBuilder<List<Order>>(
        stream: _ordersStream,
        builder: (context, orderSnap) {
          final orders = orderSnap.data ?? [];
          return StreamBuilder<List<ReturnRequest>>(
            stream: _returnsStream,
            builder: (context, returnSnap) {
              final returns = returnSnap.data ?? [];
              return ListView(
                padding: const EdgeInsets.all(defaultPadding),
                children: [
                  Container(
                    padding: const EdgeInsets.all(defaultPadding),
                    decoration: BoxDecoration(
                      color: palette.card,
                      borderRadius:
                          BorderRadius.circular(defaultBorderRadius),
                      border: Border.all(color: palette.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr(context, 'request_return'),
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                        const SizedBox(height: defaultPadding / 1.5),
                        if (orders.isEmpty)
                          Text(
                            tr(context, 'no_orders_for_return'),
                            style: TextStyle(color: palette.muted),
                          )
                        else ...[
                          DropdownButtonFormField<String>(
                            initialValue: _orderId,
                            decoration: InputDecoration(
                                labelText: tr(context, 'return_order')),
                            items: [
                              for (final o in orders)
                                DropdownMenuItem(
                                  value: o.id,
                                  child: Text(
                                    '#${o.id.length > 8 ? o.id.substring(0, 8).toUpperCase() : o.id.toUpperCase()} — ${o.total.toStringAsFixed(0)} MAD',
                                  ),
                                ),
                            ],
                            onChanged: (v) => setState(() {
                              _orderId = v;
                              final order =
                                  orders.where((o) => o.id == v).toList();
                              if (order.isNotEmpty &&
                                  order.first.items.isNotEmpty &&
                                  _productCtrl.text.isEmpty) {
                                _productCtrl.text =
                                    order.first.items.first.name;
                              }
                            }),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _productCtrl,
                            decoration: InputDecoration(
                                labelText: tr(context, 'return_product')),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _reasonCtrl,
                            maxLines: 3,
                            decoration: InputDecoration(
                              labelText: tr(context, 'return_reason'),
                              hintText: tr(context, 'return_reason_hint'),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed:
                                  _saving || _orderId == null ? null : _submit,
                              child: _saving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white),
                                    )
                                  : Text(tr(context, 'submit_return')),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: defaultPadding * 1.5),
                  if (returns.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Text(
                          tr(context, 'no_returns'),
                          style: TextStyle(color: palette.muted),
                        ),
                      ),
                    )
                  else
                    for (final r in returns)
                      Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(defaultPadding),
                        decoration: BoxDecoration(
                          color: palette.card,
                          borderRadius:
                              BorderRadius.circular(defaultBorderRadius),
                          border: Border.all(color: palette.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    r.productName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF59E0B)
                                        .withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    r.status,
                                    style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFFF59E0B),
                                        fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '#${r.orderId.length > 8 ? r.orderId.substring(0, 8).toUpperCase() : r.orderId.toUpperCase()} • ${r.reason}',
                              style: TextStyle(
                                  color: palette.muted, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

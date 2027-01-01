import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../auth/auth_provider.dart';
import 'order_model.dart';
import 'orders_service.dart';

String statusKey(String status) {
  switch (status) {
    case 'en attente':
      return 'status_pending';
    case 'en préparation':
      return 'status_preparing';
    case 'expédiée':
      return 'status_shipped';
    case 'livrée':
      return 'status_delivered';
    case 'annulée':
      return 'status_cancelled';
    default:
      return 'status_pending';
  }
}

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  late final Stream<List<Order>> _stream;

  @override
  void initState() {
    super.initState();
    final uid = context.read<AuthProvider>().user?.uid ?? '';
    _stream = OrdersService().userOrders(uid);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.home_outlined, color: palette.text),
          onPressed: () => context.go('/catalog'),
        ),
        title: Text(tr(context, 'my_orders')),
      ),
      body: StreamBuilder<List<Order>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text(tr(context, 'load_orders_error')));
          }
          final orders = snap.data ?? [];
          if (orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.receipt_long_outlined,
                      size: 56, color: palette.faint),
                  const SizedBox(height: defaultPadding),
                  Text(tr(context, 'no_orders'),
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(defaultPadding),
            itemCount: orders.length,
            separatorBuilder: (_, _) => const SizedBox(height: defaultPadding),
            itemBuilder: (context, i) => _OrderCard(order: orders[i]),
          );
        },
      ),
    );
  }
}


class _OrderCard extends StatelessWidget {
  final Order order;
  const _OrderCard({required this.order});

  static const _statusColors = <String, Color>{
    'en attente': Color(0xFFF59E0B),
    'en préparation': Color(0xFF3B82F6),
    'expédiée': Color(0xFF8B5CF6),
    'livrée': Color(0xFF10B981),
    'annulée': Color(0xFFEF4444),
  };

  String _date(BuildContext context, DateTime? d) {
    if (d == null) return tr(context, 'date_pending');
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final statusColor = _statusColors[order.status] ?? Colors.grey;
    final shortId = order.id.length > 8
        ? order.id.substring(0, 8).toUpperCase()
        : order.id.toUpperCase();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    tr(context, 'order_prefix').replaceAll('{id}', shortId),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    tr(context, statusKey(order.status)),
                    style: TextStyle(
                        color: statusColor, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              _date(context, order.createdAt),
              style: TextStyle(
                fontSize: 12,
                color: palette.muted,
              ),
            ),
            if (order.address.isNotEmpty || order.phone.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                [
                  if (order.address.isNotEmpty)
                    '${order.address}${order.city.isEmpty ? '' : ', ${order.city}'}',
                  if (order.phone.isNotEmpty) order.phone,
                ].join(' • '),
                style: TextStyle(fontSize: 12, color: palette.muted),
              ),
            ],
            if (order.paymentMethod.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                '${tr(context, 'payment_label')}: ${order.paymentMethod}',
                style: TextStyle(fontSize: 12, color: palette.muted),
              ),
            ],
            Divider(height: 20, color: palette.border),
            for (final item in order.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '${item.quantity} × ${item.name}  —  ${item.subtotal.toStringAsFixed(2)} MAD',
                ),
              ),
            if (order.discount > 0) ...[
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '${tr(context, 'discount')} (${order.promoCode}): -${order.discount.toStringAsFixed(2)} MAD',
                    style: const TextStyle(
                        fontSize: 12, color: successColor),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  tr(context, 'total_label').replaceAll(
                      '{amount}', '${order.total.toStringAsFixed(2)} MAD'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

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
  String _filter = 'all';

  static const _filters = [
    'all',
    'en attente',
    'en préparation',
    'expédiée',
    'livrée',
    'annulée',
  ];

  @override
  void initState() {
    super.initState();
    final uid = context.read<AuthProvider>().user?.uid ?? '';
    _stream = OrdersService().userOrders(uid);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final canPop = context.canPop();
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            canPop ? Icons.arrow_back_rounded : Icons.home_outlined,
            color: palette.text,
          ),
          onPressed: () {
            if (canPop) {
              context.pop();
            } else {
              context.go('/catalog');
            }
          },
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
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 56,
                    color: palette.faint,
                  ),
                  const SizedBox(height: defaultPadding),
                  Text(
                    tr(context, 'no_orders'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }
          final visible = _filter == 'all'
              ? orders
              : orders.where((order) => order.status == _filter).toList();
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 58,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: defaultPadding,
                      vertical: 10,
                    ),
                    scrollDirection: Axis.horizontal,
                    itemCount: _filters.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final filter = _filters[index];
                      final count = filter == 'all'
                          ? orders.length
                          : orders
                                .where((order) => order.status == filter)
                                .length;
                      return _OrderFilter(
                        label: filter == 'all'
                            ? tr(context, 'all')
                            : tr(context, statusKey(filter)),
                        count: count,
                        selected: _filter == filter,
                        onTap: () => setState(() => _filter = filter),
                      );
                    },
                  ),
                ),
              ),
              if (visible.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(
                      tr(context, 'no_orders_filter'),
                      style: TextStyle(color: palette.muted),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    defaultPadding,
                    4,
                    defaultPadding,
                    defaultPadding,
                  ),
                  sliver: SliverList.separated(
                    itemCount: visible.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: defaultPadding),
                    itemBuilder: (context, i) => _OrderCard(order: visible[i]),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _OrderFilter extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _OrderFilter({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: selected ? primaryColor : palette.card,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: selected ? primaryColor : palette.border),
          ),
          child: Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : palette.text,
                ),
              ),
              const SizedBox(width: 7),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: .18)
                      : palette.border.withValues(alpha: .45),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : palette.muted,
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

  Future<void> _confirmCancel(BuildContext context, Order order) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(ctx, 'cancel_order')),
        content: Text(tr(ctx, 'cancel_order_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr(ctx, 'cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr(ctx, 'delete_confirm')),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await OrdersService().cancelOrder(order.id);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(tr(context, 'order_cancelled'))));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr(context, 'cancel_order_error'))),
        );
      }
    }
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    tr(context, statusKey(order.status)),
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              _date(context, order.createdAt),
              style: TextStyle(fontSize: 12, color: palette.muted),
            ),
            const SizedBox(height: 10),
            _StatusTimeline(status: order.status),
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
                    style: const TextStyle(fontSize: 12, color: successColor),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                if (order.status == 'en attente')
                  TextButton.icon(
                    onPressed: () => _confirmCancel(context, order),
                    style: TextButton.styleFrom(foregroundColor: errorColor),
                    icon: const Icon(Icons.close_rounded, size: 16),
                    label: Text(tr(context, 'cancel_order')),
                  ),
                const Spacer(),
                Text(
                  tr(context, 'total_label').replaceAll(
                    '{amount}',
                    '${order.total.toStringAsFixed(2)} MAD',
                  ),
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

class _StatusTimeline extends StatelessWidget {
  final String status;
  const _StatusTimeline({required this.status});

  static const _steps = ['en attente', 'en préparation', 'expédiée', 'livrée'];

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    if (status == 'annulée') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: errorColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Icon(Icons.cancel_outlined, size: 15, color: errorColor),
            const SizedBox(width: 6),
            Text(
              tr(context, 'status_cancelled'),
              style: const TextStyle(
                color: errorColor,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }
    final current = _steps.indexOf(status);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr(context, 'order_status_title'),
          style: TextStyle(
            color: palette.muted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (var i = 0; i < _steps.length; i++) ...[
              Expanded(
                child: Column(
                  children: [
                    Row(
                      children: [
                        if (i > 0)
                          Expanded(
                            child: Container(
                              height: 2,
                              color: i <= current
                                  ? successColor
                                  : palette.border,
                            ),
                          ),
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i <= current ? successColor : palette.card,
                            border: Border.all(
                              color: i <= current
                                  ? successColor
                                  : palette.border,
                              width: 1.5,
                            ),
                          ),
                        ),
                        if (i < _steps.length - 1)
                          Expanded(
                            child: Container(
                              height: 2,
                              color: i < current
                                  ? successColor
                                  : palette.border,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tr(context, statusKey(_steps[i])),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 8.5,
                        color: i <= current ? palette.text : palette.faint,
                        fontWeight: i <= current
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

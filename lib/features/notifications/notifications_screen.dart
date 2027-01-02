import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../auth/auth_provider.dart';
import 'notifications_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationsService _service = NotificationsService();
  late final String _uid;
  late final Stream<List<StoreNotification>> _personalStream;
  late final Stream<List<StoreNotification>> _announcementsStream;

  @override
  void initState() {
    super.initState();
    _uid = context.read<AuthProvider>().user?.uid ?? '';
    _personalStream = _service.userNotifications(_uid);
    _announcementsStream = _service.announcements();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: palette.text),
          onPressed: () => context.pop(),
        ),
        title: Text(tr(context, 'notifications')),
        actions: [
          IconButton(
            tooltip: tr(context, 'settings'),
            onPressed: () => context.push('/profile/notifications'),
            icon: Icon(Icons.tune_rounded, color: palette.text),
          ),
        ],
      ),
      body: StreamBuilder<List<StoreNotification>>(
        stream: _personalStream,
        builder: (context, personalSnap) {
          final personal = personalSnap.data ?? [];
          return StreamBuilder<List<StoreNotification>>(
            stream: _announcementsStream,
            builder: (context, announcementSnap) {
              final announcements = announcementSnap.data ?? [];
              if (personalSnap.connectionState == ConnectionState.waiting &&
                  announcementSnap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (personal.isEmpty && announcements.isEmpty) {
                return _EmptyNotifications(palette: palette);
              }
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  if (personal.isNotEmpty) ...[
                    _SectionHeader(
                      title: tr(context, 'notification_activity'),
                      action: personal.any((item) => !item.read)
                          ? tr(context, 'mark_all_read')
                          : null,
                      onAction: () => _service.markAllRead(_uid, personal),
                    ),
                    for (final item in personal)
                      _NotificationTile(
                        item: item,
                        onTap: () {
                          if (!item.read) _service.markRead(_uid, item.id);
                          if (item.orderId.isNotEmpty) context.go('/orders');
                        },
                      ),
                  ],
                  if (announcements.isNotEmpty) ...[
                    _SectionHeader(title: tr(context, 'notification_news')),
                    for (final item in announcements)
                      _NotificationTile(item: item),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const _SectionHeader({required this.title, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 18, 2, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
          if (action != null)
            TextButton(onPressed: onAction, child: Text(action!)),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final StoreNotification item;
  final VoidCallback? onTap;

  const _NotificationTile({required this.item, this.onTap});

  IconData _icon() {
    switch (item.type) {
      case 'order':
        return Icons.local_shipping_outlined;
      case 'discount':
        return Icons.local_offer_outlined;
      case 'store':
        return Icons.storefront_outlined;
      case 'payment':
        return Icons.account_balance_wallet_outlined;
      case 'location':
        return Icons.location_on_outlined;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  String _date(BuildContext context) {
    final date = item.createdAt;
    if (date == null) return tr(context, 'date_pending');
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)} · ${two(date.hour)}:${two(date.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: item.read ? Colors.transparent : primaryColor.withValues(alpha: .05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: item.read ? palette.border : primaryColor.withValues(alpha: .16),
        ),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: primaryColor.withValues(alpha: .10),
            shape: BoxShape.circle,
          ),
          child: Icon(_icon(), color: primaryColor, size: 21),
        ),
        title: Text(
          item.title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: item.read ? FontWeight.w500 : FontWeight.w700,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.body,
                style: TextStyle(fontSize: 12, height: 1.4, color: palette.muted),
              ),
              const SizedBox(height: 5),
              Text(
                _date(context),
                style: TextStyle(fontSize: 10, color: palette.faint),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyNotifications extends StatelessWidget {
  final AppPalette palette;
  const _EmptyNotifications({required this.palette});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: .08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                size: 40,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              tr(context, 'no_notifications'),
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              tr(context, 'notifications_empty_desc'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, height: 1.5, color: palette.muted),
            ),
          ],
        ),
      ),
    );
  }
}

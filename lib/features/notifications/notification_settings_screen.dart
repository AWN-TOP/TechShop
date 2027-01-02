import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../../core/settings_provider.dart';
import 'push_notification_service.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final palette = context.palette;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: palette.text),
          onPressed: () => context.pop(),
        ),
        title: Text(tr(context, 'notifications')),
        actions: [
          TextButton(
            onPressed: settings.resetNotificationPreferences,
            child: Text(tr(context, 'reset')),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: defaultPadding,
          vertical: 8,
        ),
        children: [
          _NotificationSwitch(
            title: tr(context, 'allow_notifications'),
            value: settings.notificationsEnabled,
            onChanged: settings.setNotificationsEnabled,
            emphasized: true,
          ),
          const Divider(height: 24),
          for (final category in SettingsProvider.notificationCategories) ...[
            _NotificationSwitch(
              title: tr(context, 'notify_$category'),
              subtitle: tr(context, 'notify_${category}_desc'),
              value: settings.notificationsEnabled &&
                  settings.notificationCategoryEnabled(category),
              onChanged: settings.notificationsEnabled
                  ? (value) =>
                      settings.setNotificationCategory(category, value)
                  : null,
            ),
            const Divider(height: 20),
          ],
          const SizedBox(height: 12),
          Text(
            tr(context, 'notifications_permission_hint'),
            style: TextStyle(fontSize: 11.5, height: 1.5, color: palette.muted),
          ),
          if (!kIsWeb) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => context
                  .read<PushNotificationService>()
                  .requestPermissions(),
              icon: const Icon(Icons.notifications_active_outlined, size: 19),
              label: Text(tr(context, 'allow_notifications')),
            ),
          ],
        ],
      ),
    );
  }
}

class _NotificationSwitch extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool emphasized;

  const _NotificationSwitch({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.emphasized = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: emphasized ? 15 : 14,
                    fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 5),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.4,
                      color: palette.muted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

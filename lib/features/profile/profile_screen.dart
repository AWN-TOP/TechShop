import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../../shared/widgets/settings_sheet.dart';
import '../auth/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editName(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final ctrl = TextEditingController(text: auth.displayName);
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(ctx, 'edit_name_title')),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(labelText: tr(ctx, 'full_name')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr(ctx, 'cancel')),
          ),
          FilledButton(
            onPressed: () async {
              if (ctrl.text.trim().isEmpty) return;
              await auth.updateName(ctrl.text);
              if (ctx.mounted) Navigator.pop(ctx, true);
            },
            child: Text(tr(ctx, 'save')),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(context, 'profile_updated'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final palette = context.palette;
    final name = auth.displayName;
    final initial = name.isEmpty ? '?' : name[0].toUpperCase();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.home_outlined, color: palette.text),
          onPressed: () => context.go('/catalog'),
        ),
        title: Text(tr(context, 'my_profile')),
        actions: [
          IconButton(
            onPressed: () => showSettingsSheet(context),
            icon: Icon(Icons.settings_outlined, color: palette.text),
            tooltip: tr(context, 'settings'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(defaultPadding * 1.5),
        children: [
          Center(
            child: CircleAvatar(
              radius: 44,
              backgroundColor: primaryColor.withValues(alpha: 0.15),
              child: Text(
                initial,
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
            ),
          ),
          const SizedBox(height: defaultPadding),
          Center(
            child: Text(
              name,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              auth.user?.email ?? '',
              style: TextStyle(color: palette.muted),
            ),
          ),
          const SizedBox(height: defaultPadding / 2),
          Center(
            child: Chip(
              avatar: Icon(
                auth.isAdmin ? Icons.admin_panel_settings : Icons.person,
                size: 18,
              ),
              label: Text(tr(
                  context, auth.isAdmin ? 'role_admin' : 'role_client')),
            ),
          ),
          const SizedBox(height: defaultPadding * 2),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: Text(tr(context, 'edit_name')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _editName(context),
                ),
                Divider(height: 1, color: palette.border),
                ListTile(
                  leading: Icon(Icons.settings_outlined, color: palette.text),
                  title: Text(tr(context, 'settings')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showSettingsSheet(context),
                ),
                Divider(height: 1, color: palette.border),
                ListTile(
                  leading: const Icon(Icons.logout, color: errorColor),
                  title: Text(tr(context, 'logout'),
                      style: const TextStyle(color: errorColor)),
                  onTap: () async {
                    await auth.signOut();
                    if (context.mounted) context.go('/login');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

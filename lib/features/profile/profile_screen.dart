import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../../core/settings_provider.dart';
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
    final settings = context.watch<SettingsProvider>();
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
          const SizedBox(height: defaultPadding * 1.5),
          _SectionTitle(tr(context, 'profile_account')),
          Card(
            child: Column(
              children: [
                _ProfileTile(
                  icon: Icons.receipt_long_outlined,
                  label: tr(context, 'my_orders'),
                  onTap: () => context.push('/orders'),
                ),
                Divider(height: 1, color: palette.border),
                _ProfileTile(
                  icon: Icons.favorite_border_rounded,
                  label: tr(context, 'favorites'),
                  onTap: () => context.push('/wishlist'),
                ),
                Divider(height: 1, color: palette.border),
                _ProfileTile(
                  icon: Icons.credit_card_outlined,
                  label: tr(context, 'payment_methods'),
                  onTap: () => context.push('/profile/payment'),
                ),
                Divider(height: 1, color: palette.border),
                _ProfileTile(
                  icon: Icons.account_balance_wallet_outlined,
                  label: tr(context, 'wallet'),
                  onTap: () => context.push('/profile/wallet'),
                ),
                Divider(height: 1, color: palette.border),
                _ProfileTile(
                  icon: Icons.location_on_outlined,
                  label: tr(context, 'addresses'),
                  onTap: () => context.push('/profile/addresses'),
                ),
                Divider(height: 1, color: palette.border),
                _ProfileTile(
                  icon: Icons.assignment_return_outlined,
                  label: tr(context, 'returns'),
                  onTap: () => context.push('/profile/returns'),
                ),
              ],
            ),
          ),
          const SizedBox(height: defaultPadding * 1.5),
          _SectionTitle(tr(context, 'profile_preferences')),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(Icons.notifications_active_outlined,
                      color: palette.text),
                  title: Text(
                    tr(context, 'notifications'),
                    style: const TextStyle(
                        fontWeight: FontWeight.w500, fontSize: 14),
                  ),
                  subtitle: Text(
                    tr(context, 'notifications_desc'),
                    style: TextStyle(fontSize: 11.5, color: palette.muted),
                  ),
                  value: settings.notificationsEnabled,
                  onChanged: settings.setNotificationsEnabled,
                ),
                Divider(height: 1, color: palette.border),
                _ProfileTile(
                  icon: Icons.tune_rounded,
                  label: tr(context, 'preferences'),
                  onTap: () => context.push('/profile/preferences'),
                ),
                Divider(height: 1, color: palette.border),
                _ProfileTile(
                  icon: Icons.translate_rounded,
                  label: tr(context, 'language'),
                  onTap: () => context.push('/profile/language'),
                ),
                Divider(height: 1, color: palette.border),
                _ProfileTile(
                  icon: Icons.my_location_rounded,
                  label: tr(context, 'location'),
                  onTap: () => context.push('/profile/location'),
                ),
              ],
            ),
          ),
          const SizedBox(height: defaultPadding * 1.5),
          _SectionTitle(tr(context, 'profile_help')),
          Card(
            child: Column(
              children: [
                _ProfileTile(
                  icon: Icons.help_outline_rounded,
                  label: tr(context, 'get_help'),
                  onTap: () => context.push('/profile/help'),
                ),
                Divider(height: 1, color: palette.border),
                _ProfileTile(
                  icon: Icons.quiz_outlined,
                  label: tr(context, 'faq'),
                  onTap: () => context.push('/profile/faq'),
                ),
                Divider(height: 1, color: palette.border),
                _ProfileTile(
                  icon: Icons.slideshow_outlined,
                  label: tr(context, 'onb_title'),
                  onTap: () => context.push('/onboarding'),
                ),
                Divider(height: 1, color: palette.border),
                _ProfileTile(
                  icon: Icons.edit_outlined,
                  label: tr(context, 'edit_name'),
                  onTap: () => _editName(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: defaultPadding * 1.5),
          Card(
            child: ListTile(
              leading: const Icon(Icons.logout, color: errorColor),
              title: Text(tr(context, 'logout'),
                  style: const TextStyle(
                      color: errorColor, fontWeight: FontWeight.w600)),
              onTap: () async {
                await auth.signOut();
                if (context.mounted) context.go('/login');
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String label;
  const _SectionTitle(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
          left: 4, bottom: defaultPadding / 2),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
          color: context.palette.muted,
        ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ProfileTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ListTile(
      leading: Icon(icon, color: palette.text, size: 22),
      title: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
      ),
      trailing: Icon(Icons.chevron_right, color: palette.faint),
      onTap: onTap,
    );
  }
}

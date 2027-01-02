import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../../core/settings_provider.dart';
import '../../shared/widgets/press_scale.dart';
import '../auth/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editName(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final newName = await showDialog<String>(
      context: context,
      builder: (_) => _EditNameDialog(initialName: auth.displayName),
    );
    if (newName == null || !context.mounted) return;
    await auth.updateName(newName);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(tr(context, 'profile_updated'))));
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(ctx, 'logout')),
        content: Text(tr(ctx, 'logout_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr(ctx, 'cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr(ctx, 'logout')),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<AuthProvider>().signOut();
    if (context.mounted) context.go('/login');
  }

  String _emailErrorKey(Object error) {
    if (error is FirebaseAuthException) {
      if (error.code == 'too-many-requests') return 'too_many_requests';
      if (error.code == 'unauthorized-domain') return 'auth_domain_error';
      if (error.code == 'network-request-failed') return 'network_error';
    }
    return 'verification_error';
  }

  Future<void> _sendVerification(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    try {
      await auth.sendVerificationEmail();
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(tr(context, 'verification_sent'))));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(context, _emailErrorKey(error)))),
      );
    }
  }

  Future<void> _reloadVerification(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    try {
      await auth.reloadUser();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              context,
              auth.emailVerified ? 'email_verified' : 'email_not_verified',
            ),
          ),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(tr(context, 'network_error'))));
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
          icon: Icon(Icons.arrow_back_rounded, color: palette.text),
          onPressed: () => context.go('/catalog'),
        ),
        title: Text(tr(context, 'my_profile')),
        actions: [
          TextButton(
            onPressed: () => _editName(context),
            child: Text(tr(context, 'edit')),
          ),
          IconButton(
            onPressed: () => _confirmSignOut(context),
            icon: const Icon(Icons.logout_rounded, color: errorColor, size: 21),
            tooltip: tr(context, 'logout'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
        children: [
          HoverLift(
            child: ListTile(
              onTap: () => context.push('/profile/info'),
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
              leading: CircleAvatar(
                radius: 30,
                backgroundColor: primaryColor.withValues(alpha: 0.12),
                foregroundImage: auth.user?.photoURL == null
                    ? null
                    : NetworkImage(auth.user!.photoURL!),
                child: Text(
                  initial,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: primaryColor,
                  ),
                ),
              ),
              title: Row(
                children: [
                  Flexible(
                    child: Text(
                      '${tr(context, 'profile_hi')}, $name',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (auth.isAdmin) ...[
                    const SizedBox(width: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: .10),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        tr(context, 'role_admin'),
                        style: const TextStyle(
                          fontSize: 8.5,
                          color: primaryColor,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  auth.user?.email ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: palette.muted),
                ),
              ),
              trailing: Icon(Icons.chevron_right_rounded, color: palette.faint),
            ),
          ),
          if (!auth.emailVerified)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: warningColor.withValues(alpha: .08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: warningColor.withValues(alpha: .20)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.mark_email_unread_outlined,
                        size: 18,
                        color: warningColor,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          tr(context, 'email_not_verified'),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _reloadVerification(context),
                        tooltip: tr(context, 'refresh_status'),
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                      ),
                    ],
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: () => _sendVerification(context),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.send_outlined, size: 15),
                      label: Text(tr(context, 'verify_email')),
                    ),
                  ),
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  const Icon(
                    Icons.verified_rounded,
                    size: 15,
                    color: successColor,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    tr(context, 'email_verified'),
                    style: const TextStyle(fontSize: 11, color: successColor),
                  ),
                ],
              ),
            ),
          _SectionTitle(tr(context, 'profile_account')),
          _ProfileTile(
            icon: Icons.receipt_long_outlined,
            label: tr(context, 'my_orders'),
            onTap: () => context.push('/orders'),
          ),
          _ProfileTile(
            icon: Icons.assignment_return_outlined,
            label: tr(context, 'returns'),
            onTap: () => context.push('/profile/returns'),
          ),
          _ProfileTile(
            icon: Icons.favorite_border_rounded,
            label: tr(context, 'favorites'),
            onTap: () => context.push('/wishlist'),
          ),
          _ProfileTile(
            icon: Icons.location_on_outlined,
            label: tr(context, 'addresses'),
            onTap: () => context.push('/profile/addresses'),
          ),
          _ProfileTile(
            icon: Icons.credit_card_outlined,
            label: tr(context, 'payment_methods'),
            onTap: () => context.push('/profile/payment'),
          ),
          _ProfileTile(
            icon: Icons.account_balance_wallet_outlined,
            label: tr(context, 'wallet'),
            onTap: () => context.push('/profile/wallet'),
          ),
          const SizedBox(height: 18),
          _SectionTitle(tr(context, 'profile_personalization')),
          _ProfileTile(
            icon: Icons.notifications_none_rounded,
            label: tr(context, 'notifications'),
            trailingText: tr(
              context,
              settings.notificationsEnabled ? 'enabled' : 'disabled',
            ),
            onTap: () => context.push('/profile/notifications'),
          ),
          _ProfileTile(
            icon: Icons.tune_rounded,
            label: tr(context, 'preferences'),
            onTap: () => context.push('/profile/preferences'),
          ),
          const SizedBox(height: 18),
          _SectionTitle(tr(context, 'settings')),
          _ProfileTile(
            icon: Icons.translate_rounded,
            label: tr(context, 'language'),
            trailingText: settings.locale.languageCode.toUpperCase(),
            onTap: () => context.push('/profile/language'),
          ),
          _ProfileTile(
            icon: Icons.my_location_rounded,
            label: tr(context, 'location'),
            onTap: () => context.push('/profile/location'),
          ),
          const SizedBox(height: 18),
          _SectionTitle(tr(context, 'profile_help')),
          _ProfileTile(
            icon: Icons.help_outline_rounded,
            label: tr(context, 'get_help'),
            onTap: () => context.push('/profile/help'),
          ),
          _ProfileTile(
            icon: Icons.quiz_outlined,
            label: tr(context, 'faq'),
            onTap: () => context.push('/profile/faq'),
          ),
          _ProfileTile(
            icon: Icons.slideshow_outlined,
            label: tr(context, 'onb_title'),
            onTap: () => context.push('/onboarding'),
            showDivider: false,
          ),
          const SizedBox(height: 8),
          ListTile(
            onTap: () => _confirmSignOut(context),
            contentPadding: const EdgeInsets.symmetric(horizontal: 2),
            minLeadingWidth: 26,
            leading: const Icon(
              Icons.logout_rounded,
              color: errorColor,
              size: 22,
            ),
            title: Text(
              tr(context, 'logout'),
              style: const TextStyle(
                color: errorColor,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditNameDialog extends StatefulWidget {
  final String initialName;

  const _EditNameDialog({required this.initialName});

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(tr(context, 'edit_name_title')),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(labelText: tr(context, 'full_name')),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(tr(context, 'cancel')),
        ),
        FilledButton(
          onPressed: () {
            final name = _controller.text.trim();
            if (name.isNotEmpty) Navigator.pop(context, name);
          },
          child: Text(tr(context, 'save')),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String label;
  const _SectionTitle(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 7),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: context.palette.muted,
        ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? trailingText;
  final VoidCallback onTap;
  final bool showDivider;

  const _ProfileTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailingText,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return HoverLift(
      child: Column(
        children: [
          ListTile(
            onTap: onTap,
            dense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 2,
              vertical: 2,
            ),
            minLeadingWidth: 26,
            leading: Icon(icon, color: palette.text, size: 22),
            title: Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (trailingText != null)
                  Text(
                    trailingText!,
                    style: TextStyle(fontSize: 11, color: palette.muted),
                  ),
                const SizedBox(width: 5),
                Icon(
                  Icons.chevron_right_rounded,
                  color: palette.faint,
                  size: 20,
                ),
              ],
            ),
          ),
          if (showDivider) Divider(height: 1, color: palette.border),
        ],
      ),
    );
  }
}

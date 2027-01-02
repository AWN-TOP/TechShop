import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../auth/auth_provider.dart';

const _genderKeys = ['male', 'female'];

class ProfileInfoScreen extends StatelessWidget {
  const ProfileInfoScreen({super.key});

  Future<void> _editProfile(BuildContext context) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.palette.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _EditProfileSheet(),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(tr(context, 'profile_updated'))));
    }
  }

  Future<void> _changePassword(BuildContext context) async {
    final result = await showDialog<_PasswordChange>(
      context: context,
      builder: (_) => const _ChangePasswordDialog(),
    );
    if (result == null || !context.mounted) return;
    try {
      await context.read<AuthProvider>().changePassword(
        currentPassword: result.current,
        newPassword: result.updated,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(tr(context, 'password_updated'))));
    } on FirebaseAuthException catch (error) {
      if (!context.mounted) return;
      final wrong =
          error.code == 'wrong-password' ||
          error.code == 'invalid-credential' ||
          error.code == 'invalid-login-credentials';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(context, wrong ? 'password_incorrect' : 'password_change_error'),
          ),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(context, 'password_change_error'))),
      );
    }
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
    final palette = context.palette;
    final name = auth.displayName;
    final email = auth.user?.email ?? '';
    final initial = name.isEmpty ? '?' : name[0].toUpperCase();
    final unknown = tr(context, 'not_set');
    final birth = _displayDate(auth.dateOfBirth);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: palette.text),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/profile');
            }
          },
        ),
        title: Text(tr(context, 'my_profile')),
        actions: [
          TextButton(
            onPressed: () => _editProfile(context),
            child: Text(
              tr(context, 'edit'),
              style: const TextStyle(color: primaryColor),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 120),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 26),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: primaryColor.withValues(alpha: .14),
                  foregroundImage: auth.user?.photoURL == null
                      ? null
                      : NetworkImage(auth.user!.photoURL!),
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                      color: primaryColor,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12.5, color: palette.muted),
                      ),
                      if (auth.isAdmin) ...[
                        const SizedBox(height: 6),
                        Text(
                          tr(context, 'role_admin'),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: primaryColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (!auth.emailVerified)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                decoration: BoxDecoration(
                  color: warningColor.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: warningColor.withValues(alpha: .22),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.mark_email_unread_outlined,
                      size: 19,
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
                      icon: const Icon(Icons.refresh_rounded, size: 19),
                    ),
                    TextButton(
                      onPressed: () => _sendVerification(context),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      child: Text(tr(context, 'verify_email')),
                    ),
                  ],
                ),
              ),
            ),
          _ProfileDetailRow(
            label: tr(context, 'full_name'),
            value: name,
            onTap: () => _editProfile(context),
          ),
          _ProfileDetailRow(
            label: tr(context, 'date_of_birth'),
            value: birth.isEmpty ? unknown : birth,
            mutedValue: birth.isEmpty,
            onTap: () => _editProfile(context),
          ),
          _ProfileDetailRow(
            label: tr(context, 'phone_number'),
            value: auth.phone.isEmpty ? unknown : auth.phone,
            mutedValue: auth.phone.isEmpty,
            onTap: () => _editProfile(context),
          ),
          _ProfileDetailRow(
            label: tr(context, 'gender'),
            value: auth.gender.isEmpty ? unknown : tr(context, auth.gender),
            mutedValue: auth.gender.isEmpty,
            onTap: () => _editProfile(context),
          ),
          _ProfileDetailRow(label: tr(context, 'email'), value: email),
          _ProfileDetailRow(
            label: tr(context, 'password'),
            value: tr(context, 'change_password'),
            valueColor: primaryColor,
            onTap: () => _changePassword(context),
            showDivider: false,
          ),
        ],
      ),
    );
  }
}

String _displayDate(String iso) {
  final date = DateTime.tryParse(iso);
  if (date == null) return '';
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

String _isoDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

class _ProfileDetailRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback? onTap;
  final Color? valueColor;
  final bool mutedValue;
  final bool showDivider;

  const _ProfileDetailRow({
    required this.label,
    required this.value,
    this.onTap,
    this.valueColor,
    this.mutedValue = false,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 21),
            child: Row(
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 13.5, color: palette.text),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color:
                          valueColor ??
                          (mutedValue ? palette.muted : palette.text),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(height: 1, indent: 20, endIndent: 20, color: palette.border),
      ],
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet();

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  DateTime? _birthDate;
  String _gender = '';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    _nameController = TextEditingController(text: auth.displayName);
    _phoneController = TextEditingController(text: auth.phone);
    _birthDate = DateTime.tryParse(auth.dateOfBirth);
    _gender = _genderKeys.contains(auth.gender) ? auth.gender : '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 25, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null && mounted) setState(() => _birthDate = picked);
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty || !_genderKeys.contains(_gender)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(tr(context, 'required_field'))));
      return;
    }
    setState(() => _saving = true);
    try {
      await context.read<AuthProvider>().updateProfile(
        name: name,
        phone: _phoneController.text.trim(),
        dateOfBirth: _birthDate == null ? '' : _isoDate(_birthDate!),
        gender: _gender,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(tr(context, 'save_error'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 6, 20, bottomInset + 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    tr(context, 'edit_profile'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close_rounded, color: palette.muted),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameController,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: tr(context, 'full_name'),
                prefixIcon: const Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: tr(context, 'phone_number'),
                prefixIcon: const Icon(Icons.phone_outlined),
              ),
            ),
            const SizedBox(height: 14),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: _pickDate,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: tr(context, 'date_of_birth'),
                  prefixIcon: const Icon(Icons.cake_outlined),
                  suffixIcon: _birthDate == null
                      ? const Icon(Icons.calendar_month_outlined)
                      : IconButton(
                          tooltip: tr(context, 'remove'),
                          onPressed: () => setState(() => _birthDate = null),
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
                child: Text(
                  _birthDate == null
                      ? tr(context, 'not_set')
                      : _isoDisplay(_birthDate!),
                  style: TextStyle(
                    fontSize: 14,
                    color: _birthDate == null ? palette.muted : palette.text,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _gender.isEmpty ? null : _gender,
              hint: Text(tr(context, 'gender')),
              decoration: InputDecoration(
                labelText: tr(context, 'gender'),
                prefixIcon: const Icon(Icons.wc_outlined),
              ),
              items: [
                for (final key in _genderKeys)
                  DropdownMenuItem(value: key, child: Text(tr(context, key))),
              ],
              onChanged: (value) => setState(() => _gender = value ?? ''),
            ),
            const SizedBox(height: 22),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(tr(context, 'save')),
            ),
          ],
        ),
      ),
    );
  }
}

String _isoDisplay(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

class _PasswordChange {
  final String current;
  final String updated;

  const _PasswordChange(this.current, this.updated);
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    final current = _currentController.text;
    final updated = _newController.text;
    final confirm = _confirmController.text;
    if (current.isEmpty || updated.isEmpty || confirm.isEmpty) {
      setState(() => _error = tr(context, 'required_field'));
      return;
    }
    if (updated.length < 6) {
      setState(() => _error = tr(context, 'password_min'));
      return;
    }
    if (updated != confirm) {
      setState(() => _error = tr(context, 'password_mismatch'));
      return;
    }
    Navigator.pop(context, _PasswordChange(current, updated));
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AlertDialog(
      title: Text(tr(context, 'change_password')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _currentController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: tr(context, 'current_password'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _newController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: tr(context, 'new_password'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _confirmController,
              obscureText: true,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: tr(context, 'confirm_password'),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(fontSize: 12, color: errorColor),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          style: TextButton.styleFrom(foregroundColor: palette.muted),
          child: Text(tr(context, 'cancel')),
        ),
        FilledButton(onPressed: _submit, child: Text(tr(context, 'save'))),
      ],
    );
  }
}

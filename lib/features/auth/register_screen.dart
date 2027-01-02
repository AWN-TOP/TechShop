import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import 'auth_provider.dart';
import 'google_sign_in_button.dart';

const _signupGenderKeys = ['male', 'female'];

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _birthDateCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  DateTime? _birthDate;
  String _gender = '';
  bool _loading = false;
  bool _obscure = true;
  String? _errorKey;

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _birthDate = picked;
      _birthDateCtrl.text = _formatDate(picked);
    });
  }

  Future<void> _submit() async {
    TextInput.finishAutofillContext();
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _errorKey = null;
    });
    try {
      await context.read<AuthProvider>().signUp(
        name: _nameCtrl.text,
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
        phone: _phoneCtrl.text,
        dateOfBirth: _isoDate(_birthDate!),
        gender: _gender,
      );
    } catch (e) {
      setState(() => _errorKey = _friendlyKey(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _friendlyKey(Object e) {
    final msg = e.toString();
    if (msg.contains('email-already-in-use')) return 'email_in_use';
    if (msg.contains('weak-password')) return 'weak_password';
    if (msg.contains('invalid-email')) return 'invalid_email';
    if (msg.contains('network')) return 'network_error';
    return 'signup_error';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _birthDateCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: palette.text),
          onPressed: () => context.go('/login'),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(defaultPadding),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: AutofillGroup(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        tr(context, 'create_account'),
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: defaultPadding / 2),
                      Text(
                        tr(context, 'tagline'),
                        style: TextStyle(color: palette.muted),
                      ),
                      const SizedBox(height: defaultPadding * 1.5),
                      TextFormField(
                        controller: _nameCtrl,
                        autofocus: true,
                        autofillHints: const [AutofillHints.name],
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          hintText: tr(context, 'full_name'),
                          prefixIcon: const Icon(Icons.person_outline),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? tr(context, 'name_required')
                            : null,
                      ),
                      const SizedBox(height: defaultPadding),
                      TextFormField(
                        controller: _birthDateCtrl,
                        readOnly: true,
                        onTap: _pickBirthDate,
                        decoration: InputDecoration(
                          hintText: tr(context, 'date_of_birth'),
                          prefixIcon: const Icon(Icons.cake_outlined),
                          suffixIcon: const Icon(Icons.calendar_month_outlined),
                        ),
                        validator: (_) => _birthDate == null
                            ? tr(context, 'required_field')
                            : null,
                      ),
                      const SizedBox(height: defaultPadding),
                      TextFormField(
                        controller: _phoneCtrl,
                        autofillHints: const [AutofillHints.telephoneNumber],
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          hintText: tr(context, 'phone_number'),
                          prefixIcon: const Icon(Icons.phone_outlined),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? tr(context, 'required_field')
                            : null,
                      ),
                      const SizedBox(height: defaultPadding),
                      DropdownButtonFormField<String>(
                        initialValue: _gender.isEmpty ? null : _gender,
                        hint: Text(tr(context, 'gender')),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.wc_outlined),
                        ),
                        items: [
                          for (final key in _signupGenderKeys)
                            DropdownMenuItem(
                              value: key,
                              child: Text(tr(context, key)),
                            ),
                        ],
                        onChanged: (value) =>
                            setState(() => _gender = value ?? ''),
                        validator: (value) => value == null
                            ? tr(context, 'required_field')
                            : null,
                      ),
                      const SizedBox(height: defaultPadding),
                      TextFormField(
                        controller: _emailCtrl,
                        autofillHints: const [AutofillHints.email],
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: tr(context, 'email'),
                          prefixIcon: const Icon(Icons.email_outlined),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return tr(context, 'email_required');
                          }
                          if (!v.contains('@')) {
                            return tr(context, 'email_invalid');
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: defaultPadding),
                      TextFormField(
                        controller: _passwordCtrl,
                        autofillHints: const [AutofillHints.newPassword],
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        obscureText: _obscure,
                        decoration: InputDecoration(
                          hintText: tr(context, 'password'),
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.length < 6) {
                            return tr(context, 'password_min');
                          }
                          return null;
                        },
                      ),
                      if (_errorKey != null) ...[
                        const SizedBox(height: defaultPadding),
                        Text(
                          tr(context, _errorKey!),
                          style: const TextStyle(color: errorColor),
                        ),
                      ],
                      const SizedBox(height: defaultPadding * 1.5),
                      ElevatedButton(
                        onPressed: _loading ? null : _submit,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: _loading
                              ? const SizedBox(
                                  key: ValueKey('loading'),
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  tr(context, 'signup'),
                                  key: const ValueKey('label'),
                                ),
                        ),
                      ),
                      const SizedBox(height: defaultPadding),
                      Row(
                        children: [
                          Expanded(child: Divider(color: palette.border)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              tr(context, 'or'),
                              style: TextStyle(
                                fontSize: 12,
                                color: palette.muted,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: palette.border)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const GoogleSignInButton(),
                      const SizedBox(height: defaultPadding),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            tr(context, 'have_account'),
                            style: TextStyle(color: palette.muted),
                          ),
                          TextButton(
                            onPressed: () => context.go('/login'),
                            child: Text(tr(context, 'login')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

String _isoDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

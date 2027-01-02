import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../../shared/widgets/awn_logo.dart';
import 'auth_provider.dart';
import 'google_sign_in_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  String? _errorKey;

  Future<void> _submit() async {
    TextInput.finishAutofillContext();
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _errorKey = null;
    });
    try {
      await context.read<AuthProvider>().signIn(
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
      );
    } catch (e) {
      setState(() => _errorKey = _friendlyKey(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _errorKey = 'email_invalid');
      return;
    }
    try {
      await context.read<AuthProvider>().sendPasswordReset(email);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(tr(context, 'reset_email_sent'))));
    } catch (error) {
      if (!mounted) return;
      var key = 'reset_email_error';
      if (error is FirebaseAuthException) {
        if (error.code == 'too-many-requests') key = 'too_many_requests';
        if (error.code == 'unauthorized-domain') key = 'auth_domain_error';
        if (error.code == 'network-request-failed') key = 'network_error';
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(tr(context, key))));
    }
  }

  String _friendlyKey(Object e) {
    final msg = e.toString();
    if (msg.contains('invalid-credential') || msg.contains('wrong-password')) {
      return 'invalid_credentials';
    }
    if (msg.contains('user-not-found')) return 'user_not_found';
    if (msg.contains('too-many-requests')) return 'too_many_requests';
    if (msg.contains('network')) return 'network_error';
    return 'login_error';
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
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
                      const SizedBox(height: defaultPadding * 2),
                      const Center(child: AwnLogo(size: 56)),
                      const SizedBox(height: defaultPadding / 2),
                      Text(
                        tr(context, 'tagline'),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: palette.muted),
                      ),
                      const SizedBox(height: defaultPadding * 2),
                      TextFormField(
                        controller: _emailCtrl,
                        autofocus: true,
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
                        autofillHints: const [AutofillHints.password],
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
                          if (v == null || v.isEmpty) {
                            return tr(context, 'password_required');
                          }
                          return null;
                        },
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(
                          onPressed: _loading ? null : _resetPassword,
                          child: Text(tr(context, 'forgot_password')),
                        ),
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
                                  tr(context, 'login'),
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
                            tr(context, 'no_account'),
                            style: TextStyle(color: palette.muted),
                          ),
                          TextButton(
                            onPressed: () => context.go('/register'),
                            child: Text(tr(context, 'create_account')),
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

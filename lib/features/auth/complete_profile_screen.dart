import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import 'auth_provider.dart';

const _genderKeys = ['male', 'female'];

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _birthDateCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  DateTime? _birthDate;
  String _gender = '';
  bool _loading = false;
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
      await context.read<AuthProvider>().completeGoogleProfile(
        name: _nameCtrl.text,
        phone: _phoneCtrl.text,
        dateOfBirth: _isoDate(_birthDate!),
        gender: _gender,
      );
    } catch (_) {
      if (mounted) setState(() => _errorKey = 'profile_save_error');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _birthDateCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final auth = context.watch<AuthProvider>();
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
                      Text(
                        tr(context, 'complete_profile'),
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: defaultPadding / 2),
                      Text(
                        tr(context, 'complete_profile_subtitle'),
                        style: TextStyle(color: palette.muted),
                      ),
                      if (auth.user?.email case final email?) ...[
                        const SizedBox(height: defaultPadding),
                        Text(
                          email,
                          style: TextStyle(
                            color: palette.text,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: defaultPadding * 1.5),
                      TextFormField(
                        controller: _nameCtrl,
                        autofillHints: const [AutofillHints.name],
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          hintText: tr(context, 'full_name'),
                          prefixIcon: const Icon(Icons.person_outline),
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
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
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? tr(context, 'required_field')
                            : null,
                      ),
                      const SizedBox(height: defaultPadding),
                      DropdownButtonFormField<String>(
                        initialValue: _gender.isEmpty ? null : _gender,
                        hint: Text(tr(context, 'gender')),
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.wc_outlined),
                        ),
                        items: [
                          for (final key in _genderKeys)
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
                                  tr(context, 'save'),
                                  key: const ValueKey('label'),
                                ),
                        ),
                      ),
                      TextButton(
                        onPressed: _loading ? null : auth.signOut,
                        child: Text(tr(context, 'logout')),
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

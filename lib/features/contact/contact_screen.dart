import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../auth/auth_provider.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailCtrl;
  final _messageCtrl = TextEditingController();
  final _refCtrl = TextEditingController();
  String _subject = 'subject_quote';
  String? _fileName;

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController(
        text: context.read<AuthProvider>().user?.email ?? '');
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _messageCtrl.dispose();
    _refCtrl.dispose();
    super.dispose();
  }

  void _send() {
    if (!_formKey.currentState!.validate()) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(tr(context, 'message_sent'))),
    );
    _messageCtrl.clear();
    _refCtrl.clear();
    setState(() => _fileName = null);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.home_outlined, color: palette.text),
          tooltip: tr(context, 'nav_shop'),
          onPressed: () => context.go('/catalog'),
        ),
        title: Text(tr(context, 'contact_title')),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 760;
            final form = _ContactForm(
              formKey: _formKey,
              emailCtrl: _emailCtrl,
              messageCtrl: _messageCtrl,
              refCtrl: _refCtrl,
              subject: _subject,
              fileName: _fileName,
              onSubjectChanged: (v) => setState(() => _subject = v),
              onPickFile: () => setState(() => _fileName = 'document.pdf'),
              onClearFile: () => setState(() => _fileName = null),
              onSend: _send,
            );
            final info = const _ContactInfo();
            return SingleChildScrollView(
              padding: const EdgeInsets.all(defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr(context, 'contact_title'),
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr(context, 'contact_subtitle'),
                    style: TextStyle(color: palette.muted, height: 1.4),
                  ),
                  const SizedBox(height: defaultPadding * 1.5),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: form),
                        const SizedBox(width: defaultPadding),
                        Expanded(flex: 2, child: info),
                      ],
                    )
                  else ...[
                    form,
                    const SizedBox(height: defaultPadding),
                    info,
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ContactForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailCtrl;
  final TextEditingController messageCtrl;
  final TextEditingController refCtrl;
  final String subject;
  final String? fileName;
  final ValueChanged<String> onSubjectChanged;
  final VoidCallback onPickFile;
  final VoidCallback onClearFile;
  final VoidCallback onSend;

  const _ContactForm({
    required this.formKey,
    required this.emailCtrl,
    required this.messageCtrl,
    required this.refCtrl,
    required this.subject,
    required this.fileName,
    required this.onSubjectChanged,
    required this.onPickFile,
    required this.onClearFile,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr(context, 'send_message'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: defaultPadding),
              Text(tr(context, 'subject'),
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: palette.muted)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: subject,
                decoration: const InputDecoration(
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                ),
                items: [
                  DropdownMenuItem(
                      value: 'subject_quote',
                      child: Text(tr(context, 'subject_quote'))),
                  DropdownMenuItem(
                      value: 'subject_order',
                      child: Text(tr(context, 'subject_order'))),
                  DropdownMenuItem(
                      value: 'subject_support',
                      child: Text(tr(context, 'subject_support'))),
                  DropdownMenuItem(
                      value: 'subject_other',
                      child: Text(tr(context, 'subject_other'))),
                ],
                onChanged: (v) {
                  if (v != null) onSubjectChanged(v);
                },
              ),
              const SizedBox(height: defaultPadding),
              Text(tr(context, 'email_address'),
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: palette.muted)),
              const SizedBox(height: 6),
              TextFormField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return tr(context, 'email_required');
                  }
                  if (!v.contains('@')) return tr(context, 'email_invalid');
                  return null;
                },
              ),
              const SizedBox(height: defaultPadding),
              Text(tr(context, 'order_ref'),
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: palette.muted)),
              const SizedBox(height: 6),
              TextFormField(
                controller: refCtrl,
                decoration: const InputDecoration(
                  hintText: 'REF-000000',
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
              const SizedBox(height: defaultPadding),
              Text(tr(context, 'message'),
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: palette.muted)),
              const SizedBox(height: 6),
              TextFormField(
                controller: messageCtrl,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: tr(context, 'message_hint'),
                  contentPadding: const EdgeInsets.all(12),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return tr(context, 'message_required');
                  }
                  return null;
                },
              ),
              const SizedBox(height: defaultPadding),
              Text(tr(context, 'attachment'),
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: palette.muted)),
              const SizedBox(height: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  border: Border.all(color: palette.border),
                  borderRadius: BorderRadius.circular(defaultBorderRadius),
                ),
                child: Row(
                  children: [
                    OutlinedButton(
                      onPressed: onPickFile,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      child: Text(tr(context, 'choose_file')),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        fileName ?? tr(context, 'no_file'),
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: palette.muted),
                      ),
                    ),
                    if (fileName != null)
                      IconButton(
                        onPressed: onClearFile,
                        icon: const Icon(Icons.close, size: 18),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: defaultPadding),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: onSend,
                    icon: const Icon(Icons.send, size: 18),
                    label: Text(tr(context, 'send')),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 46),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      tr(context, 'data_note'),
                      style: TextStyle(fontSize: 11, color: palette.muted),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactInfo extends StatelessWidget {
  const _ContactInfo();

  static const _stores = [
    ('Casablanca', '2 Mars', '0522 22 47 56'),
    ('Rabat', 'Agdal', '0537 77 93 42'),
    ('Marrakech', 'Massar', '0524 33 66 76'),
    ('Agadir', 'Dakhla', '0528 22 97 37'),
    ('Tanger', 'City Mall', '0539 94 35 33'),
    ('Marrakech', 'Charaf', '0524 305 467'),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(defaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr(context, 'customer_service').toUpperCase(),
                  style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 0.4,
                      fontWeight: FontWeight.w700,
                      color: palette.muted),
                ),
                const SizedBox(height: defaultPadding / 1.5),
                _InfoRow(
                  icon: Icons.call_outlined,
                  title: '0524 33 66 75',
                  subtitle: tr(context, 'hours'),
                ),
                const SizedBox(height: defaultPadding / 1.5),
                const _InfoRow(
                  icon: Icons.email_outlined,
                  title: 'contact@awn.ma',
                  subtitle: '',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: defaultPadding),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(defaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr(context, 'stores').toUpperCase(),
                  style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 0.4,
                      fontWeight: FontWeight.w700,
                      color: palette.muted),
                ),
                const SizedBox(height: defaultPadding / 2),
                for (final s in _stores) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.$1,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13)),
                              Text(s.$2,
                                  style: TextStyle(
                                      fontSize: 12, color: palette.muted)),
                            ],
                          ),
                        ),
                        Text(s.$3,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 13)),
                      ],
                    ),
                  ),
                  if (s != _stores.last)
                    Divider(height: 1, color: palette.border),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: primaryColor.withValues(alpha: 0.0),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 20, color: primaryColor),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13)),
              if (subtitle.isNotEmpty)
                Text(subtitle,
                    style: TextStyle(fontSize: 12, color: palette.muted)),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../../core/settings_provider.dart';

class PreferencesScreen extends StatelessWidget {
  const PreferencesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final palette = context.palette;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: palette.text),
          onPressed: () => context.pop(),
        ),
        title: Text(tr(context, 'preferences')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(defaultPadding),
        children: [
          Text(
            tr(context, 'theme'),
            style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: palette.muted),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _PrefOption(
                  icon: Icons.light_mode_outlined,
                  label: tr(context, 'light'),
                  selected: !settings.isDark,
                  onTap: () => settings.setThemeMode(ThemeMode.light),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _PrefOption(
                  icon: Icons.dark_mode_outlined,
                  label: tr(context, 'dark'),
                  selected: settings.isDark,
                  onTap: () => settings.setThemeMode(ThemeMode.dark),
                ),
              ),
            ],
          ),
          const SizedBox(height: defaultPadding * 1.5),
          Card(
            child: ListTile(
              leading: Icon(Icons.notifications_active_outlined,
                  color: palette.text),
              title: Text(
                tr(context, 'notifications'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                tr(context, 'notifications_desc'),
                style: TextStyle(fontSize: 12, color: palette.muted),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push('/profile/notifications'),
            ),
          ),
          const SizedBox(height: defaultPadding / 2),
          Card(
            child: ListTile(
              leading: Icon(Icons.translate_rounded, color: palette.text),
              title: Text(
                tr(context, 'language'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/profile/language'),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrefOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _PrefOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(defaultBorderRadius),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        height: 48,
        decoration: BoxDecoration(
          color: selected ? primaryColor : palette.fieldBg,
          borderRadius: BorderRadius.circular(defaultBorderRadius),
          border: Border.all(
              color: selected ? primaryColor : palette.border, width: 1.2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 18, color: selected ? Colors.white : palette.muted),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : palette.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  static const _languages = [
    ('fr', 'Français', 'assets/flags/fr.svg'),
    ('en', 'English', 'assets/flags/gb.svg'),
    ('ar', 'العربية', 'assets/flags/sa.svg'),
  ];

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final palette = context.palette;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: palette.text),
          onPressed: () => context.pop(),
        ),
        title: Text(tr(context, 'choose_language')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(defaultPadding),
        children: [
          for (final lang in _languages)
            Card(
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: SvgPicture.asset(lang.$3,
                      width: 34, height: 24, fit: BoxFit.cover),
                ),
                title: Text(
                  lang.$2,
                  textDirection: lang.$1 == 'ar'
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                trailing: settings.locale.languageCode == lang.$1
                    ? const Icon(Icons.check_circle, color: primaryColor)
                    : null,
                onTap: () {
                  settings.setLocale(Locale(lang.$1));
                  context.pop();
                },
              ),
            ),
        ],
      ),
    );
  }
}

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  static const _stores = [
    'Casablanca — 2 Mars',
    'Rabat — Agdal',
    'Marrakech — Massar',
    'Agadir — Dakhla',
    'Tanger — City Mall',
    'Marrakech — Charaf',
  ];

  String? _selected;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _selected = prefs.getString('preferred_store');
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _select(String store) async {
    setState(() => _selected = store);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('preferred_store', store);
    } catch (_) {}
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(context, 'store_selected'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: palette.text),
          onPressed: () => context.pop(),
        ),
        title: Text(tr(context, 'location')),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(defaultPadding),
              children: [
                Text(
                  tr(context, 'choose_store'),
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 15),
                ),
                const SizedBox(height: defaultPadding / 1.5),
                for (final store in _stores)
                  Card(
                    child: ListTile(
                      leading: Icon(
                        Icons.storefront_outlined,
                        color: _selected == store
                            ? primaryColor
                            : palette.muted,
                      ),
                      title: Text(
                        store,
                        style: TextStyle(
                          fontWeight: _selected == store
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                      trailing: _selected == store
                          ? const Icon(Icons.check_circle,
                              color: primaryColor)
                          : null,
                      onTap: () => _select(store),
                    ),
                  ),
              ],
            ),
    );
  }
}

class PaymentMethodsScreen extends StatelessWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: palette.text),
          onPressed: () => context.pop(),
        ),
        title: Text(tr(context, 'payment_methods')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(defaultPadding),
        children: [
          Container(
            padding: const EdgeInsets.all(defaultPadding),
            decoration: BoxDecoration(
              color: palette.card,
              borderRadius: BorderRadius.circular(defaultBorderRadius),
              border: Border.all(color: palette.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 64,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Image.asset(
                        'assets/payments/cmi.png',
                        width: 42,
                        height: 24,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        tr(context, 'cmi_on_delivery'),
                        style: const TextStyle(
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                    const Icon(Icons.check_circle, color: successColor),
                  ],
                ),
                const SizedBox(height: defaultPadding / 1.5),
                Text(
                  tr(context, 'payment_info'),
                  style: TextStyle(
                      color: palette.muted, fontSize: 12.5, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: defaultPadding * 1.5),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 64,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Image.asset('assets/payments/cmi.png',
                    width: 42, height: 24, fit: BoxFit.contain),
              ),
              const SizedBox(width: 10),
              Container(
                width: 64,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Image.asset('assets/payments/visa.png',
                    width: 38, height: 24, fit: BoxFit.contain),
              ),
              const SizedBox(width: 10),
              Container(
                width: 64,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Image.asset('assets/payments/mastercard.png',
                    width: 42, height: 24, fit: BoxFit.contain),
              ),
            ],
          ),
          const SizedBox(height: defaultPadding),
          Center(
            child: Text(
              tr(context, 'secure_payment'),
              style: TextStyle(color: palette.muted, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: palette.text),
          onPressed: () => context.pop(),
        ),
        title: Text(tr(context, 'get_help')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(defaultPadding),
        children: [
          Text(
            tr(context, 'help_desc'),
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: defaultPadding),
          Card(
            child: ListTile(
              leading: const Icon(Icons.phone_outlined, color: primaryColor),
              title: Text(tr(context, 'call_us')),
              subtitle: const Text('0522 22 47 56'),
              onTap: () {},
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.email_outlined, color: primaryColor),
              title: Text(tr(context, 'email_us')),
              subtitle: const Text('contact@awn.ma'),
              onTap: () {},
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.chat_bubble_outline,
                  color: primaryColor),
              title: Text(tr(context, 'visit_contact')),
              trailing: Icon(Icons.chevron_right, color: palette.faint),
              onTap: () => context.push('/contact'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.help_outline, color: primaryColor),
              title: Text(tr(context, 'faq')),
              trailing: Icon(Icons.chevron_right, color: palette.faint),
              onTap: () => context.push('/profile/faq'),
            ),
          ),
        ],
      ),
    );
  }
}

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  static const _faqs = [
    ('faq_q1', 'faq_a1'),
    ('faq_q2', 'faq_a2'),
    ('faq_q3', 'faq_a3'),
    ('faq_q4', 'faq_a4'),
    ('faq_q5', 'faq_a5'),
    ('faq_q6', 'faq_a6'),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: palette.text),
          onPressed: () => context.pop(),
        ),
        title: Text(tr(context, 'faq')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(defaultPadding),
        children: [
          for (final faq in _faqs)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ExpansionTile(
                shape: const RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.all(Radius.circular(defaultBorderRadius))),
                collapsedShape: const RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.all(Radius.circular(defaultBorderRadius))),
                iconColor: primaryColor,
                collapsedIconColor: palette.muted,
                title: Text(
                  tr(context, faq.$1),
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13.5),
                ),
                childrenPadding:
                    const EdgeInsets.fromLTRB(16, 0, 16, 14),
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      tr(context, faq.$2),
                      style: TextStyle(
                          color: palette.muted, fontSize: 12.5, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../../core/settings_provider.dart';

Future<void> showSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const SettingsSheet(),
  );
}

class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final palette = context.palette;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
            defaultPadding, 0, defaultPadding, defaultPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(context, 'settings'),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: palette.text,
              ),
            ),
            const SizedBox(height: defaultPadding * 1.5),
            Text(
              tr(context, 'theme'),
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: palette.muted),
            ),
            const SizedBox(height: defaultPadding / 1.5),
            Row(
              children: [
                Expanded(
                  child: _OptionTile(
                    icon: Icons.light_mode_outlined,
                    label: tr(context, 'light'),
                    selected: !settings.isDark,
                    onTap: () => settings.setThemeMode(ThemeMode.light),
                  ),
                ),
                const SizedBox(width: defaultPadding),
                Expanded(
                  child: _OptionTile(
                    icon: Icons.dark_mode_outlined,
                    label: tr(context, 'dark'),
                    selected: settings.isDark,
                    onTap: () => settings.setThemeMode(ThemeMode.dark),
                  ),
                ),
              ],
            ),
            const SizedBox(height: defaultPadding * 1.5),
            Text(
              tr(context, 'language'),
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: palette.muted),
            ),
            const SizedBox(height: defaultPadding / 1.5),
            Row(
              children: [
                Expanded(
                  child: _FlagTile(
                    code: 'fr',
                    label: 'Français',
                    selected: settings.locale.languageCode == 'fr',
                    onTap: () => settings.setLocale(const Locale('fr')),
                  ),
                ),
                const SizedBox(width: defaultPadding / 1.5),
                Expanded(
                  child: _FlagTile(
                    code: 'gb',
                    label: 'English',
                    selected: settings.locale.languageCode == 'en',
                    onTap: () => settings.setLocale(const Locale('en')),
                  ),
                ),
                const SizedBox(width: defaultPadding / 1.5),
                Expanded(
                  child: _FlagTile(
                    code: 'sa',
                    label: 'العربية',
                    selected: settings.locale.languageCode == 'ar',
                    onTap: () => settings.setLocale(const Locale('ar')),
                  ),
                ),
              ],
            ),
            const SizedBox(height: defaultPadding),
          ],
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _OptionTile({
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
        curve: Curves.easeOut,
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
                size: 18,
                color: selected ? Colors.white : palette.muted),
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

class _FlagTile extends StatelessWidget {
  final String code;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FlagTile({
    required this.code,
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
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? primaryColor.withValues(alpha: 0.12)
              : palette.fieldBg,
          borderRadius: BorderRadius.circular(defaultBorderRadius),
          border: Border.all(
              color: selected ? primaryColor : palette.border,
              width: selected ? 1.6 : 1),
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SvgPicture.asset(
                'assets/flags/$code.svg',
                width: 38,
                height: 26,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? primaryColor : palette.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

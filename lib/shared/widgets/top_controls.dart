import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_palette.dart';
import '../../core/constants.dart';
import '../../core/settings_provider.dart';

/// Contrôles rapides en haut de l'écran : langues (drapeaux) + thème.
class TopControls extends StatelessWidget {
  const TopControls({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final palette = context.palette;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _FlagButton(
          code: 'fr',
          selected: settings.locale.languageCode == 'fr',
          onTap: () => settings.setLocale(const Locale('fr')),
        ),
        const SizedBox(width: 3),
        _FlagButton(
          code: 'gb',
          selected: settings.locale.languageCode == 'en',
          onTap: () => settings.setLocale(const Locale('en')),
        ),
        const SizedBox(width: 3),
        _FlagButton(
          code: 'sa',
          selected: settings.locale.languageCode == 'ar',
          onTap: () => settings.setLocale(const Locale('ar')),
        ),
        const SizedBox(width: 2),
        IconButton(
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          onPressed: settings.toggleTheme,
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, animation) => RotationTransition(
              turns: Tween(begin: 0.7, end: 1.0).animate(animation),
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: Icon(
              settings.isDark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              key: ValueKey(settings.isDark),
              size: 21,
              color: palette.text,
            ),
          ),
        ),
      ],
    );
  }
}

class _FlagButton extends StatelessWidget {
  final String code;
  final bool selected;
  final VoidCallback onTap;

  const _FlagButton({
    required this.code,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(7),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(1.5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: selected ? primaryColor : Colors.transparent,
            width: 1.5,
          ),
          color: selected
              ? primaryColor.withValues(alpha: 0.10)
              : Colors.transparent,
        ),
        child: Opacity(
          opacity: selected ? 1 : 0.6,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SvgPicture.asset(
              'assets/flags/$code.svg',
              width: 22,
              height: 15,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_palette.dart';
import '../../core/settings_provider.dart';

class TopControls extends StatelessWidget {
  const TopControls({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final palette = context.palette;
    return IconButton(
      tooltip: settings.isDark ? 'Light mode' : 'Dark mode',
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      onPressed: settings.toggleTheme,
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: Icon(
          settings.isDark
              ? Icons.light_mode_outlined
              : Icons.dark_mode_outlined,
          key: ValueKey(settings.isDark),
          size: 21,
          color: palette.text,
        ),
      ),
    );
  }
}

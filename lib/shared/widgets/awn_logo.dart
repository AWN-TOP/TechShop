import 'package:material_ui/material_ui.dart';

/// Logo AWN : image ronde/arrondie, variante sombre ou claire selon le thème.
class AwnLogo extends StatelessWidget {
  final double size;
  final bool onDark;
  const AwnLogo({super.key, this.size = 30, this.onDark = false});

  @override
  Widget build(BuildContext context) {
    final useDark = onDark || Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.32),
      child: Image.asset(
        useDark ? 'assets/logo/awn_dark.png' : 'assets/logo/awn_light.png',
        width: size * 2.2,
        height: size,
        fit: BoxFit.cover,
      ),
    );
  }
}

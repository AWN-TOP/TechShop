import 'package:material_ui/material_ui.dart';

/// Palette claire/sombre de l'application.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Color surface;
  final Color card;
  final Color text;
  final Color muted;
  final Color faint;
  final Color border;
  final Color fieldBg;
  final Color price;
  final Color skeletonBase;
  final Color skeletonHighlight;

  const AppPalette({
    required this.surface,
    required this.card,
    required this.text,
    required this.muted,
    required this.faint,
    required this.border,
    required this.fieldBg,
    required this.price,
    required this.skeletonBase,
    required this.skeletonHighlight,
  });

  static const light = AppPalette(
    surface: Colors.white,
    card: Colors.white,
    text: Color(0xFF16161E),
    muted: Color(0xFF737378),
    faint: Color(0xFFA2A2A5),
    border: Color(0xFFE8E8E9),
    fieldBg: Color(0xFFF8F8F9),
    price: Color(0xFF31B0D8),
    skeletonBase: Color(0xFFF3F3F4),
    skeletonHighlight: Color(0xFFE8E8E9),
  );

  static const dark = AppPalette(
    surface: Color(0xFF0C0A14),
    card: Color(0xFF17131F),
    text: Color(0xFFF4F1FA),
    muted: Color(0xFFA79FC0),
    faint: Color(0xFF6F6787),
    border: Color(0xFF2A2438),
    fieldBg: Color(0xFF16121E),
    price: Color(0xFFC4B5FD),
    skeletonBase: Color(0xFF1B1626),
    skeletonHighlight: Color(0xFF282038),
  );

  @override
  AppPalette copyWith({
    Color? surface,
    Color? card,
    Color? text,
    Color? muted,
    Color? faint,
    Color? border,
    Color? fieldBg,
    Color? price,
    Color? skeletonBase,
    Color? skeletonHighlight,
  }) {
    return AppPalette(
      surface: surface ?? this.surface,
      card: card ?? this.card,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      faint: faint ?? this.faint,
      border: border ?? this.border,
      fieldBg: fieldBg ?? this.fieldBg,
      price: price ?? this.price,
      skeletonBase: skeletonBase ?? this.skeletonBase,
      skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      surface: Color.lerp(surface, other.surface, t)!,
      card: Color.lerp(card, other.card, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      faint: Color.lerp(faint, other.faint, t)!,
      border: Color.lerp(border, other.border, t)!,
      fieldBg: Color.lerp(fieldBg, other.fieldBg, t)!,
      price: Color.lerp(price, other.price, t)!,
      skeletonBase: Color.lerp(skeletonBase, other.skeletonBase, t)!,
      skeletonHighlight:
          Color.lerp(skeletonHighlight, other.skeletonHighlight, t)!,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}

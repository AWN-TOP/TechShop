import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';
import 'constants.dart';

ThemeData buildAppTheme(Brightness brightness) {
  final palette =
      brightness == Brightness.dark ? AppPalette.dark : AppPalette.light;
  final base = ThemeData(
    brightness: brightness,
    fontFamily: plusJakartaFont,
    primaryColor: primaryColor,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryColor,
      brightness: brightness,
      primary: primaryColor,
    ),
    scaffoldBackgroundColor: palette.surface,
  );

  OutlineInputBorder inputBorder({Color color = Colors.transparent}) =>
      OutlineInputBorder(
        borderRadius:
            const BorderRadius.all(Radius.circular(defaultBorderRadius)),
        borderSide: BorderSide(color: color),
      );

  return base.copyWith(
    extensions: [palette],
    textTheme: base.textTheme
        .apply(bodyColor: palette.text, displayColor: palette.text)
        .copyWith(
          bodyMedium: base.textTheme.bodyMedium
              ?.copyWith(color: palette.muted),
        ),
    iconTheme: IconThemeData(color: palette.text),
    appBarTheme: AppBarTheme(
      backgroundColor: palette.surface,
      elevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: palette.text),
      titleTextStyle: TextStyle(
        fontFamily: plusJakartaFont,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: palette.text,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      fillColor: palette.fieldBg,
      filled: true,
      hintStyle: TextStyle(color: palette.faint),
      contentPadding: const EdgeInsets.symmetric(
          horizontal: defaultPadding, vertical: defaultPadding / 1.2),
      border: inputBorder(),
      enabledBorder: inputBorder(),
      focusedBorder: inputBorder(color: primaryColor),
      errorBorder: inputBorder(color: errorColor),
      prefixIconColor: palette.faint,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 48),
        padding: const EdgeInsets.all(defaultPadding),
        shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.all(Radius.circular(defaultBorderRadius)),
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 48),
        padding: const EdgeInsets.all(defaultPadding),
        shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.all(Radius.circular(defaultBorderRadius)),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.text,
        padding: const EdgeInsets.all(defaultPadding),
        minimumSize: const Size(double.infinity, 48),
        side: BorderSide(width: 1.2, color: palette.border),
        shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.all(Radius.circular(defaultBorderRadius)),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: primaryColor),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: palette.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(defaultBorderRadius),
        side: BorderSide(color: palette.border),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
    ),
    dividerColor: palette.border,
    dialogTheme: DialogThemeData(
      backgroundColor: palette.card,
      titleTextStyle: TextStyle(
        fontFamily: plusJakartaFont,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: palette.text,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: palette.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(defaultBorderRadius),
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: palette.card,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: primaryColor,
      unselectedItemColor: palette.faint,
      selectedLabelStyle: const TextStyle(fontSize: 12),
      unselectedLabelStyle: const TextStyle(fontSize: 12),
      elevation: 0,
    ),
  );
}

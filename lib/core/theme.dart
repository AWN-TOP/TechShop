import 'package:material_ui/material_ui.dart';

import 'constants.dart';

ThemeData buildAppTheme() {
  final base = ThemeData(
    brightness: Brightness.light,
    fontFamily: plusJakartaFont,
    primaryColor: primaryColor,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryColor,
      primary: primaryColor,
    ),
    scaffoldBackgroundColor: Colors.white,
  );

  OutlineInputBorder inputBorder({Color color = Colors.transparent}) =>
      OutlineInputBorder(
        borderRadius:
            const BorderRadius.all(Radius.circular(defaultBorderRadius)),
        borderSide: BorderSide(color: color),
      );

  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      bodyMedium: base.textTheme.bodyMedium?.copyWith(color: blackColor40),
    ),
    iconTheme: const IconThemeData(color: blackColor),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: blackColor),
      titleTextStyle: TextStyle(
        fontFamily: plusJakartaFont,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: blackColor,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      fillColor: lightGreyColor,
      filled: true,
      hintStyle: const TextStyle(color: greyColor),
      contentPadding: const EdgeInsets.symmetric(
          horizontal: defaultPadding, vertical: defaultPadding / 1.2),
      border: inputBorder(),
      enabledBorder: inputBorder(),
      focusedBorder: inputBorder(color: primaryColor),
      errorBorder: inputBorder(color: errorColor),
      prefixIconColor: blackColor40,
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
        padding: const EdgeInsets.all(defaultPadding),
        minimumSize: const Size(double.infinity, 48),
        side: const BorderSide(width: 1.2, color: blackColor10),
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
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(defaultBorderRadius),
        side: const BorderSide(color: blackColor10),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
    ),
    dividerColor: blackColor10,
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(defaultBorderRadius),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: primaryColor,
      unselectedItemColor: blackColor40,
      selectedLabelStyle: TextStyle(fontSize: 12),
      unselectedLabelStyle: TextStyle(fontSize: 12),
      elevation: 0,
    ),
  );
}

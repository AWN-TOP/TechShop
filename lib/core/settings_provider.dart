import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  static const notificationCategories = [
    'order',
    'discount',
    'store',
    'system',
    'location',
    'payment',
  ];

  ThemeMode _themeMode = ThemeMode.dark;
  Locale _locale = const Locale('fr');
  bool _notificationsEnabled = true;
  final Map<String, bool> _notificationCategories = {
    'order': true,
    'discount': true,
    'store': true,
    'system': true,
    'location': false,
    'payment': true,
  };

  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;
  bool get isDark => _themeMode == ThemeMode.dark;
  bool get notificationsEnabled => _notificationsEnabled;

  SettingsProvider() {
    _load();
  }

  bool notificationCategoryEnabled(String category) =>
      _notificationCategories[category] ?? true;

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final theme = prefs.getString('theme_mode');
      final lang = prefs.getString('language');
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      for (final category in notificationCategories) {
        _notificationCategories[category] = prefs.getBool('notify_$category') ??
            _notificationCategories[category]!;
      }
      if (theme == 'light') _themeMode = ThemeMode.light;
      if (theme == 'dark') _themeMode = ThemeMode.dark;
      if (lang != null && const ['fr', 'en', 'ar'].contains(lang)) {
        _locale = Locale(lang);
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          'theme_mode', mode == ThemeMode.dark ? 'dark' : 'light');
    } catch (_) {}
  }

  Future<void> toggleTheme() => setThemeMode(
      _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);

  Future<void> setNotificationsEnabled(bool value) async {
    if (_notificationsEnabled == value) return;
    _notificationsEnabled = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('notifications_enabled', value);
    } catch (_) {}
  }

  Future<void> setNotificationCategory(String category, bool value) async {
    if (!_notificationCategories.containsKey(category) ||
        _notificationCategories[category] == value) {
      return;
    }
    _notificationCategories[category] = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('notify_$category', value);
    } catch (_) {}
  }

  Future<void> resetNotificationPreferences() async {
    _notificationsEnabled = true;
    const defaults = {
      'order': true,
      'discount': true,
      'store': true,
      'system': true,
      'location': false,
      'payment': true,
    };
    _notificationCategories
      ..clear()
      ..addAll(defaults);
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('notifications_enabled', true);
      for (final entry in defaults.entries) {
        await prefs.setBool('notify_${entry.key}', entry.value);
      }
    } catch (_) {}
  }

  Future<void> setLocale(Locale locale) async {
    if (_locale.languageCode == locale.languageCode) return;
    _locale = locale;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('language', locale.languageCode);
    } catch (_) {}
  }
}

import 'package:shared_preferences/shared_preferences.dart';

class RecentlyViewedStore {
  static const _key = 'recently_viewed_product_ids';
  static const _maxItems = 8;

  static Future<List<String>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList(_key) ?? const [];
    } catch (_) {
      return const [];
    }
  }

  static Future<void> add(String productId) async {
    if (productId.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_key) ?? const [];
      final next = [
        productId,
        ...list.where((id) => id != productId),
      ].take(_maxItems).toList();
      await prefs.setStringList(_key, next);
    } catch (_) {}
  }
}

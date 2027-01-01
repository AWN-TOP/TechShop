import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class SavedAddress {
  final String label;
  final String name;
  final String phone;
  final String line;
  final String city;

  const SavedAddress({
    required this.label,
    required this.name,
    required this.phone,
    required this.line,
    required this.city,
  });

  Map<String, dynamic> toMap() => {
        'label': label,
        'name': name,
        'phone': phone,
        'line': line,
        'city': city,
      };

  factory SavedAddress.fromMap(Map<String, dynamic> map) => SavedAddress(
        label: (map['label'] ?? '') as String,
        name: (map['name'] ?? '') as String,
        phone: (map['phone'] ?? '') as String,
        line: (map['line'] ?? '') as String,
        city: (map['city'] ?? '') as String,
      );
}

class AddressStore {
  static const _key = 'saved_addresses';

  static Future<List<SavedAddress>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) return [];
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => SavedAddress.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> save(List<SavedAddress> list) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          _key, jsonEncode(list.map((e) => e.toMap()).toList()));
    } catch (_) {}
  }
}

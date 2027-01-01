import 'package:material_ui/material_ui.dart';

/// Catégories du catalogue TechShop, avec l'icône associée.
class TechCategory {
  final String name;
  final IconData icon;
  const TechCategory(this.name, this.icon);
}

const List<TechCategory> techCategories = [
  TechCategory('Setup gamer', Icons.sports_esports_outlined),
  TechCategory('PC gamers', Icons.computer_outlined),
  TechCategory('PC portables', Icons.laptop_mac_outlined),
  TechCategory('PC pro', Icons.work_outline),
  TechCategory('Composants', Icons.memory_outlined),
  TechCategory('Moniteurs', Icons.monitor_outlined),
  TechCategory('Périphériques', Icons.keyboard_outlined),
  TechCategory('Chaise&Bureau', Icons.chair_outlined),
  TechCategory('Bundles', Icons.inventory_2_outlined),
];

/// Retourne l'icône d'une catégorie par son nom (insensible à la casse).
IconData categoryIcon(String name) {
  final lower = name.trim().toLowerCase();
  for (final c in techCategories) {
    if (c.name.toLowerCase() == lower) return c.icon;
  }
  return Icons.category_outlined;
}

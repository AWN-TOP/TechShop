import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../features/catalog/category_constants.dart';

/// Barre de navigation des catégories (boutique tech).
/// Affiche "Tous" + les 9 catégories, avec icônes, en défilement horizontal.
class TechNavbar extends StatelessWidget {
  final String? selected;
  final ValueChanged<String?> onSelected;

  const TechNavbar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
            horizontal: defaultPadding, vertical: defaultPadding / 2),
        child: Row(
          children: [
            _NavItem(
              label: 'Tous',
              icon: Icons.apps_outlined,
              isActive: selected == null,
              onTap: () => onSelected(null),
            ),
            for (final c in techCategories)
              _NavItem(
                label: c.name,
                icon: c.icon,
                isActive: selected?.toLowerCase() == c.name.toLowerCase(),
                onTap: () => onSelected(c.name),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: defaultPadding / 2),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: AnimatedContainer(
          duration: defaultDuration,
          height: 40,
          padding:
              const EdgeInsets.symmetric(horizontal: defaultPadding),
          decoration: BoxDecoration(
            color: isActive ? primaryColor : lightGreyColor,
            border: Border.all(
                color: isActive ? primaryColor : blackColor10),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon,
                  size: 18,
                  color: isActive ? Colors.white : blackColor60),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isActive ? Colors.white : blackColor80,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

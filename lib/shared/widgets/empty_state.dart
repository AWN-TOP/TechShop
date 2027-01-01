import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding * 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: blackColor20),
            const SizedBox(height: defaultPadding),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w600, color: blackColor)),
            const SizedBox(height: defaultPadding / 2),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: blackColor40),
            ),
          ],
        ),
      ),
    );
  }
}

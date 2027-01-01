import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../../features/catalog/category_constants.dart';
import '../../features/catalog/models/category.dart';
import 'settings_sheet.dart';

/// Menu hamburger : liste des catégories + accès aux paramètres.
Future<void> showAppMenuSheet(
  BuildContext context, {
  required List<ProductCategory> categories,
  required String? selectedName,
  required ValueChanged<String?> onSelected,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      final palette = ctx.palette;
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.75),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    defaultPadding, 0, defaultPadding, defaultPadding / 2),
                child: Row(
                  children: [
                    Text(
                      tr(ctx, 'categories'),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: palette.text,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        showSettingsSheet(context);
                      },
                      icon: Icon(Icons.settings_outlined,
                          color: palette.text),
                      tooltip: tr(ctx, 'settings'),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(bottom: defaultPadding),
                  children: [
                    _MenuTile(
                      icon: Icons.apps_outlined,
                      label: tr(ctx, 'all'),
                      selected: selectedName == null,
                      onTap: () {
                        onSelected(null);
                        Navigator.pop(ctx);
                      },
                    ),
                    for (final c in techCategories)
                      _MenuTile(
                        icon: c.icon,
                        label: c.name,
                        selected: selectedName?.toLowerCase() ==
                            c.name.toLowerCase(),
                        onTap: () {
                          onSelected(c.name);
                          Navigator.pop(ctx);
                        },
                      ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: defaultPadding / 2),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(defaultBorderRadius)),
                  leading: Icon(Icons.chat_bubble_outline,
                      color: palette.text),
                  title: Text(
                    tr(ctx, 'contact'),
                    style: TextStyle(
                        fontWeight: FontWeight.w600, color: palette.text),
                  ),
                  trailing: Icon(Icons.chevron_right, color: palette.faint),
                  onTap: () {
                    Navigator.pop(ctx);
                    context.push('/contact');
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(defaultPadding / 2),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(defaultBorderRadius)),
                  leading: Icon(Icons.settings_outlined,
                      color: palette.text),
                  title: Text(
                    tr(ctx, 'settings'),
                    style: TextStyle(
                        fontWeight: FontWeight.w600, color: palette.text),
                  ),
                  trailing: Icon(Icons.chevron_right, color: palette.faint),
                  onTap: () {
                    Navigator.pop(ctx);
                    showSettingsSheet(context);
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ListTile(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(defaultBorderRadius)),
      leading: Icon(icon,
          color: selected ? primaryColor : palette.muted, size: 22),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? primaryColor : palette.text,
        ),
      ),
      trailing: selected
          ? const Icon(Icons.check_circle, color: primaryColor, size: 20)
          : null,
      onTap: onTap,
    );
  }
}

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../../features/catalog/category_constants.dart';
import '../../features/catalog/models/category.dart';
import 'press_scale.dart';
import 'settings_sheet.dart';

/// Menu hamburger : catégories à sélection multiple + accès aux paramètres.
Future<void> showAppMenuSheet(
  BuildContext context, {
  required List<ProductCategory> categories,
  required Set<String> selectedNames,
  required ValueChanged<Set<String>> onSelectionChanged,
}) {
  final initial = Set<String>.from(selectedNames);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      final palette = ctx.palette;
      final selection = Set<String>.from(initial);

      return StatefulBuilder(
        builder: (ctx, setLocal) {
          void toggle(String name) {
            setLocal(() {
              if (!selection.add(name)) selection.remove(name);
            });
            onSelectionChanged(Set<String>.from(selection));
          }

          void clearAll() {
            setLocal(selection.clear);
            onSelectionChanged(Set<String>.from(selection));
          }

          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.8,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      defaultPadding,
                      0,
                      defaultPadding,
                      defaultPadding / 2,
                    ),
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
                        if (selection.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: primaryColor.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${selection.length}',
                              style: const TextStyle(
                                color: primaryColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                        const Spacer(),
                        IconButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            showSettingsSheet(context);
                          },
                          icon: Icon(
                            Icons.settings_outlined,
                            color: palette.text,
                          ),
                          tooltip: tr(ctx, 'settings'),
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.only(
                        bottom: defaultPadding / 2,
                      ),
                      children: [
                        _MenuTile(
                          icon: Icons.apps_outlined,
                          label: tr(ctx, 'all'),
                          selected: selection.isEmpty,
                          onTap: clearAll,
                        ),
                        for (final c in techCategories)
                          _MenuTile(
                            icon: c.icon,
                            label: c.name,
                            selected: selection.contains(c.name),
                            onTap: () => toggle(c.name),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      defaultPadding,
                      4,
                      defaultPadding,
                      4,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 42),
                        ),
                        child: Text(
                          selection.isEmpty
                              ? tr(ctx, 'show_results')
                              : '${tr(ctx, 'show_results')} (${selection.length})',
                        ),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: defaultPadding / 2,
                    ),
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          defaultBorderRadius,
                        ),
                      ),
                      leading: Icon(
                        Icons.chat_bubble_outline,
                        color: palette.text,
                      ),
                      title: Text(
                        tr(ctx, 'contact'),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: palette.text,
                        ),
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
                        borderRadius: BorderRadius.circular(
                          defaultBorderRadius,
                        ),
                      ),
                      leading: Icon(
                        Icons.settings_outlined,
                        color: palette.text,
                      ),
                      title: Text(
                        tr(ctx, 'settings'),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: palette.text,
                        ),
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
    return HoverLift(
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(defaultBorderRadius),
        ),
        leading: Icon(
          icon,
          color: selected ? primaryColor : palette.muted,
          size: 22,
        ),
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
            : Icon(
                Icons.radio_button_unchecked,
                color: palette.faint,
                size: 20,
              ),
        onTap: onTap,
      ),
    );
  }
}

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import 'press_scale.dart';

/// Bouton de catégorie en forme de pilule (style du kit UI).
class CategoryBtn extends StatelessWidget {
  const CategoryBtn({
    super.key,
    required this.category,
    this.svgSrc,
    required this.isActive,
    required this.press,
  });

  final String category;
  final String? svgSrc;
  final bool isActive;
  final VoidCallback press;

  @override
  Widget build(BuildContext context) {
    return HoverLift(
      child: InkWell(
        onTap: press,
        borderRadius: const BorderRadius.all(Radius.circular(30)),
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
          decoration: BoxDecoration(
            color: isActive ? primaryColor : Colors.transparent,
            border: Border.all(
              color: isActive ? Colors.transparent : blackColor10,
            ),
            borderRadius: const BorderRadius.all(Radius.circular(30)),
          ),
          child: Row(
            children: [
              if (svgSrc != null)
                SvgPicture.asset(
                  svgSrc!,
                  height: 20,
                  colorFilter: ColorFilter.mode(
                    isActive ? Colors.white : blackColor60,
                    BlendMode.srcIn,
                  ),
                ),
              if (svgSrc != null) const SizedBox(width: defaultPadding / 2),
              Text(
                category,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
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

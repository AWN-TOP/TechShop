import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';

/// Rectangle clignotant utilisé pendant le chargement des images.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, this.height, this.width});

  final double? height, width;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        duration: const Duration(milliseconds: 1000), vsync: this)
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        return Container(
          height: widget.height,
          width: widget.width,
          decoration: BoxDecoration(
            color: Color.lerp(blackColor5, blackColor10, t),
            borderRadius:
                BorderRadius.circular(defaultBorderRadius / 2),
          ),
        );
      },
    );
  }
}

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import 'skeleton.dart';

/// Image réseau avec skeleton de chargement et icône de secours.
class NetworkImageWithLoader extends StatelessWidget {
  const NetworkImageWithLoader(
    this.src, {
    super.key,
    this.fit = BoxFit.cover,
    this.radius = defaultPadding,
  });

  final String src;
  final BoxFit fit;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.all(Radius.circular(radius)),
      child: Container(
        color: lightGreyColor,
        child: src.trim().isEmpty
            ? const Center(
                child: Icon(Icons.image_outlined, color: blackColor20),
              )
            : CachedNetworkImage(
                fit: fit,
                imageUrl: src,
                width: double.infinity,
                height: double.infinity,
                placeholder: (context, url) => const Skeleton(),
                errorWidget: (context, url, error) => const Center(
                  child: Icon(Icons.broken_image_outlined,
                      color: blackColor20),
                ),
              ),
      ),
    );
  }
}

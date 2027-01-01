import 'dart:convert';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_palette.dart';
import '../../core/constants.dart';
import 'skeleton.dart';

/// Image réseau (ou data URI base64) avec skeleton de chargement et icône de secours.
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

  Uint8List? _decodeDataUri() {
    if (!src.startsWith('data:image')) return null;
    final comma = src.indexOf(',');
    if (comma < 0) return null;
    try {
      return base64Decode(src.substring(comma + 1));
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bytes = _decodeDataUri();
    return ClipRRect(
      borderRadius: BorderRadius.all(Radius.circular(radius)),
      child: Container(
        color: palette.fieldBg,
        child: src.trim().isEmpty
            ? Center(child: Icon(Icons.image_outlined, color: palette.faint))
            : bytes != null
                ? Image.memory(
                    bytes,
                    fit: fit,
                    width: double.infinity,
                    height: double.infinity,
                    errorBuilder: (context, error, stackTrace) => Center(
                      child: Icon(Icons.broken_image_outlined,
                          color: palette.faint),
                    ),
                  )
                : CachedNetworkImage(
                    fit: fit,
                    imageUrl: src,
                    width: double.infinity,
                    height: double.infinity,
                    placeholder: (context, url) => const Skeleton(),
                    errorWidget: (context, url, error) => Center(
                      child: Icon(Icons.broken_image_outlined,
                          color: palette.faint),
                    ),
                  ),
      ),
    );
  }
}

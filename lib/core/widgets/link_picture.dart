import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';

/// A link's picture: the user's own image first, then the page image,
/// else [fallback] (usually the drawn scene).
class LinkPicture extends StatelessWidget {
  const LinkPicture({
    super.key,
    required this.fallback,
    this.imageUrl,
    this.filePath,
  });

  final Widget fallback;
  final String? imageUrl;
  final String? filePath;

  @override
  Widget build(BuildContext context) {
    if (filePath != null) {
      final file = File(filePath!);
      final density = MediaQuery.devicePixelRatioOf(context);
      return LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          final provider = size.isFinite && !size.isEmpty && constraints.isTight
              ? _CoverFileImage(
                  file,
                  (size.width * density).ceil(),
                  (size.height * density).ceil(),
                )
              : FileImage(file);
          return Image(
            image: provider,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _network(),
          );
        },
      );
    }
    return _network();
  }

  Widget _network() {
    if (imageUrl == null) return fallback;
    return CachedNetworkImage(
      imageUrl: imageUrl!,
      fit: BoxFit.cover,
      fadeInDuration: AppMotion.select,
      fadeOutDuration: Duration.zero,
      placeholder: (_, _) => const ColoredBox(color: AppColors.sand),
      errorWidget: (_, _, _) => fallback,
    );
  }
}

/// Decode only the pixels required by BoxFit.cover. Both the file and
/// physical dimensions belong in the cache key (tile, card and preview).
class _CoverFileImage extends FileImage {
  const _CoverFileImage(super.file, this.width, this.height);

  final int width;
  final int height;

  @override
  ImageStreamCompleter loadImage(FileImage key, ImageDecoderCallback decode) {
    return super.loadImage(key, (buffer, {getTargetSize}) {
      return decode(
        buffer,
        getTargetSize: (w, h) {
          final scale = math.max(width / w, height / h);
          if (scale >= 1) return ui.TargetImageSize();
          return ui.TargetImageSize(
            width: (w * scale).ceil(),
            height: (h * scale).ceil(),
          );
        },
      );
    });
  }

  @override
  bool operator ==(Object other) =>
      other is _CoverFileImage &&
      file.path == other.file.path &&
      width == other.width &&
      height == other.height;

  @override
  int get hashCode => Object.hash(file.path, width, height);
}

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../theme/rizz_colors.dart';

/// Renders a photo that can come from the bundle (seeded catalogue) or from
/// the device (photos the seller picked, stored as `data:image/...;base64`).
///
/// Decoded bytes are memoised so scrolling a grid does not decode the same
/// photo on every frame.
class RizzImage extends StatelessWidget {
  const RizzImage(
    this.source, {
    super.key,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.errorColor,
    this.errorIconSize,
    this.filterQuality = FilterQuality.medium,
  });

  final String source;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Color? errorColor;
  final double? errorIconSize;
  final FilterQuality filterQuality;

  static const _maxCachedPhotos = 40;
  static final Map<String, Uint8List> _cache = {};

  static bool isLocalPhoto(String source) =>
      source.startsWith('data:image') || source.startsWith('file:');

  static Uint8List? decode(String source) {
    final cached = _cache[source];
    if (cached != null) return cached;
    if (!source.startsWith('data:image')) return null;
    try {
      final comma = source.indexOf(',');
      if (comma < 0) return null;
      final bytes = base64Decode(source.substring(comma + 1));
      if (_cache.length >= _maxCachedPhotos) _cache.clear();
      _cache[source] = bytes;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bytes = isLocalPhoto(source) ? decode(source) : null;
    if (bytes != null) {
      return Image.memory(
        bytes,
        fit: fit,
        width: width,
        height: height,
        filterQuality: filterQuality,
        gaplessPlayback: true,
        errorBuilder: (context, error, stack) => _fallback(),
      );
    }
    if (source.isEmpty || source.startsWith('file:')) {
      return _fallback();
    }
    return Image.asset(
      source,
      fit: fit,
      width: width,
      height: height,
      filterQuality: filterQuality,
      errorBuilder: (context, error, stack) => _fallback(),
    );
  }

  Widget _fallback() {
    final color = errorColor ?? RizzColors.imageBg;
    final iconSize = errorIconSize;
    final box = ColoredBox(
      color: color,
      child: iconSize == null
          ? null
          : Center(
              child: Icon(
                Icons.image_not_supported_outlined,
                size: iconSize,
                color: RizzColors.mutedLight,
              ),
            ),
    );
    if (width == null && height == null) return box;
    return SizedBox(width: width, height: height, child: box);
  }
}

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ImageHelper {
  /// Widget de imagen con fallback placeholder
  static Widget networkImage({
    required String? url,
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    BorderRadius? borderRadius,
  }) {
    Widget image;

    if (url != null && url.isNotEmpty) {
      image = CachedNetworkImage(
        imageUrl: url,
        width: width,
        height: height,
        fit: fit,
        placeholder: (context, url) => _loadingPlaceholder(width, height),
        errorWidget: (context, url, error) => _errorPlaceholder(width, height),
      );
    } else {
      image = _errorPlaceholder(width, height);
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius,
        child: image,
      );
    }

    return image;
  }

  static Widget _loadingPlaceholder(double? width, double? height) {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFF282828),
      child: const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF1DB954),
          strokeWidth: 2,
        ),
      ),
    );
  }

  static Widget _errorPlaceholder(double? width, double? height) {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFF282828),
      child: const Center(
        child: Icon(
          Icons.music_note_rounded,
          color: Color(0xFF535353),
          size: 40,
        ),
      ),
    );
  }
}

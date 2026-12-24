import 'package:flutter/material.dart';

class ImageHelper {
  ImageHelper._();

  static String? normalizeUrl(
    String? image, {
    String? baseUrl,
  }) {
    if (image == null || image.trim().isEmpty) {
      return null;
    }

    final value = image.trim();

    if (value.startsWith('http://') ||
        value.startsWith('https://')) {
      return value;
    }

    if (baseUrl == null || baseUrl.trim().isEmpty) {
      return null;
    }

    final cleanBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;

    final cleanPath = value.startsWith('/')
        ? value.substring(1)
        : value;

    return '$cleanBase/$cleanPath';
  }

  static Widget networkImage(
    String? image, {
    String? baseUrl,
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    Widget? placeholder,
    Widget? errorWidget,
  }) {
    final url = normalizeUrl(
      image,
      baseUrl: baseUrl,
    );

    if (url == null) {
      return placeholder ??
          const Center(
            child: Icon(Icons.image_not_supported_outlined),
          );
    }

    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return errorWidget ??
            const Center(
              child: Icon(Icons.broken_image_outlined),
            );
      },
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;

        return placeholder ??
            const Center(
              child: CircularProgressIndicator(),
            );
      },
    );
  }

  static bool isValidUrl(String? value) {
    if (value == null || value.trim().isEmpty) {
      return false;
    }

    final uri = Uri.tryParse(value.trim());

    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }
}
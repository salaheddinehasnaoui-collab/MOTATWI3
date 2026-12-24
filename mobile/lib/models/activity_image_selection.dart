import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

enum ActivityImageSelectionError { unsupportedFormat, empty, tooLarge }

class ActivityImageSelectionException implements Exception {
  final ActivityImageSelectionError reason;

  const ActivityImageSelectionException(this.reason);
}

class ActivityImageSelection {
  static const int maxBytes = 2 * 1024 * 1024;

  static const Set<String> _allowedExtensions = {'jpg', 'jpeg', 'png', 'webp'};
  static const Set<String> _allowedMimeTypes = {
    'image/jpeg',
    'image/png',
    'image/webp',
  };

  final XFile file;
  final Uint8List? webBytes;

  const ActivityImageSelection._({required this.file, required this.webBytes});

  static Future<ActivityImageSelection> fromXFile(
    XFile file, {
    bool? isWeb,
  }) async {
    final extension = file.name.split('.').last.toLowerCase();
    final mimeType = file.mimeType?.toLowerCase();
    if (!_allowedExtensions.contains(extension) &&
        !_allowedMimeTypes.contains(mimeType)) {
      throw const ActivityImageSelectionException(
        ActivityImageSelectionError.unsupportedFormat,
      );
    }

    final size = await file.length();
    if (size == 0) {
      throw const ActivityImageSelectionException(
        ActivityImageSelectionError.empty,
      );
    }
    if (size > maxBytes) {
      throw const ActivityImageSelectionException(
        ActivityImageSelectionError.tooLarge,
      );
    }

    final web = isWeb ?? kIsWeb;
    final bytes = web ? await file.readAsBytes() : null;
    final signature =
        bytes ??
        await file
            .openRead(0, 12)
            .fold<List<int>>(
              <int>[],
              (collected, chunk) => collected..addAll(chunk),
            );
    if (signature.isEmpty) {
      throw const ActivityImageSelectionException(
        ActivityImageSelectionError.empty,
      );
    }
    if (!_hasSupportedSignature(signature)) {
      throw const ActivityImageSelectionException(
        ActivityImageSelectionError.unsupportedFormat,
      );
    }
    if (bytes != null) {
      if (bytes.isEmpty) {
        throw const ActivityImageSelectionException(
          ActivityImageSelectionError.empty,
        );
      }
      if (bytes.length > maxBytes) {
        throw const ActivityImageSelectionException(
          ActivityImageSelectionError.tooLarge,
        );
      }
    }

    return ActivityImageSelection._(file: file, webBytes: bytes);
  }

  static bool _hasSupportedSignature(List<int> bytes) {
    bool matches(List<int> signature, int offset) {
      if (bytes.length < offset + signature.length) return false;
      for (var index = 0; index < signature.length; index++) {
        if (bytes[offset + index] != signature[index]) return false;
      }
      return true;
    }

    return matches([0xFF, 0xD8, 0xFF], 0) ||
        matches([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A], 0) ||
        (matches([0x52, 0x49, 0x46, 0x46], 0) &&
            matches([0x57, 0x45, 0x42, 0x50], 8));
  }
}

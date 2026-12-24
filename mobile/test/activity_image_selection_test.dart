import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/models/activity_image_selection.dart';

Uint8List jpegBytes(int length) {
  final bytes = Uint8List(length);
  bytes[0] = 0xFF;
  bytes[1] = 0xD8;
  bytes[2] = 0xFF;
  return bytes;
}

void main() {
  test('keeps one byte buffer for web preview and upload', () async {
    final file = XFile.fromData(
      jpegBytes(16),
      name: 'activity.jpg',
      mimeType: 'image/jpeg',
    );

    final selection = await ActivityImageSelection.fromXFile(file, isWeb: true);

    expect(selection.webBytes, isNotNull);
    expect(selection.webBytes, orderedEquals(jpegBytes(16)));
  });

  test('does not read image bytes into memory for native selection', () async {
    final file = XFile.fromData(
      jpegBytes(16),
      name: 'activity.jpg',
      mimeType: 'image/jpeg',
    );

    final selection = await ActivityImageSelection.fromXFile(
      file,
      isWeb: false,
    );

    expect(selection.webBytes, isNull);
  });

  test('rejects unsupported and oversized files before preview', () async {
    final unsupported = XFile.fromData(
      Uint8List.fromList([0, 1, 2, 3]),
      name: 'activity.gif',
      mimeType: 'image/gif',
    );
    final tooLarge = XFile.fromData(
      jpegBytes(ActivityImageSelection.maxBytes + 1),
      name: 'activity.jpg',
      mimeType: 'image/jpeg',
    );
    final invalidImage = XFile.fromData(
      Uint8List.fromList([0, 1, 2, 3]),
      name: 'broken.jpg',
      mimeType: 'image/jpeg',
    );

    await expectLater(
      ActivityImageSelection.fromXFile(unsupported, isWeb: true),
      throwsA(
        isA<ActivityImageSelectionException>().having(
          (error) => error.reason,
          'reason',
          ActivityImageSelectionError.unsupportedFormat,
        ),
      ),
    );
    await expectLater(
      ActivityImageSelection.fromXFile(tooLarge, isWeb: true),
      throwsA(
        isA<ActivityImageSelectionException>().having(
          (error) => error.reason,
          'reason',
          ActivityImageSelectionError.tooLarge,
        ),
      ),
    );
    await expectLater(
      ActivityImageSelection.fromXFile(invalidImage, isWeb: true),
      throwsA(
        isA<ActivityImageSelectionException>().having(
          (error) => error.reason,
          'reason',
          ActivityImageSelectionError.unsupportedFormat,
        ),
      ),
    );
  });

  test('rejects empty image files', () async {
    final empty = XFile.fromData(
      Uint8List(0),
      name: 'empty.png',
      mimeType: 'image/png',
    );

    await expectLater(
      ActivityImageSelection.fromXFile(empty, isWeb: true),
      throwsA(
        isA<ActivityImageSelectionException>().having(
          (error) => error.reason,
          'reason',
          ActivityImageSelectionError.empty,
        ),
      ),
    );
  });
}

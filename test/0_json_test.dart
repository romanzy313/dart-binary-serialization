import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:dart_binary_serialization/dart_binary_serialization.dart';

void main() {
  test('round-trips json', () {
    final photo = Photo(
      filename: 'example.jpg',
      metadata: const PhotoMetadata(width: 640, height: 480, isFavorite: true),
      edits: const [PhotoEditCrop(10, 20, 320, 240), PhotoEditRotate(45.5)],
      imageBytes: Uint8List.fromList([0xDE, 0xAD, 0xBE, 0xFF]),
    );

    final encoded = photo.toJsonBytes();
    final decoded = PhotoJson.fromJsonBytes(encoded);

    print("json encoded size: ${encoded.lengthInBytes}");
    expect(decoded, photo);
  });
}

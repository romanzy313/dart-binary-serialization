import 'dart:convert';
import 'dart:typed_data';

import 'package:dart_binary_serialization/src/0_json.dart';
import 'package:test/test.dart';

void main() {
  test('round-trips json', () {
    final photo = Photo(
      filename: 'example.jpg',
      metadata: const PhotoMetadata(width: 640, height: 480, isFavorite: true),
      edits: const [PhotoEditCrop(10, 20, 320, 240), PhotoEditRotate(45.5)],
      imageBytes: Uint8List.fromList([0xDE, 0xAD, 0xBE, 0xFF]),
    );

    final json = jsonDecode(jsonEncode(photo.toJson())) as Map<String, Object?>;
    final decoded = Photo.fromJson(json);

    expect(photo, decoded);

    expect(decoded.filename, photo.filename);
    expect(decoded.metadata.width, photo.metadata.width);
    expect(decoded.metadata.height, photo.metadata.height);
    expect(decoded.metadata.isFavorite, photo.metadata.isFavorite);
    expect(decoded.imageBytes, orderedEquals(photo.imageBytes));
    expect(decoded.edits, hasLength(2));
    final crop = decoded.edits[0] as PhotoEditCrop;
    expect((crop.x, crop.y, crop.width, crop.height), (10, 20, 320, 240));
    final rotate = decoded.edits[1] as PhotoEditRotate;
    expect(rotate.angle, 45.5);
  });
}

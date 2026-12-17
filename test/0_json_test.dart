import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:dart_binary_serialization/dart_binary_serialization.dart';

import 'helpers.dart';

void main() {
  test('round-trips json', () {
    final encoded = photo.toJsonBytes();
    final decoded = PhotoJson.fromJsonBytes(encoded);

    print("json encoded size: ${encoded.lengthInBytes}");
    expect(decoded, photo);
  });
}

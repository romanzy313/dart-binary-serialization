import 'package:test/test.dart';
import 'package:dart_binary_serialization/dart_binary_serialization.dart';

import 'helpers.dart';

void main() {
  test('round-trips JSON', () {
    final encoded = photo.toJsonBytes();
    final decoded = PhotoJson.fromJsonBytes(encoded);

    print("JSON encoded size: ${encoded.lengthInBytes}");
    expect(decoded, photo);
  });
}

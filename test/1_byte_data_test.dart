import 'package:dart_binary_serialization/src/1_byte_data.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  test('round-trips ByteData', () {
    final encoded = photo.toByteData();
    print('ByteData encoded size: ${encoded.lengthInBytes} bytes');

    final decoded = PhotoByteData.fromByteData(encoded);
    expect(decoded, photo);
  });
}

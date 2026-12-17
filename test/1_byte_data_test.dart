import 'dart:typed_data';

import 'package:dart_binary_serialization/src/1_byte_data.dart';
import 'package:test/test.dart';

import 'helpers.dart';

enum _TestTag { first, second }

void main() {
  test('writes and reads enum indices as 64-bit integers', () {
    final writer = Writer()
      ..writeEnum(_TestTag.first)
      ..writeEnum(_TestTag.second);
    final bytes = writer.takeBytes();
    expect(bytes.lengthInBytes, 16);
    final ints = Reader(bytes);
    expect([ints.readInt(), ints.readInt()], [0, 1]);

    final reader = Reader(bytes);
    expect(reader.readEnum(_TestTag.values), _TestTag.first);
    expect(reader.readEnum(_TestTag.values), _TestTag.second);
  });

  test('round-trips ByteData', () {
    final encoded = photo.toByteData();
    print('ByteData encoded size: ${encoded.lengthInBytes} bytes');

    final decoded = PhotoByteData.fromByteData(encoded);
    expect(decoded, photo);
  });

  test('rejects out-of-range writer values before modifying the buffer', () {
    final writer = Writer()..writeByte(42);
    for (final value in [-1, 0x100]) {
      expect(() => writer.writeByte(value), throwsFormatException);
    }
    for (final value in [-1, 0x100000000]) {
      expect(() => writer.writeLength(value), throwsFormatException);
    }
    expect(writer.takeBytes(), [42]);
  });

  test('rejects truncated binary input', () {
    final encoded = photo.toByteData();
    for (var length = 0; length < encoded.length; length++) {
      final truncated = Uint8List.sublistView(encoded, 0, length);
      expect(
        () => PhotoByteData.fromByteData(truncated),
        throwsFormatException,
      );
    }
  });

  test('rejects malformed UTF-8 filenames', () {
    final encoded = photo.toByteData()..[4] = 0xFF;
    expect(() => PhotoByteData.fromByteData(encoded), throwsFormatException);
  });

  test('rejects unknown edit tags', () {
    final encoded = photo.toByteData();
    final firstTagOffset = 4 + photo.filename.length + 8 + 8 + 1 + 4;
    encoded[firstTagOffset] = 0xFF;
    expect(
      () => PhotoByteData.fromByteData(encoded),
      throwsA(
        isA<FormatException>().having(
          (error) => error.offset,
          'offset',
          firstTagOffset,
        ),
      ),
    );
  });
}

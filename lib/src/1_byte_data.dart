import 'dart:convert';
import 'dart:typed_data';

import 'schema.dart';

export 'schema.dart';

extension PhotoByteData on Photo {
  static Photo fromByteData(Uint8List bytes) {
    final reader = Reader(bytes);
    final filename = utf8.decode(reader.readBytes());
    final metadata = _PhotoMetadataByteData.read(reader);
    final editCount = reader.readLength();
    return Photo(
      filename: filename,
      metadata: metadata,
      edits: [
        for (var i = 0; i < editCount; i++) _PhotoEditByteData.read(reader),
      ],
      imageBytes: reader.readBytes(),
    );
  }

  Uint8List toByteData() {
    final writer = Writer();
    writer.writeBytes(utf8.encode(filename));
    _PhotoMetadataByteData(metadata).write(writer);
    writer.writeLength(edits.length);
    for (final edit in edits) {
      _PhotoEditByteData(edit).write(writer);
    }
    writer.writeBytes(imageBytes);
    return writer.takeBytes();
  }
}

extension _PhotoMetadataByteData on PhotoMetadata {
  static PhotoMetadata read(Reader reader) => PhotoMetadata(
    width: reader.readInt(),
    height: reader.readInt(),
    isFavorite: reader.readByte() != 0,
  );

  void write(Writer writer) {
    writer.writeInt(width);
    writer.writeInt(height);
    writer.writeByte(isFavorite ? 1 : 0);
  }
}

enum _EditTag { crop, rotate }

extension _PhotoEditByteData on PhotoEdit {
  static PhotoEdit read(Reader reader) =>
      switch (reader.readEnum(_EditTag.values)) {
        _EditTag.crop => PhotoEditCrop(
          reader.readInt(),
          reader.readInt(),
          reader.readInt(),
          reader.readInt(),
        ),
        _EditTag.rotate => PhotoEditRotate(reader.readDouble()),
      };

  void write(Writer writer) {
    switch (this) {
      case PhotoEditCrop(:final x, :final y, :final width, :final height):
        writer.writeEnum(_EditTag.crop);
        writer.writeInt(x);
        writer.writeInt(y);
        writer.writeInt(width);
        writer.writeInt(height);
      case PhotoEditRotate(:final angle):
        writer.writeEnum(_EditTag.rotate);
        writer.writeDouble(angle);
    }
  }
}

class Writer {
  final _bytes = BytesBuilder(copy: false);

  /// Returns the bytes currently contained in this writer and clears it.
  Uint8List takeBytes() => _bytes.takeBytes();

  void writeByte(int value) {
    if (value < 0 || value > 0xFF) {
      throw FormatException('writeByte value out of range: $value');
    }
    _bytes.addByte(value);
  }

  void writeEnum<T extends Enum>(T value) => writeInt(value.index);

  // ByteData uses big-endian byte order by default.
  void writeLength(int value) {
    if (value < 0 || value > 0xFFFFFFFF) {
      throw FormatException('writeLength value out of range: $value');
    }
    _add(ByteData(4)..setUint32(0, value));
  }

  void writeInt(int value) => _add(ByteData(8)..setInt64(0, value));
  void writeDouble(double value) => _add(ByteData(8)..setFloat64(0, value));

  void writeBytes(Uint8List value) {
    writeLength(value.length);
    _bytes.add(value);
  }

  void _add(ByteData data) => _bytes.add(Uint8List.sublistView(data));
}

class Reader {
  final ByteData _data;
  int _offset = 0;

  new(Uint8List bytes) : _data = ByteData.sublistView(bytes);

  T _safe<T>(String operation, T Function() readFn) {
    final offset = _offset;
    try {
      return readFn();
    } on RangeError catch (error, stack) {
      _offset = offset;
      Error.throwWithStackTrace(
        FormatException('$operation failed: $error', null, offset),
        stack,
      );
    }
  }

  int readByte() => _safe('readByte', () => _data.getUint8(_advance(1)));

  T readEnum<T extends Enum>(List<T> values) {
    final offset = _offset;
    final index = readInt();
    if (index >= 0 && index < values.length) return values[index];
    _offset = offset;
    throw FormatException('Unknown enum index: $index', null, offset);
  }

  int readLength() => _safe('readLength', () => _data.getUint32(_advance(4)));
  int readInt() => _safe('readInt', () => _data.getInt64(_advance(8)));
  double readDouble() =>
      _safe('readDouble', () => _data.getFloat64(_advance(8)));

  Uint8List readBytes() => _safe('readBytes', () {
    final length = _data.getUint32(_advance(4));
    final start = _advance(length);
    return Uint8List.fromList(Uint8List.sublistView(_data, start, _offset));
  });

  int _advance(int length) {
    final start = _offset;
    _offset += length;
    return start;
  }
}

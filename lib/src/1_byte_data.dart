import 'dart:convert';
import 'dart:typed_data';

import 'schema.dart';

export 'schema.dart';

extension PhotoByteData on Photo {
  static Photo fromByteData(Uint8List bytes) {
    final reader = _Reader(bytes);
    return Photo(
      filename: utf8.decode(reader.readBytes()),
      metadata: _PhotoMetadataByteData.read(reader),
      edits: List.generate(
        reader.readLength(),
        (_) => _PhotoEditByteData.read(reader),
      ),
      imageBytes: reader.readBytes(),
    );
  }

  Uint8List toByteData() {
    final writer = _Writer();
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
  static PhotoMetadata read(_Reader reader) => PhotoMetadata(
    width: reader.readInt(),
    height: reader.readInt(),
    isFavorite: reader.readByte() != 0,
  );

  void write(_Writer writer) {
    writer.writeInt(width);
    writer.writeInt(height);
    writer.writeByte(isFavorite ? 1 : 0);
  }
}

enum _EditTag { crop, rotate }

extension _PhotoEditByteData on PhotoEdit {
  static PhotoEdit read(_Reader reader) =>
      switch (_EditTag.values[reader.readByte()]) {
        _EditTag.crop => PhotoEditCrop(
          reader.readInt(),
          reader.readInt(),
          reader.readInt(),
          reader.readInt(),
        ),
        _EditTag.rotate => PhotoEditRotate(reader.readDouble()),
      };

  void write(_Writer writer) {
    switch (this) {
      case PhotoEditCrop(:final x, :final y, :final width, :final height):
        writer.writeByte(_EditTag.crop.index);
        writer.writeInt(x);
        writer.writeInt(y);
        writer.writeInt(width);
        writer.writeInt(height);
      case PhotoEditRotate(:final angle):
        writer.writeByte(_EditTag.rotate.index);
        writer.writeDouble(angle);
    }
  }
}

class _Writer {
  final _bytes = BytesBuilder(copy: false);

  /// Returns the bytes currently contained in this write and clears it.
  Uint8List takeBytes() => _bytes.takeBytes();

  void writeByte(int value) => _bytes.addByte(value);

  // ByteData uses big-endian byte order by default.
  void writeLength(int value) => _add(ByteData(4)..setUint32(0, value));
  void writeInt(int value) => _add(ByteData(8)..setInt64(0, value));
  void writeDouble(double value) => _add(ByteData(8)..setFloat64(0, value));

  void writeBytes(Uint8List value) {
    writeLength(value.length);
    _bytes.add(value);
  }

  void _add(ByteData data) => _bytes.add(Uint8List.sublistView(data));
}

class _Reader {
  final ByteData _data;
  int _offset = 0;

  _Reader(Uint8List bytes) : _data = ByteData.sublistView(bytes);

  int readByte() => _data.getUint8(_advance(1));
  int readLength() => _data.getUint32(_advance(4));
  int readInt() => _data.getInt64(_advance(8));
  double readDouble() => _data.getFloat64(_advance(8));

  Uint8List readBytes() {
    final length = readLength();
    final start = _advance(length);
    return Uint8List.fromList(Uint8List.sublistView(_data, start, _offset));
  }

  int _advance(int length) {
    final start = _offset;
    _offset += length;
    return start;
  }
}

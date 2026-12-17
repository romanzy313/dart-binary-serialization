import 'dart:convert';
import 'dart:typed_data';

import 'schema.dart';

class JsonBinaryConverter {
  const JsonBinaryConverter();

  static Uint8List encode(Object value) {
    final jsonString = jsonEncode(value);
    return Uint8List.fromList(utf8.encode(jsonString));
  }

  static T decode<T>(Uint8List bytes) {
    final jsonString = utf8.decode(bytes);
    return jsonDecode(jsonString) as T;
  }
}

extension PhotoJson on Photo {
  static Photo fromJson(Map<String, Object?> json) => Photo(
    filename: json['filename'] as String,
    metadata: PhotoMetadataJson.fromJson(
      json['metadata'] as Map<String, Object?>,
    ),
    edits: (json['edits'] as List<Object?>)
        .map((edit) => PhotoEditJson.fromJson(edit as Map<String, Object?>))
        .toList(),
    imageBytes: base64Decode(json['imageBytes'] as String),
  );

  static Photo fromJsonBytes(Uint8List bytes) =>
      fromJson(JsonBinaryConverter.decode(bytes));

  Map<String, Object?> toJson() => {
    'filename': filename,
    'metadata': metadata.toJson(),
    'edits': edits.map((edit) => edit.toJson()).toList(),
    'imageBytes': base64Encode(imageBytes),
  };

  Uint8List toJsonBytes() => JsonBinaryConverter.encode(toJson());
}

extension PhotoMetadataJson on PhotoMetadata {
  static PhotoMetadata fromJson(Map<String, Object?> json) => PhotoMetadata(
    width: json['width'] as int,
    height: json['height'] as int,
    isFavorite: json['isFavorite'] as bool,
  );

  Map<String, Object?> toJson() => {
    'width': width,
    'height': height,
    'isFavorite': isFavorite,
  };
}

extension PhotoEditJson on PhotoEdit {
  static PhotoEdit fromJson(Map<String, Object?> json) =>
      switch (json['type'] as String) {
        'crop' => PhotoEditCrop(
          json['x'] as int,
          json['y'] as int,
          json['width'] as int,
          json['height'] as int,
        ),
        'rotate' => PhotoEditRotate(json['angle'] as double),
        final type => throw FormatException('Unknown photo edit type: $type'),
      };

  Map<String, Object?> toJson() => switch (this) {
    PhotoEditCrop(:final x, :final y, :final width, :final height) => {
      'type': 'crop',
      'x': x,
      'y': y,
      'width': width,
      'height': height,
    },
    PhotoEditRotate(:final angle) => {'type': 'rotate', 'angle': angle},
  };
}

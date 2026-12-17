/// Unsafe json method of serialization

import 'dart:convert';
import 'dart:typed_data';

class Photo {
  final String filename;
  final PhotoMetadata metadata;
  final List<PhotoEdit> edits;
  final Uint8List imageBytes;

  const new({
    required this.filename,
    required this.metadata,
    required this.edits,
    required this.imageBytes,
  });

  factory Photo.fromJson(Map<String, Object?> json) => Photo(
    filename: json['filename'] as String,
    metadata: PhotoMetadata.fromJson(json['metadata'] as Map<String, Object?>),
    edits: (json['edits'] as List<Object?>)
        .map((edit) => PhotoEdit.fromJson(edit as Map<String, Object?>))
        .toList(),
    imageBytes: base64Decode(json['imageBytes'] as String),
  );

  Map<String, Object?> toJson() => {
    'filename': filename,
    'metadata': metadata.toJson(),
    'edits': edits.map((edit) => edit.toJson()).toList(),
    'imageBytes': base64Encode(imageBytes),
  };
}

class PhotoMetadata {
  final int width;
  final int height;
  final bool isFavorite;

  const new({
    required this.width,
    required this.height,
    required this.isFavorite,
  });

  factory PhotoMetadata.fromJson(Map<String, Object?> json) => PhotoMetadata(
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

sealed class PhotoEdit {
  const new();

  factory PhotoEdit.fromJson(Map<String, Object?> json) =>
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

final class PhotoEditCrop extends PhotoEdit {
  final int x, y, width, height;

  const new(this.x, this.y, this.width, this.height);
}

final class PhotoEditRotate extends PhotoEdit {
  final double angle;

  const new(this.angle);
}

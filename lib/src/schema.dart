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

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Photo &&
          other.runtimeType == runtimeType &&
          filename == other.filename &&
          metadata == other.metadata &&
          _listEquals(edits, other.edits) &&
          _listEquals(imageBytes, other.imageBytes);

  @override
  int get hashCode => Object.hash(
    filename,
    metadata,
    Object.hashAll(edits),
    Object.hashAll(imageBytes),
  );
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

  @override
  bool operator ==(Object other) =>
      other is PhotoMetadata &&
      other.runtimeType == runtimeType &&
      width == other.width &&
      height == other.height &&
      isFavorite == other.isFavorite;

  @override
  int get hashCode => Object.hash(width, height, isFavorite);
}

sealed class PhotoEdit {
  const new();

  @override
  bool operator ==(Object other);

  @override
  int get hashCode;
}

final class PhotoEditCrop extends PhotoEdit {
  final int x, y, width, height;

  const new(this.x, this.y, this.width, this.height);

  @override
  bool operator ==(Object other) =>
      other is PhotoEditCrop &&
      x == other.x &&
      y == other.y &&
      width == other.width &&
      height == other.height;

  @override
  int get hashCode => Object.hash(PhotoEditCrop, x, y, width, height);
}

final class PhotoEditRotate extends PhotoEdit {
  final double angle;

  const new(this.angle);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PhotoEditRotate && angle == other.angle;

  @override
  int get hashCode => Object.hash(PhotoEditRotate, angle);
}

bool _listEquals<T>(List<T> first, List<T> second) {
  if (identical(first, second)) return true;
  if (first.length != second.length) return false;
  for (var index = 0; index < first.length; index++) {
    if (first[index] != second[index]) return false;
  }
  return true;
}

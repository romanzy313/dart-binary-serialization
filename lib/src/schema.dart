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
}

sealed class PhotoEdit {
  const new();
}

final class PhotoEditCrop extends PhotoEdit {
  final int x, y, width, height;

  const new(this.x, this.y, this.width, this.height);
}

final class PhotoEditRotate extends PhotoEdit {
  final double angle;

  const new(this.angle);
}

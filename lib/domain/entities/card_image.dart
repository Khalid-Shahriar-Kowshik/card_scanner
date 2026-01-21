import 'package:equatable/equatable.dart';
import '../enums/enums.dart';

/// Represents an image of a business card (front or back).
///
/// Images are stored locally and referenced by path.
/// This entity contains metadata about the image.
class CardImage extends Equatable {
  /// Unique identifier
  final String id;

  /// Which side of the card this image represents
  final CardSide side;

  /// Local file path to the image
  final String filePath;

  /// Image width in pixels
  final int width;

  /// Image height in pixels
  final int height;

  /// File size in bytes
  final int fileSize;

  /// When the image was captured
  final DateTime capturedAt;

  /// Path to thumbnail (for list views)
  final String? thumbnailPath;

  const CardImage({
    required this.id,
    required this.side,
    required this.filePath,
    required this.width,
    required this.height,
    required this.fileSize,
    required this.capturedAt,
    this.thumbnailPath,
  });

  /// Returns the aspect ratio (width / height)
  double get aspectRatio => width / height;

  /// Returns true if this is a landscape orientation
  bool get isLandscape => aspectRatio > 1.0;

  /// Alias for filePath - for compatibility
  String get originalPath => filePath;

  /// Returns a formatted file size string
  String get formattedFileSize {
    if (fileSize < 1024) return '$fileSize B';
    if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    }
    return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  CardImage copyWith({
    String? id,
    CardSide? side,
    String? filePath,
    int? width,
    int? height,
    int? fileSize,
    DateTime? capturedAt,
    String? thumbnailPath,
  }) {
    return CardImage(
      id: id ?? this.id,
      side: side ?? this.side,
      filePath: filePath ?? this.filePath,
      width: width ?? this.width,
      height: height ?? this.height,
      fileSize: fileSize ?? this.fileSize,
      capturedAt: capturedAt ?? this.capturedAt,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
    );
  }

  @override
  List<Object?> get props => [
    id,
    side,
    filePath,
    width,
    height,
    fileSize,
    capturedAt,
    thumbnailPath,
  ];
}

import 'dart:io';
import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/entities.dart';
import '../enums/enums.dart';

/// Repository interface for image storage operations.
///
/// Handles saving, loading, and managing card images on the local filesystem.
/// Images are stored in the app's document directory with organized folders.
abstract class ImageRepository {
  /// Save an image and return the CardImage entity
  Future<Either<Failure, CardImage>> saveImage({
    required Uint8List imageBytes,
    required CardSide side,
    required String cardId,
  });

  /// Save image from file path
  Future<Either<Failure, CardImage>> saveImageFromFile({
    required File file,
    required CardSide side,
    required String cardId,
  });

  /// Load image file by path
  Future<Either<Failure, File>> loadImage(String filePath);

  /// Load image bytes
  Future<Either<Failure, Uint8List>> loadImageBytes(String filePath);

  /// Generate and save thumbnail
  Future<Either<Failure, String>> generateThumbnail({
    required String imagePath,
    required String cardId,
    int maxWidth = 200,
    int maxHeight = 200,
  });

  /// Delete image file
  Future<Either<Failure, void>> deleteImage(String filePath);

  /// Delete all images for a card
  Future<Either<Failure, void>> deleteCardImages(String cardId);

  /// Get storage usage in bytes
  Future<Either<Failure, int>> getStorageUsage();

  /// Clean up orphaned images (not referenced by any card)
  Future<Either<Failure, int>> cleanupOrphanedImages(List<String> validCardIds);

  /// Check if image exists
  Future<bool> imageExists(String filePath);
}

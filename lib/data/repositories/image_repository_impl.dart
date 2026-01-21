import 'dart:io';
import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import 'package:image/image.dart' as img;

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/entities.dart';
import '../../../domain/enums/enums.dart';
import '../../../domain/repositories/image_repository.dart';

/// Implementation of ImageRepository for local file storage.
class ImageRepositoryImpl implements ImageRepository {
  final _uuid = const Uuid();
  Directory? _imagesDir;
  Directory? _thumbnailsDir;

  /// Initialize storage directories
  Future<void> _ensureDirectories() async {
    if (_imagesDir != null && _thumbnailsDir != null) return;

    final appDir = await getApplicationDocumentsDirectory();
    _imagesDir = Directory(p.join(appDir.path, AppConstants.imagesFolder));
    _thumbnailsDir = Directory(
      p.join(appDir.path, AppConstants.thumbnailsFolder),
    );

    if (!await _imagesDir!.exists()) {
      await _imagesDir!.create(recursive: true);
    }
    if (!await _thumbnailsDir!.exists()) {
      await _thumbnailsDir!.create(recursive: true);
    }
  }

  @override
  Future<Either<Failure, CardImage>> saveImage({
    required Uint8List imageBytes,
    required CardSide side,
    required String cardId,
  }) async {
    try {
      await _ensureDirectories();

      // Validate size
      if (imageBytes.length > AppConstants.maxImageSizeBytes) {
        return Left(
          ImageFailure.sizeTooLarge(
            AppConstants.maxImageSizeBytes ~/ (1024 * 1024),
          ),
        );
      }

      // Generate filename
      final imageId = _uuid.v4();
      final filename = '${cardId}_${side.name}_$imageId.jpg';
      final filePath = p.join(_imagesDir!.path, filename);

      // Save image
      final file = File(filePath);
      await file.writeAsBytes(imageBytes);

      // Get image dimensions
      final decodedImage = img.decodeImage(imageBytes);
      final width = decodedImage?.width ?? 0;
      final height = decodedImage?.height ?? 0;

      // Generate thumbnail
      final thumbnailResult = await generateThumbnail(
        imagePath: filePath,
        cardId: cardId,
      );
      String? thumbnailPath;
      thumbnailResult.fold((failure) => null, (path) => thumbnailPath = path);

      return Right(
        CardImage(
          id: imageId,
          side: side,
          filePath: filePath,
          width: width,
          height: height,
          fileSize: imageBytes.length,
          capturedAt: DateTime.now(),
          thumbnailPath: thumbnailPath,
        ),
      );
    } catch (e, stack) {
      return Left(
        ImageFailure(
          message: 'Failed to save image: ${e.toString()}',
          originalError: e,
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, CardImage>> saveImageFromFile({
    required File file,
    required CardSide side,
    required String cardId,
  }) async {
    try {
      if (!await file.exists()) {
        return Left(ImageFailure.notFound(file.path));
      }

      final bytes = await file.readAsBytes();
      return saveImage(imageBytes: bytes, side: side, cardId: cardId);
    } catch (e, stack) {
      return Left(
        ImageFailure(
          message: 'Failed to save image from file',
          originalError: e,
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, File>> loadImage(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return Left(ImageFailure.notFound(filePath));
      }
      return Right(file);
    } catch (e, stack) {
      return Left(
        ImageFailure(
          message: 'Failed to load image',
          originalError: e,
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Uint8List>> loadImageBytes(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return Left(ImageFailure.notFound(filePath));
      }
      final bytes = await file.readAsBytes();
      return Right(bytes);
    } catch (e, stack) {
      return Left(
        ImageFailure(
          message: 'Failed to load image bytes',
          originalError: e,
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, String>> generateThumbnail({
    required String imagePath,
    required String cardId,
    int maxWidth = AppConstants.thumbnailMaxWidth,
    int maxHeight = AppConstants.thumbnailMaxHeight,
  }) async {
    try {
      await _ensureDirectories();

      final file = File(imagePath);
      if (!await file.exists()) {
        return Left(ImageFailure.notFound(imagePath));
      }

      // Read and decode image
      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);

      if (image == null) {
        return Left(ImageFailure.invalidFormat());
      }

      // Resize maintaining aspect ratio
      final thumbnail = img.copyResize(
        image,
        width: image.width > image.height ? maxWidth : null,
        height: image.height >= image.width ? maxHeight : null,
      );

      // Encode as JPEG
      final thumbnailBytes = img.encodeJpg(
        thumbnail,
        quality: AppConstants.thumbnailQuality,
      );

      // Save thumbnail
      final thumbnailName = 'thumb_${p.basename(imagePath)}';
      final thumbnailPath = p.join(_thumbnailsDir!.path, thumbnailName);

      final thumbnailFile = File(thumbnailPath);
      await thumbnailFile.writeAsBytes(thumbnailBytes);

      return Right(thumbnailPath);
    } catch (e, stack) {
      return Left(
        ImageFailure(
          message: 'Failed to generate thumbnail',
          originalError: e,
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> deleteImage(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
      return const Right(null);
    } catch (e, stack) {
      return Left(
        ImageFailure(
          message: 'Failed to delete image',
          originalError: e,
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> deleteCardImages(String cardId) async {
    try {
      await _ensureDirectories();

      // Delete images
      final imageFiles = _imagesDir!.listSync().whereType<File>();
      for (final file in imageFiles) {
        if (p.basename(file.path).startsWith(cardId)) {
          await file.delete();
        }
      }

      // Delete thumbnails
      final thumbFiles = _thumbnailsDir!.listSync().whereType<File>();
      for (final file in thumbFiles) {
        if (p.basename(file.path).contains(cardId)) {
          await file.delete();
        }
      }

      return const Right(null);
    } catch (e, stack) {
      return Left(
        ImageFailure(
          message: 'Failed to delete card images',
          originalError: e,
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, int>> getStorageUsage() async {
    try {
      await _ensureDirectories();

      int totalSize = 0;

      // Count images
      final imageFiles = _imagesDir!.listSync().whereType<File>();
      for (final file in imageFiles) {
        totalSize += await file.length();
      }

      // Count thumbnails
      final thumbFiles = _thumbnailsDir!.listSync().whereType<File>();
      for (final file in thumbFiles) {
        totalSize += await file.length();
      }

      return Right(totalSize);
    } catch (e, stack) {
      return Left(
        ImageFailure(
          message: 'Failed to calculate storage usage',
          originalError: e,
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, int>> cleanupOrphanedImages(
    List<String> validCardIds,
  ) async {
    try {
      await _ensureDirectories();

      int deletedCount = 0;

      // Check images
      final imageFiles = _imagesDir!.listSync().whereType<File>();
      for (final file in imageFiles) {
        final filename = p.basename(file.path);
        final belongsToValidCard = validCardIds.any(
          (id) => filename.startsWith(id),
        );

        if (!belongsToValidCard) {
          await file.delete();
          deletedCount++;
        }
      }

      // Check thumbnails
      final thumbFiles = _thumbnailsDir!.listSync().whereType<File>();
      for (final file in thumbFiles) {
        final filename = p.basename(file.path);
        final belongsToValidCard = validCardIds.any(
          (id) => filename.contains(id),
        );

        if (!belongsToValidCard) {
          await file.delete();
          deletedCount++;
        }
      }

      return Right(deletedCount);
    } catch (e, stack) {
      return Left(
        ImageFailure(
          message: 'Failed to cleanup orphaned images',
          originalError: e,
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<bool> imageExists(String filePath) async {
    return File(filePath).exists();
  }
}

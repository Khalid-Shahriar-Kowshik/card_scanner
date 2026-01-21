import 'package:equatable/equatable.dart';

/// Base failure class for all domain-level errors.
///
/// Following functional error handling pattern - we use Either<Failure, T>
/// instead of throwing exceptions. This makes error handling explicit.
abstract class Failure extends Equatable {
  final String message;
  final String? code;
  final dynamic originalError;
  final StackTrace? stackTrace;

  const Failure({
    required this.message,
    this.code,
    this.originalError,
    this.stackTrace,
  });

  @override
  List<Object?> get props => [message, code];

  @override
  String toString() =>
      '$runtimeType: $message${code != null ? ' [$code]' : ''}';
}

/// Database operation failures
class DatabaseFailure extends Failure {
  const DatabaseFailure({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory DatabaseFailure.notFound(String entity, String id) => DatabaseFailure(
    message: '$entity with id "$id" not found',
    code: 'NOT_FOUND',
  );

  factory DatabaseFailure.saveFailed(String entity) =>
      DatabaseFailure(message: 'Failed to save $entity', code: 'SAVE_FAILED');

  factory DatabaseFailure.deleteFailed(String entity) => DatabaseFailure(
    message: 'Failed to delete $entity',
    code: 'DELETE_FAILED',
  );

  factory DatabaseFailure.queryFailed(String operation) => DatabaseFailure(
    message: 'Database query failed: $operation',
    code: 'QUERY_FAILED',
  );
}

/// OCR processing failures
class OcrFailure extends Failure {
  const OcrFailure({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory OcrFailure.processingFailed() => const OcrFailure(
    message: 'Failed to process image for text extraction',
    code: 'PROCESSING_FAILED',
  );

  factory OcrFailure.noTextFound() =>
      const OcrFailure(message: 'No text found in image', code: 'NO_TEXT');

  factory OcrFailure.unsupportedLanguage(String language) => OcrFailure(
    message: 'Language "$language" is not supported for OCR',
    code: 'UNSUPPORTED_LANGUAGE',
  );

  factory OcrFailure.imageLoadFailed() => const OcrFailure(
    message: 'Failed to load image for OCR processing',
    code: 'IMAGE_LOAD_FAILED',
  );

  factory OcrFailure.engineNotAvailable() => const OcrFailure(
    message: 'OCR engine is not available on this device',
    code: 'ENGINE_NOT_AVAILABLE',
  );
}

/// Field classification failures
class ClassificationFailure extends Failure {
  const ClassificationFailure({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory ClassificationFailure.noFieldsExtracted() =>
      const ClassificationFailure(
        message: 'Could not extract any fields from the text',
        code: 'NO_FIELDS',
      );

  factory ClassificationFailure.invalidFieldValue(String field, String value) =>
      ClassificationFailure(
        message: 'Invalid value "$value" for field type $field',
        code: 'INVALID_VALUE',
      );
}

/// Image storage failures
class ImageFailure extends Failure {
  const ImageFailure({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory ImageFailure.saveFailed() =>
      const ImageFailure(message: 'Failed to save image', code: 'SAVE_FAILED');

  factory ImageFailure.loadFailed(String path) => ImageFailure(
    message: 'Failed to load image from: $path',
    code: 'LOAD_FAILED',
  );

  factory ImageFailure.notFound(String path) =>
      ImageFailure(message: 'Image not found at: $path', code: 'NOT_FOUND');

  factory ImageFailure.invalidFormat() => const ImageFailure(
    message: 'Invalid or unsupported image format',
    code: 'INVALID_FORMAT',
  );

  factory ImageFailure.sizeTooLarge(int maxSizeMb) => ImageFailure(
    message: 'Image exceeds maximum size of $maxSizeMb MB',
    code: 'SIZE_TOO_LARGE',
  );
}

/// Camera and capture failures
class CameraFailure extends Failure {
  const CameraFailure({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory CameraFailure.notAvailable() => const CameraFailure(
    message: 'Camera is not available',
    code: 'NOT_AVAILABLE',
  );

  factory CameraFailure.permissionDenied() => const CameraFailure(
    message: 'Camera permission was denied',
    code: 'PERMISSION_DENIED',
  );

  factory CameraFailure.captureFailed() => const CameraFailure(
    message: 'Failed to capture image',
    code: 'CAPTURE_FAILED',
  );
}

/// Permission failures
class PermissionFailure extends Failure {
  const PermissionFailure({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory PermissionFailure.camera() => const PermissionFailure(
    message: 'Camera permission is required to scan cards',
    code: 'CAMERA',
  );

  factory PermissionFailure.storage() => const PermissionFailure(
    message: 'Storage permission is required to save cards',
    code: 'STORAGE',
  );
}

/// Unexpected/unknown failures
class UnexpectedFailure extends Failure {
  const UnexpectedFailure({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory UnexpectedFailure.fromException(dynamic error, [StackTrace? stack]) =>
      UnexpectedFailure(
        message: error.toString(),
        code: 'UNEXPECTED',
        originalError: error,
        stackTrace: stack,
      );
}

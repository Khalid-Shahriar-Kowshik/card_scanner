/// Custom exceptions for the application.
///
/// These are thrown internally and converted to Failures at the boundary.
library;

class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic cause;

  const AppException(this.message, {this.code, this.cause});

  @override
  String toString() =>
      'AppException: $message${code != null ? ' [$code]' : ''}';
}

class DatabaseException extends AppException {
  const DatabaseException(super.message, {super.code, super.cause});
}

class OcrException extends AppException {
  const OcrException(super.message, {super.code, super.cause});
}

class ImageException extends AppException {
  const ImageException(super.message, {super.code, super.cause});
}

class CameraException extends AppException {
  const CameraException(super.message, {super.code, super.cause});
}

class ValidationException extends AppException {
  final Map<String, String>? fieldErrors;

  const ValidationException(
    super.message, {
    super.code,
    super.cause,
    this.fieldErrors,
  });
}

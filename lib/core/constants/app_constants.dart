/// Application-wide constants
class AppConstants {
  AppConstants._();

  // ============ App Info ============
  static const appName = 'Card Scanner';
  static const appVersion = '1.0.0';

  // ============ Storage ============
  static const databaseName = 'card_scanner.db';
  static const databaseVersion = 1;
  static const imagesFolder = 'card_images';
  static const thumbnailsFolder = 'thumbnails';

  // ============ Image Processing ============
  static const maxImageSizeBytes = 10 * 1024 * 1024; // 10 MB
  static const thumbnailMaxWidth = 200;
  static const thumbnailMaxHeight = 200;
  static const jpegQuality = 85;
  static const thumbnailQuality = 70;

  // ============ OCR ============
  static const ocrTimeout = Duration(seconds: 30);
  static const minTextConfidence = 0.3; // Minimum confidence to include text
  static const minFieldConfidence = 0.4; // Minimum confidence for a field

  // ============ UI ============
  static const animationDuration = Duration(milliseconds: 300);
  static const animationDurationFast = Duration(milliseconds: 150);
  static const animationDurationSlow = Duration(milliseconds: 500);
  static const cardListPageSize = 20;
  static const searchDebounceMs = 300;

  // ============ Camera ============
  static const cameraResolution =
      'high'; // low, medium, high, veryHigh, ultraHigh, max
  static const cameraAspectRatio = 16 / 9;
  static const cardAspectRatio = 1.75; // Standard business card ~3.5" x 2"

  // ============ Validation ============
  static const maxTitleLength = 100;
  static const maxNotesLength = 1000;
  static const maxTagLength = 30;
  static const maxTagCount = 10;
  static const maxFieldValueLength = 500;
}

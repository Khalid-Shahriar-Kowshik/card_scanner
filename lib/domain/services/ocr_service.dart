import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/extraction_result.dart';
import '../enums/enums.dart';

/// Service interface for OCR (Optical Character Recognition) operations.
///
/// This defines the contract for text extraction from images.
/// The implementation uses Google ML Kit as primary engine.
///
/// ## OCR Pipeline Overview
///
/// ```
/// Image → Preprocess → OCR Engine → Text Blocks → Layout Analysis → Result
/// ```
///
/// 1. **Preprocessing**: Deskew, crop, enhance contrast, denoise
/// 2. **OCR Engine**: ML Kit Text Recognition (supports Latin, Devanagari, Bengali)
/// 3. **Layout Analysis**: Group text by position, estimate font sizes
/// 4. **Result**: Structured TextBlocks with bounding boxes
abstract class OcrService {
  /// Process an image and extract text blocks.
  ///
  /// [imagePath] - Path to the image file
  /// [side] - Which side of the card (front/back)
  /// [preprocessingEnabled] - Whether to apply image preprocessing
  /// [preferredLanguages] - Hint for expected languages (improves accuracy)
  Future<Either<Failure, ExtractionResult>> processImage({
    required String imagePath,
    required CardSide side,
    bool preprocessingEnabled = true,
    List<DetectedLanguage>? preferredLanguages,
  });

  /// Process image from bytes (for camera capture)
  Future<Either<Failure, ExtractionResult>> processImageBytes({
    required List<int> imageBytes,
    required CardSide side,
    bool preprocessingEnabled = true,
  });

  /// Process image from File object
  Future<Either<Failure, ExtractionResult>> processFile({
    required File file,
    required CardSide side,
    bool preprocessingEnabled = true,
  });

  /// Detect the primary language in an image
  Future<Either<Failure, DetectedLanguage>> detectLanguage(String imagePath);

  /// Check if OCR service is available and ready
  Future<bool> isAvailable();

  /// Get supported scripts/languages
  List<DetectedLanguage> get supportedLanguages;
}

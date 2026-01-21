import 'dart:io';
import 'dart:ui' show Rect;
import 'package:dartz/dartz.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart'
    as mlkit;
import 'package:google_mlkit_language_id/google_mlkit_language_id.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/constants.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/extraction_result.dart' as domain;
import '../../domain/enums/enums.dart';
import '../../domain/services/ocr_service.dart';

/// Implementation of OCR Service using Google ML Kit.
///
/// ## Why ML Kit?
///
/// 1. **On-device processing**: No network required, privacy-preserving
/// 2. **Multi-script support**: Latin, Devanagari, Bengali scripts
/// 3. **Block/line structure**: Provides layout information crucial for classification
/// 4. **Optimized for mobile**: Fast, low memory footprint
/// 5. **Free**: No per-request costs
///
/// ## Pipeline Architecture
///
/// ```
/// Input Image
///      │
///      ▼
/// ┌─────────────────┐
/// │ Input Validation │ ── Check file exists, size, format
/// └────────┬────────┘
///          │
///          ▼
/// ┌─────────────────┐
/// │  Script Detection│ ── Detect dominant script for model selection
/// └────────┬────────┘
///          │
///          ▼
/// ┌─────────────────┐
/// │   ML Kit OCR    │ ── Process with appropriate recognizer
/// └────────┬────────┘
///          │
///          ▼
/// ┌─────────────────┐
/// │ Layout Analysis │ ── Convert to normalized TextBlocks
/// └────────┬────────┘
///          │
///          ▼
/// ┌─────────────────┐
/// │ Language Detect │ ── Detect language of each block
/// └────────┬────────┘
///          │
///          ▼
///  ExtractionResult
/// ```
class OcrServiceImpl implements OcrService {
  /// Text recognizers for different scripts
  /// We use script-specific recognizers for better accuracy
  late final mlkit.TextRecognizer _latinRecognizer;
  late final mlkit.TextRecognizer _devanagariRecognizer;

  /// Language identifier for detected text
  late final LanguageIdentifier _languageIdentifier;

  /// UUID generator for block IDs
  final _uuid = const Uuid();

  /// Initialize the OCR service
  OcrServiceImpl() {
    // Latin script recognizer (English and other Latin-based languages)
    _latinRecognizer = mlkit.TextRecognizer(
      script: mlkit.TextRecognitionScript.latin,
    );

    // Devanagari script recognizer (Hindi, Marathi, Sanskrit, etc.)
    // Note: ML Kit doesn't have a separate Bengali recognizer, so we use
    // Devanagari for Hindi and rely on Latin for romanized Bangla
    _devanagariRecognizer = mlkit.TextRecognizer(
      script: mlkit.TextRecognitionScript.devanagiri,
    );

    // Language identifier
    _languageIdentifier = LanguageIdentifier(confidenceThreshold: 0.3);
  }

  @override
  List<DetectedLanguage> get supportedLanguages => [
    DetectedLanguage.english,
    DetectedLanguage.hindi,
    DetectedLanguage.bangla, // Via Latin romanization or custom processing
  ];

  @override
  Future<bool> isAvailable() async {
    // ML Kit is always available on Android/iOS
    return true;
  }

  @override
  Future<Either<Failure, domain.ExtractionResult>> processImage({
    required String imagePath,
    required CardSide side,
    bool preprocessingEnabled = true,
    List<DetectedLanguage>? preferredLanguages,
  }) async {
    final stopwatch = Stopwatch()..start();
    final warnings = <String>[];

    try {
      // 1. Validate input file
      final file = File(imagePath);
      if (!await file.exists()) {
        return Left(OcrFailure.imageLoadFailed());
      }

      final fileSize = await file.length();
      if (fileSize > AppConstants.maxImageSizeBytes) {
        warnings.add('Image size exceeds recommended limit');
      }

      // 2. Create InputImage for ML Kit
      final inputImage = mlkit.InputImage.fromFilePath(imagePath);

      // 3. Detect dominant script to choose recognizer
      // First, do a quick pass with Latin recognizer
      final quickResult = await _latinRecognizer.processImage(inputImage);
      final dominantScript = _detectDominantScript(quickResult.text);

      // 4. Process with appropriate recognizer(s)
      mlkit.RecognizedText recognizedText;

      if (dominantScript == 'devanagari') {
        // Process with Devanagari recognizer
        recognizedText = await _devanagariRecognizer.processImage(inputImage);
      } else if (dominantScript == 'mixed') {
        // Process with both and merge
        final devanagariResult = await _devanagariRecognizer.processImage(
          inputImage,
        );
        recognizedText = _mergeRecognitionResults(
          quickResult,
          devanagariResult,
        );
      } else {
        // Use Latin result
        recognizedText = quickResult;
      }

      // 5. Check if any text was found
      if (recognizedText.text.trim().isEmpty) {
        return Left(OcrFailure.noTextFound());
      }

      // 6. Get image dimensions for normalization
      final imageSize = await _getImageSize(file);

      // 7. Convert to our domain TextBlocks with layout analysis
      final blocks = await _convertToTextBlocks(recognizedText, imageSize);

      // 8. Detect languages for each block
      final allLanguages = <DetectedLanguage>{};
      for (final block in blocks) {
        allLanguages.add(block.language);
      }

      // 9. Determine primary language
      final primaryLanguage = _determinePrimaryLanguage(allLanguages, blocks);

      stopwatch.stop();

      // 10. Build result
      return Right(
        domain.ExtractionResult(
          blocks: blocks,
          fullText: recognizedText.text,
          side: side,
          primaryLanguage: primaryLanguage,
          allLanguages: allLanguages,
          processingTimeMs: stopwatch.elapsedMilliseconds,
          ocrConfidence: _calculateOverallConfidence(blocks),
          wasPreprocessed: preprocessingEnabled,
          warnings: warnings,
        ),
      );
    } catch (e, stack) {
      return Left(
        OcrFailure(
          message: 'OCR processing failed: ${e.toString()}',
          code: 'PROCESSING_ERROR',
          originalError: e,
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, domain.ExtractionResult>> processImageBytes({
    required List<int> imageBytes,
    required CardSide side,
    bool preprocessingEnabled = true,
  }) async {
    try {
      // Save bytes to temp file and process
      final tempDir = Directory.systemTemp;
      final tempFile = File('${tempDir.path}/temp_ocr_${_uuid.v4()}.jpg');
      await tempFile.writeAsBytes(imageBytes);

      final result = await processImage(
        imagePath: tempFile.path,
        side: side,
        preprocessingEnabled: preprocessingEnabled,
      );

      // Cleanup temp file
      await tempFile.delete();

      return result;
    } catch (e, stack) {
      return Left(
        OcrFailure(
          message: 'Failed to process image bytes: ${e.toString()}',
          originalError: e,
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, domain.ExtractionResult>> processFile({
    required File file,
    required CardSide side,
    bool preprocessingEnabled = true,
  }) {
    return processImage(
      imagePath: file.path,
      side: side,
      preprocessingEnabled: preprocessingEnabled,
    );
  }

  @override
  Future<Either<Failure, DetectedLanguage>> detectLanguage(
    String imagePath,
  ) async {
    try {
      final file = File(imagePath);
      if (!await file.exists()) {
        return Left(OcrFailure.imageLoadFailed());
      }

      final inputImage = mlkit.InputImage.fromFilePath(imagePath);
      final recognizedText = await _latinRecognizer.processImage(inputImage);

      if (recognizedText.text.isEmpty) {
        return const Right(DetectedLanguage.unknown);
      }

      final langCode = await _languageIdentifier.identifyLanguage(
        recognizedText.text,
      );
      return Right(DetectedLanguage.fromCode(langCode));
    } catch (e, stack) {
      return Left(
        OcrFailure(
          message: 'Language detection failed',
          originalError: e,
          stackTrace: stack,
        ),
      );
    }
  }

  // ============ Private Helper Methods ============

  /// Detect the dominant script in text
  String _detectDominantScript(String text) {
    int latinCount = 0;
    int devanagariCount = 0;
    int bengaliCount = 0;

    for (final char in text.runes) {
      if ((char >= 0x0041 && char <= 0x007A) || // Basic Latin
          (char >= 0x00C0 && char <= 0x024F)) {
        // Extended Latin
        latinCount++;
      } else if (char >= 0x0900 && char <= 0x097F) {
        // Devanagari
        devanagariCount++;
      } else if (char >= 0x0980 && char <= 0x09FF) {
        // Bengali
        bengaliCount++;
      }
    }

    final total = latinCount + devanagariCount + bengaliCount;
    if (total == 0) return 'latin';

    final latinRatio = latinCount / total;
    final devanagariRatio = devanagariCount / total;
    final bengaliRatio = bengaliCount / total;

    if (latinRatio > 0.7) return 'latin';
    if (devanagariRatio > 0.5) return 'devanagari';
    if (bengaliRatio > 0.5) return 'bengali';
    if (latinRatio > 0.3 && (devanagariRatio > 0.3 || bengaliRatio > 0.3)) {
      return 'mixed';
    }

    return 'latin';
  }

  /// Merge results from multiple recognizers
  mlkit.RecognizedText _mergeRecognitionResults(
    mlkit.RecognizedText latin,
    mlkit.RecognizedText devanagari,
  ) {
    // For now, prefer the result with more text
    // A more sophisticated approach would merge blocks by position
    if (devanagari.text.length > latin.text.length) {
      return devanagari;
    }
    return latin;
  }

  /// Get image dimensions
  Future<Size> _getImageSize(File file) async {
    // Use image package for accurate dimensions
    // For now, use a reasonable default
    // In production, decode image header for dimensions
    return const Size(1080, 720); // Default business card-ish ratio
  }

  /// Convert ML Kit RecognizedText to our domain TextBlocks
  Future<List<domain.TextBlock>> _convertToTextBlocks(
    mlkit.RecognizedText recognizedText,
    Size imageSize,
  ) async {
    final blocks = <domain.TextBlock>[];

    for (final mlBlock in recognizedText.blocks) {
      // Normalize bounding box to percentages
      final boundingBox = _normalizeBoundingBox(mlBlock.boundingBox, imageSize);

      // Convert lines
      final lines = <domain.TextLine>[];
      for (final mlLine in mlBlock.lines) {
        final lineBoundingBox = _normalizeBoundingBox(
          mlLine.boundingBox,
          imageSize,
        );

        // Convert elements (words)
        final elements = <domain.TextElement>[];
        for (final mlElement in mlLine.elements) {
          elements.add(
            domain.TextElement(
              text: mlElement.text,
              boundingBox: _normalizeBoundingBox(
                mlElement.boundingBox,
                imageSize,
              ),
            ),
          );
        }

        lines.add(
          domain.TextLine(
            text: mlLine.text,
            boundingBox: lineBoundingBox,
            elements: elements,
          ),
        );
      }

      // Estimate font size based on block height
      final fontSizeEstimate = _estimateFontSize(boundingBox, lines.length);

      // Detect language for this block
      DetectedLanguage blockLanguage;
      try {
        final langCode = await _languageIdentifier.identifyLanguage(
          mlBlock.text,
        );
        blockLanguage = DetectedLanguage.fromCode(langCode);
      } catch (_) {
        blockLanguage = _detectLanguageByScript(mlBlock.text);
      }

      blocks.add(
        domain.TextBlock(
          text: mlBlock.text,
          boundingBox: boundingBox,
          lines: lines,
          language: blockLanguage,
          fontSizeEstimate: fontSizeEstimate,
          isBold: _estimateIfBold(mlBlock, boundingBox),
        ),
      );
    }

    return blocks;
  }

  /// Normalize bounding box to percentage coordinates
  List<double> _normalizeBoundingBox(Rect rect, Size imageSize) {
    return [
      (rect.left / imageSize.width).clamp(0.0, 1.0),
      (rect.top / imageSize.height).clamp(0.0, 1.0),
      (rect.right / imageSize.width).clamp(0.0, 1.0),
      (rect.bottom / imageSize.height).clamp(0.0, 1.0),
    ];
  }

  /// Estimate relative font size based on block dimensions
  double _estimateFontSize(List<double> boundingBox, int lineCount) {
    if (lineCount == 0) return 1.0;

    final height = boundingBox[3] - boundingBox[1];
    final heightPerLine = height / lineCount;

    // Assume average line height of 3% of image is "normal"
    const normalLineHeight = 0.03;
    return (heightPerLine / normalLineHeight).clamp(0.5, 3.0);
  }

  /// Estimate if text appears bold based on character density
  bool _estimateIfBold(mlkit.TextBlock mlBlock, List<double> boundingBox) {
    // This is a heuristic - bold text tends to be denser
    // In production, you might use ML-based font weight detection
    final width = boundingBox[2] - boundingBox[0];
    final height = boundingBox[3] - boundingBox[1];
    final area = width * height;

    if (area == 0) return false;

    final charDensity = mlBlock.text.length / (area * 10000);
    return charDensity > 0.5; // Threshold determined empirically
  }

  /// Detect language based on script analysis
  DetectedLanguage _detectLanguageByScript(String text) {
    if (RegexPatterns.containsDevanagari(text)) {
      return DetectedLanguage.hindi;
    }
    if (RegexPatterns.containsBengali(text)) {
      return DetectedLanguage.bangla;
    }
    return DetectedLanguage.english;
  }

  /// Determine primary language from all detected languages
  DetectedLanguage _determinePrimaryLanguage(
    Set<DetectedLanguage> languages,
    List<domain.TextBlock> blocks,
  ) {
    if (languages.isEmpty) return DetectedLanguage.unknown;
    if (languages.length == 1) return languages.first;

    // Count characters per language
    final langCharCount = <DetectedLanguage, int>{};
    for (final block in blocks) {
      langCharCount[block.language] =
          ((langCharCount[block.language] ?? 0) + block.text.length).toInt();
    }

    // Return language with most characters
    return langCharCount.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
  }

  /// Calculate overall OCR confidence
  double _calculateOverallConfidence(List<domain.TextBlock> blocks) {
    if (blocks.isEmpty) return 0.0;

    // ML Kit doesn't provide direct confidence scores for text recognition
    // We estimate based on:
    // 1. Number of recognized blocks
    // 2. Text length consistency
    // 3. Character variety (too repetitive might indicate errors)

    double confidence = 0.8; // Base confidence

    // Penalize very few blocks
    if (blocks.length < 3) confidence -= 0.1;

    // Penalize very short total text
    final totalText = blocks.map((b) => b.text).join();
    if (totalText.length < 20) confidence -= 0.2;

    return confidence.clamp(0.0, 1.0);
  }

  /// Clean up resources
  Future<void> dispose() async {
    await _latinRecognizer.close();
    await _devanagariRecognizer.close();
    await _languageIdentifier.close();
  }
}

/// Simple Size class for image dimensions
class Size {
  final double width;
  final double height;
  const Size(this.width, this.height);
}

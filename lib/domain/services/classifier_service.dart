import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/entities.dart';
import '../enums/enums.dart';

/// Service interface for field classification and information extraction.
///
/// This is the "intelligence" layer that transforms raw OCR text into
/// structured, categorized fields. It uses a hybrid approach:
///
/// ## Classification Strategy
///
/// ```
/// Raw Text → Rules (Regex) → NLP Heuristics → Layout Analysis → Confidence
/// ```
///
/// ### 1. Rule-Based Detection (High Confidence)
/// - **Email**: Regex `[\w.-]+@[\w.-]+\.\w+`
/// - **Phone**: Regex patterns for various formats (+880, +91, etc.)
/// - **Website**: URL patterns
/// - **Social**: Platform-specific patterns (@handle, linkedin.com/in/)
///
/// ### 2. NLP/Heuristic Detection (Medium Confidence)
/// - **Name**: Capitalization patterns, common name prefixes (Mr., Dr.)
/// - **Company**: Keywords (Ltd, Inc, Corp), position (often top/center)
/// - **Job Title**: Keyword dictionary (CEO, Manager, Engineer, etc.)
/// - **Address**: Keywords (Street, Road, Floor), number patterns
///
/// ### 3. Layout-Based Detection (Low-Medium Confidence)
/// - Text at top + large font → likely Name or Company
/// - Text at bottom → likely Address
/// - Centered text → likely Company name
///
/// ### 4. Confidence Scoring
/// Each detection method contributes to a confidence score:
/// - Regex match: 0.95
/// - Strong NLP signal: 0.80
/// - Weak NLP signal: 0.60
/// - Position-only: 0.40
abstract class ClassifierService {
  /// Classify all text blocks from OCR results into structured fields.
  ///
  /// [extractionResult] - Raw OCR output with text blocks
  /// [existingFields] - Fields already extracted (for deduplication)
  Future<Either<Failure, List<CardField>>> classifyFields({
    required ExtractionResult extractionResult,
    List<CardField>? existingFields,
  });

  /// Classify a single text value with type hints.
  ///
  /// Useful for manual entry or re-classification.
  Future<Either<Failure, CardField>> classifySingleText({
    required String text,
    required CardSide source,
    FieldType? hintType,
  });

  /// Merge fields from front and back of card intelligently.
  ///
  /// Handles deduplication and conflict resolution.
  Future<Either<Failure, List<CardField>>> mergeFields({
    required List<CardField> frontFields,
    required List<CardField> backFields,
  });

  /// Validate a field value against its type.
  ///
  /// Returns validation errors if any.
  Either<Failure, bool> validateField(CardField field);

  /// Normalize a field value (format phone, lowercase email, etc.)
  String normalizeFieldValue(String value, FieldType type);

  /// Get classification rules for debugging/transparency
  Map<FieldType, List<String>> getClassificationRules();
}

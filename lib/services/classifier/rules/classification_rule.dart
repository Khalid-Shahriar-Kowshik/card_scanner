import '../../../domain/enums/enums.dart';
import '../field_classifier_impl.dart';

/// Base class for field classification rules.
///
/// Each rule encapsulates the logic for detecting and classifying
/// a specific field type from raw text.
abstract class ClassificationRule {
  const ClassificationRule();

  /// The field type this rule is designed to detect
  FieldType get targetType;

  /// Evaluate text and return a classification result if matched.
  ///
  /// Returns null if the rule doesn't match.
  ClassificationResult? evaluate({
    required String text,
    required DetectedLanguage language,
    List<double>? boundingBox,
    double? fontSizeEstimate,
    bool? isBold,
    PositionContext? position,
  });
}

/// Result of a classification rule evaluation
class ClassificationResult {
  /// The extracted/matched value (may be cleaned/normalized from input)
  final String value;

  /// The detected field type
  final FieldType type;

  /// Confidence score (0.0 - 1.0)
  final double confidence;

  /// Optional metadata about the match
  final Map<String, dynamic>? metadata;

  const ClassificationResult({
    required this.value,
    required this.type,
    required this.confidence,
    this.metadata,
  });
}

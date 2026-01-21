import 'package:equatable/equatable.dart';
import '../enums/enums.dart';

/// Represents a single extracted field from a business card.
///
/// Each field has:
/// - A value (the actual text)
/// - A type (name, phone, email, etc.)
/// - A confidence score (0.0 to 1.0)
/// - Source metadata (which side, position, etc.)
///
/// Fields are immutable value objects identified by their content.
class CardField extends Equatable {
  /// Unique identifier for this field instance
  final String id;

  /// The extracted text value
  final String value;

  /// Normalized/cleaned version of the value
  final String normalizedValue;

  /// The classified field type
  final FieldType type;

  /// Confidence score from the classifier (0.0 - 1.0)
  ///
  /// Interpretation:
  /// - 0.9+ : Very confident (regex match or strong pattern)
  /// - 0.7-0.9 : Confident (NLP + heuristics)
  /// - 0.5-0.7 : Moderate (position/context based)
  /// - < 0.5 : Low confidence (guessing)
  final double confidence;

  /// Which side of the card this field was extracted from
  final CardSide source;

  /// Detected language of this field's text
  final DetectedLanguage language;

  /// Whether this field was manually edited by user
  final bool isManuallyEdited;

  /// Bounding box coordinates [left, top, right, bottom] as percentages
  /// of the image dimensions (0.0 to 1.0)
  final List<double>? boundingBox;

  /// Additional metadata (e.g., phone type: mobile/office)
  final Map<String, dynamic>? metadata;

  const CardField({
    required this.id,
    required this.value,
    required this.normalizedValue,
    required this.type,
    required this.confidence,
    required this.source,
    this.language = DetectedLanguage.english,
    this.isManuallyEdited = false,
    this.boundingBox,
    this.metadata,
  });

  /// Creates a new field with updated values
  CardField copyWith({
    String? id,
    String? value,
    String? normalizedValue,
    FieldType? type,
    double? confidence,
    CardSide? source,
    DetectedLanguage? language,
    bool? isManuallyEdited,
    List<double>? boundingBox,
    Map<String, dynamic>? metadata,
  }) {
    return CardField(
      id: id ?? this.id,
      value: value ?? this.value,
      normalizedValue: normalizedValue ?? this.normalizedValue,
      type: type ?? this.type,
      confidence: confidence ?? this.confidence,
      source: source ?? this.source,
      language: language ?? this.language,
      isManuallyEdited: isManuallyEdited ?? this.isManuallyEdited,
      boundingBox: boundingBox ?? this.boundingBox,
      metadata: metadata ?? this.metadata,
    );
  }

  /// Mark this field as manually edited
  CardField markAsEdited() => copyWith(
    isManuallyEdited: true,
    confidence: 1.0, // User-edited fields have 100% confidence
  );

  /// Returns a human-readable confidence label
  String get confidenceLabel {
    if (confidence >= 0.9) return 'Very High';
    if (confidence >= 0.7) return 'High';
    if (confidence >= 0.5) return 'Medium';
    return 'Low';
  }

  /// Returns true if this field needs user review
  bool get needsReview => confidence < 0.7 && !isManuallyEdited;

  @override
  List<Object?> get props => [
    id,
    value,
    normalizedValue,
    type,
    confidence,
    source,
    language,
    isManuallyEdited,
    boundingBox,
    metadata,
  ];

  @override
  String toString() =>
      'CardField($type: "$value", confidence: ${(confidence * 100).toStringAsFixed(0)}%)';
}

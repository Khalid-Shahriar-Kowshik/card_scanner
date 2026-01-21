import 'package:equatable/equatable.dart';
import '../enums/enums.dart';
import 'card_field.dart';
import 'card_image.dart';

/// The aggregate root entity representing a scanned business card.
///
/// A BusinessCard contains:
/// - One or two images (front, optionally back)
/// - Multiple extracted fields
/// - Metadata about the scan
///
/// This is the primary entity users interact with in the "Notes" view.
class BusinessCard extends Equatable {
  /// Unique identifier (UUID)
  final String id;

  /// User-defined title (defaults to extracted name or "Untitled Card")
  final String title;

  /// Optional user notes about this card
  final String? notes;

  /// Front image (required)
  final CardImage frontImage;

  /// Back image (optional)
  final CardImage? backImage;

  /// All extracted fields from both sides
  final List<CardField> fields;

  /// Primary detected language
  final DetectedLanguage primaryLanguage;

  /// All detected languages
  final Set<DetectedLanguage> detectedLanguages;

  /// When the card was scanned
  final DateTime createdAt;

  /// When the card was last modified
  final DateTime updatedAt;

  /// Whether the card has been marked as favorite
  final bool isFavorite;

  /// User-defined tags for organization
  final List<String> tags;

  /// Overall confidence score (average of all fields)
  final double overallConfidence;

  const BusinessCard({
    required this.id,
    required this.title,
    this.notes,
    required this.frontImage,
    this.backImage,
    required this.fields,
    required this.primaryLanguage,
    required this.detectedLanguages,
    required this.createdAt,
    required this.updatedAt,
    this.isFavorite = false,
    this.tags = const [],
    required this.overallConfidence,
  });

  // ===== Field Accessors =====

  /// Get all fields of a specific type
  List<CardField> getFieldsByType(FieldType type) =>
      fields.where((f) => f.type == type).toList();

  /// Get the first field of a type (or null)
  CardField? getFirstFieldOfType(FieldType type) =>
      fields.where((f) => f.type == type).firstOrNull;

  /// Get the primary name field
  CardField? get nameField => getFirstFieldOfType(FieldType.name);

  /// Get the primary company field
  CardField? get companyField => getFirstFieldOfType(FieldType.company);

  /// Get the primary job title field
  CardField? get jobTitleField => getFirstFieldOfType(FieldType.jobTitle);

  /// Get all phone fields
  List<CardField> get phoneFields => getFieldsByType(FieldType.phone);

  /// Get all email fields
  List<CardField> get emailFields => getFieldsByType(FieldType.email);

  /// Get the primary email
  CardField? get primaryEmail => emailFields.firstOrNull;

  /// Get the primary phone
  CardField? get primaryPhone => phoneFields.firstOrNull;

  /// Get fields that need user review (low confidence)
  List<CardField> get fieldsNeedingReview =>
      fields.where((f) => f.needsReview).toList();

  /// Get fields from front side only
  List<CardField> get frontFields =>
      fields.where((f) => f.source == CardSide.front).toList();

  /// Get fields from back side only
  List<CardField> get backFields =>
      fields.where((f) => f.source == CardSide.back).toList();

  // ===== Computed Properties =====

  /// Display subtitle (company + job title)
  String get subtitle {
    final parts = <String>[];
    if (jobTitleField != null) parts.add(jobTitleField!.value);
    if (companyField != null) parts.add(companyField!.value);
    return parts.join(' at ');
  }

  /// Returns true if this card has both front and back images
  bool get hasBothSides => backImage != null;

  /// Returns total number of extracted fields
  int get fieldCount => fields.length;

  /// Returns true if any field needs review
  bool get needsReview => fieldsNeedingReview.isNotEmpty;

  /// Returns confidence as percentage string
  String get confidencePercentage =>
      '${(overallConfidence * 100).toStringAsFixed(0)}%';

  /// Alias for overallConfidence - for compatibility
  double get averageConfidence => overallConfidence;

  /// Returns true if this card contains multilingual content
  bool get isMultilingual => detectedLanguages.length > 1;

  // ===== Copy/Update Methods =====

  BusinessCard copyWith({
    String? id,
    String? title,
    String? notes,
    CardImage? frontImage,
    CardImage? backImage,
    bool clearBackImage = false,
    List<CardField>? fields,
    DetectedLanguage? primaryLanguage,
    Set<DetectedLanguage>? detectedLanguages,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isFavorite,
    List<String>? tags,
    double? overallConfidence,
  }) {
    return BusinessCard(
      id: id ?? this.id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      frontImage: frontImage ?? this.frontImage,
      backImage: clearBackImage ? null : (backImage ?? this.backImage),
      fields: fields ?? this.fields,
      primaryLanguage: primaryLanguage ?? this.primaryLanguage,
      detectedLanguages: detectedLanguages ?? this.detectedLanguages,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      isFavorite: isFavorite ?? this.isFavorite,
      tags: tags ?? this.tags,
      overallConfidence: overallConfidence ?? this.overallConfidence,
    );
  }

  /// Add a new field to the card
  BusinessCard addField(CardField field) {
    return copyWith(
      fields: [...fields, field],
      overallConfidence: _calculateConfidence([...fields, field]),
    );
  }

  /// Update an existing field
  BusinessCard updateField(String fieldId, CardField updatedField) {
    final newFields = fields.map((f) {
      return f.id == fieldId ? updatedField : f;
    }).toList();
    return copyWith(
      fields: newFields,
      overallConfidence: _calculateConfidence(newFields),
    );
  }

  /// Remove a field by ID
  BusinessCard removeField(String fieldId) {
    final newFields = fields.where((f) => f.id != fieldId).toList();
    return copyWith(
      fields: newFields,
      overallConfidence: _calculateConfidence(newFields),
    );
  }

  /// Toggle favorite status
  BusinessCard toggleFavorite() => copyWith(isFavorite: !isFavorite);

  /// Add a tag
  BusinessCard addTag(String tag) {
    if (tags.contains(tag)) return this;
    return copyWith(tags: [...tags, tag]);
  }

  /// Remove a tag
  BusinessCard removeTag(String tag) {
    return copyWith(tags: tags.where((t) => t != tag).toList());
  }

  static double _calculateConfidence(List<CardField> fields) {
    if (fields.isEmpty) return 0.0;
    return fields.map((f) => f.confidence).reduce((a, b) => a + b) /
        fields.length;
  }

  @override
  List<Object?> get props => [
    id,
    title,
    notes,
    frontImage,
    backImage,
    fields,
    primaryLanguage,
    detectedLanguages,
    createdAt,
    updatedAt,
    isFavorite,
    tags,
    overallConfidence,
  ];

  @override
  String toString() => 'BusinessCard($id: "$title", ${fields.length} fields)';
}

import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/constants.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/entities.dart';
import '../../domain/enums/enums.dart';
import '../../domain/services/classifier_service.dart';
import 'rules/classification_rule.dart';
import 'rules/email_rule.dart';
import 'rules/phone_rule.dart';
import 'rules/website_rule.dart';
import 'rules/social_rule.dart';
import 'rules/name_rule.dart';
import 'rules/company_rule.dart';
import 'rules/job_title_rule.dart';
import 'rules/address_rule.dart';

/// Implementation of the Field Classification Service.
///
/// ## Classification Strategy Overview
///
/// The classifier uses a **multi-pass hybrid approach**:
///
/// ### Pass 1: High-Confidence Rule-Based (Regex)
/// These patterns have very high precision:
/// - Email: [score: 0.95]
/// - Phone: [score: 0.90-0.95]
/// - Website: [score: 0.95]
/// - Social Media: [score: 0.90]
///
/// ### Pass 2: NLP + Heuristics (Medium Confidence)
/// - Name: Capitalization + title prefixes + position [score: 0.60-0.85]
/// - Job Title: Keyword dictionary + context [score: 0.65-0.85]
/// - Company: Suffix keywords + font size + position [score: 0.60-0.80]
/// - Address: Keywords + structure [score: 0.55-0.75]
///
/// ### Pass 3: Layout-Based Inference (Lower Confidence)
/// - Top of card + large text → likely Name or Company
/// - Bottom of card → likely Address
/// - Unclassified text → FieldType.unknown
///
/// ## Confidence Scoring
///
/// Each rule returns a confidence score based on:
/// 1. **Pattern strength**: How specific is the match?
/// 2. **Context signals**: Supporting evidence from surrounding text
/// 3. **Position signals**: Location on the card
/// 4. **Font signals**: Size, boldness (if available)
///
/// Final confidence = base_confidence * context_multiplier * position_multiplier
///
/// ## Deduplication
///
/// When merging front and back:
/// 1. Exact duplicates are removed
/// 2. Near-duplicates (same type, similar value) keep the higher confidence one
/// 3. Complementary data is preserved (e.g., different phone numbers)
class ClassifierServiceImpl implements ClassifierService {
  final _uuid = const Uuid();

  /// Ordered list of classification rules
  /// Order matters: higher-precision rules first
  late final List<ClassificationRule> _rules;

  ClassifierServiceImpl() {
    _rules = [
      // High-precision rules first
      const EmailRule(),
      const PhoneRule(),
      const WebsiteRule(),
      const SocialRule(),
      // Medium-precision rules
      const NameRule(),
      const JobTitleRule(),
      const CompanyRule(),
      const AddressRule(),
    ];
  }

  @override
  Future<Either<Failure, List<CardField>>> classifyFields({
    required ExtractionResult extractionResult,
    List<CardField>? existingFields,
  }) async {
    try {
      final fields = <CardField>[];
      final usedTexts = <String>{}; // Track text that's been classified

      // Process each text block
      for (final block in extractionResult.blocks) {
        // First, try to classify entire block
        final blockField = await _classifyText(
          text: block.text,
          source: extractionResult.side,
          language: block.language,
          boundingBox: block.boundingBox,
          fontSizeEstimate: block.fontSizeEstimate,
          isBold: block.isBold,
          position: _getPositionContext(block),
        );

        if (blockField != null &&
            blockField.confidence >= AppConstants.minFieldConfidence) {
          fields.add(blockField);
          usedTexts.add(block.text.toLowerCase().trim());
          continue;
        }

        // If block wasn't classified as a whole, try line-by-line
        for (final line in block.lines) {
          final lineText = line.text.trim();
          if (lineText.isEmpty) continue;
          if (usedTexts.contains(lineText.toLowerCase().trim())) continue;

          final lineField = await _classifyText(
            text: lineText,
            source: extractionResult.side,
            language: block.language,
            boundingBox: line.boundingBox,
            fontSizeEstimate: block.fontSizeEstimate,
            isBold: block.isBold,
            position: _getPositionContext(block),
          );

          if (lineField != null) {
            fields.add(lineField);
            usedTexts.add(lineText.toLowerCase().trim());
          }
        }
      }

      // Remove duplicates with existing fields if provided
      final finalFields = existingFields != null
          ? _deduplicateWithExisting(fields, existingFields)
          : fields;

      // Sort by type priority
      finalFields.sort(
        (a, b) => a.type.sortPriority.compareTo(b.type.sortPriority),
      );

      if (finalFields.isEmpty) {
        return Left(ClassificationFailure.noFieldsExtracted());
      }

      return Right(finalFields);
    } catch (e, stack) {
      return Left(UnexpectedFailure.fromException(e, stack));
    }
  }

  @override
  Future<Either<Failure, CardField>> classifySingleText({
    required String text,
    required CardSide source,
    FieldType? hintType,
  }) async {
    try {
      // If hint type is provided, validate against that type first
      if (hintType != null) {
        final validationResult = _validateForType(text, hintType);
        if (validationResult != null) {
          return Right(
            CardField(
              id: _uuid.v4(),
              value: text,
              normalizedValue: normalizeFieldValue(text, hintType),
              type: hintType,
              confidence: validationResult,
              source: source,
              isManuallyEdited: true,
            ),
          );
        }
      }

      // Otherwise, run through classification
      final field = await _classifyText(
        text: text,
        source: source,
        language: DetectedLanguage.unknown,
      );

      if (field == null) {
        // Return as unknown type
        return Right(
          CardField(
            id: _uuid.v4(),
            value: text,
            normalizedValue: text.trim(),
            type: FieldType.unknown,
            confidence: 0.5,
            source: source,
          ),
        );
      }

      return Right(field);
    } catch (e, stack) {
      return Left(UnexpectedFailure.fromException(e, stack));
    }
  }

  @override
  Future<Either<Failure, List<CardField>>> mergeFields({
    required List<CardField> frontFields,
    required List<CardField> backFields,
  }) async {
    try {
      final merged = <CardField>[];

      // Add all front fields first (primary source)
      merged.addAll(frontFields);

      // Add back fields that don't duplicate front
      for (final backField in backFields) {
        final isDuplicate = merged.any((f) => _areFieldsSimilar(f, backField));

        if (!isDuplicate) {
          merged.add(backField);
        } else {
          // If duplicate exists but back has higher confidence, replace
          final existingIndex = merged.indexWhere(
            (f) => _areFieldsSimilar(f, backField),
          );
          if (existingIndex >= 0 &&
              backField.confidence > merged[existingIndex].confidence) {
            merged[existingIndex] = backField;
          }
        }
      }

      // Sort by type priority
      merged.sort((a, b) => a.type.sortPriority.compareTo(b.type.sortPriority));

      return Right(merged);
    } catch (e, stack) {
      return Left(UnexpectedFailure.fromException(e, stack));
    }
  }

  @override
  Either<Failure, bool> validateField(CardField field) {
    final confidence = _validateForType(field.value, field.type);
    if (confidence == null || confidence < 0.3) {
      return Left(
        ClassificationFailure.invalidFieldValue(
          field.type.displayName,
          field.value,
        ),
      );
    }
    return const Right(true);
  }

  @override
  String normalizeFieldValue(String value, FieldType type) {
    final trimmed = value.trim();

    switch (type) {
      case FieldType.email:
        return trimmed.toLowerCase();

      case FieldType.phone:
        // Keep original formatting but clean up extra spaces
        return trimmed.replaceAll(RegExp(r'\s+'), ' ');

      case FieldType.website:
        // Ensure lowercase, remove trailing slash
        var normalized = trimmed.toLowerCase();
        if (normalized.endsWith('/')) {
          normalized = normalized.substring(0, normalized.length - 1);
        }
        // Add https:// if no protocol
        if (!normalized.startsWith('http://') &&
            !normalized.startsWith('https://')) {
          normalized = 'https://$normalized';
        }
        return normalized;

      case FieldType.social:
        return trimmed;

      case FieldType.name:
        // Title case normalization
        return _toTitleCase(trimmed);

      case FieldType.company:
        return _toTitleCase(trimmed);

      case FieldType.jobTitle:
        return _toTitleCase(trimmed);

      case FieldType.address:
        // Normalize whitespace
        return trimmed.replaceAll(RegExp(r'\s+'), ' ');

      case FieldType.unknown:
        return trimmed;
    }
  }

  @override
  Map<FieldType, List<String>> getClassificationRules() {
    return {
      FieldType.email: ['RFC 5322 email pattern'],
      FieldType.phone: [
        'International format (+XX...)',
        'Bangladesh (01X-XXXXXXXX)',
        'India (9XXXXXXXXX)',
        'US/Canada ((XXX) XXX-XXXX)',
      ],
      FieldType.website: ['URL pattern with/without protocol'],
      FieldType.social: [
        'LinkedIn URL/handle',
        'Twitter/X handle',
        'Facebook URL',
        'Instagram handle',
        '@ mention pattern',
      ],
      FieldType.name: [
        'Title prefix (Mr., Dr., etc.)',
        'Capitalized word sequence',
        'Top position + large font',
      ],
      FieldType.company: [
        'Company suffix (Ltd, Inc, Corp)',
        'Large font + centered position',
      ],
      FieldType.jobTitle: [
        'Job title keywords (CEO, Manager, etc.)',
        'Position context (below name)',
      ],
      FieldType.address: [
        'Street indicators (Road, Street, etc.)',
        'Floor/Suite indicators',
        'Postal code patterns',
        'City/Country keywords',
      ],
    };
  }

  // ============ Private Helper Methods ============

  /// Main classification logic for a single text
  Future<CardField?> _classifyText({
    required String text,
    required CardSide source,
    required DetectedLanguage language,
    List<double>? boundingBox,
    double? fontSizeEstimate,
    bool? isBold,
    PositionContext? position,
  }) async {
    final trimmedText = text.trim();
    if (trimmedText.isEmpty) return null;

    // Try each rule in order
    for (final rule in _rules) {
      final result = rule.evaluate(
        text: trimmedText,
        language: language,
        boundingBox: boundingBox,
        fontSizeEstimate: fontSizeEstimate,
        isBold: isBold,
        position: position,
      );

      if (result != null &&
          result.confidence >= AppConstants.minFieldConfidence) {
        return CardField(
          id: _uuid.v4(),
          value: result.value,
          normalizedValue: normalizeFieldValue(result.value, result.type),
          type: result.type,
          confidence: result.confidence,
          source: source,
          language: language,
          boundingBox: boundingBox,
          metadata: result.metadata,
        );
      }
    }

    // If nothing matched, return as unknown with low confidence
    if (trimmedText.length > 2) {
      return CardField(
        id: _uuid.v4(),
        value: trimmedText,
        normalizedValue: trimmedText,
        type: FieldType.unknown,
        confidence: 0.3,
        source: source,
        language: language,
        boundingBox: boundingBox,
      );
    }

    return null;
  }

  /// Get position context from a text block
  PositionContext _getPositionContext(TextBlock block) {
    return PositionContext(
      isTop: block.isInTopRegion,
      isMiddle: block.isInMiddleRegion,
      isBottom: block.isInBottomRegion,
      centerX: block.centerX,
      centerY: block.centerY,
    );
  }

  /// Validate text for a specific field type
  double? _validateForType(String text, FieldType type) {
    for (final rule in _rules) {
      if (rule.targetType == type) {
        final result = rule.evaluate(
          text: text,
          language: DetectedLanguage.unknown,
        );
        return result?.confidence;
      }
    }
    return null;
  }

  /// Check if two fields are similar (for deduplication)
  bool _areFieldsSimilar(CardField a, CardField b) {
    if (a.type != b.type) return false;

    // Normalize for comparison
    final normalizedA = a.normalizedValue.toLowerCase().replaceAll(
      RegExp(r'\s+'),
      '',
    );
    final normalizedB = b.normalizedValue.toLowerCase().replaceAll(
      RegExp(r'\s+'),
      '',
    );

    // Exact match
    if (normalizedA == normalizedB) return true;

    // For phones, compare digits only
    if (a.type == FieldType.phone) {
      final digitsA = normalizedA.replaceAll(RegExp(r'\D'), '');
      final digitsB = normalizedB.replaceAll(RegExp(r'\D'), '');
      // Match if last 10 digits are the same (ignore country code variations)
      if (digitsA.length >= 10 && digitsB.length >= 10) {
        return digitsA.substring(digitsA.length - 10) ==
            digitsB.substring(digitsB.length - 10);
      }
    }

    // For emails, exact match after lowercase
    if (a.type == FieldType.email) {
      return normalizedA == normalizedB;
    }

    // For names/companies, check if one contains the other
    if (a.type == FieldType.name || a.type == FieldType.company) {
      return normalizedA.contains(normalizedB) ||
          normalizedB.contains(normalizedA);
    }

    return false;
  }

  /// Remove duplicates considering existing fields
  List<CardField> _deduplicateWithExisting(
    List<CardField> newFields,
    List<CardField> existing,
  ) {
    return newFields.where((newField) {
      return !existing.any(
        (existingField) => _areFieldsSimilar(newField, existingField),
      );
    }).toList();
  }

  /// Convert string to title case
  String _toTitleCase(String text) {
    if (text.isEmpty) return text;

    return text
        .split(' ')
        .map((word) {
          if (word.isEmpty) return word;
          // Keep acronyms uppercase
          if (word.toUpperCase() == word && word.length <= 4) return word;
          // Regular title case
          return '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}';
        })
        .join(' ');
  }
}

/// Position context for layout-based classification
class PositionContext {
  final bool isTop;
  final bool isMiddle;
  final bool isBottom;
  final double centerX;
  final double centerY;

  const PositionContext({
    required this.isTop,
    required this.isMiddle,
    required this.isBottom,
    required this.centerX,
    required this.centerY,
  });

  bool get isCentered => centerX > 0.3 && centerX < 0.7;
  bool get isLeftAligned => centerX < 0.3;
  bool get isRightAligned => centerX > 0.7;
}

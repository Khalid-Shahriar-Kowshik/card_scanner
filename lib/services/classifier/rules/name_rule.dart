import '../../../core/constants/regex_patterns.dart';
import '../../../domain/enums/enums.dart';
import '../field_classifier_impl.dart';
import 'classification_rule.dart';

/// Rule for detecting person names.
///
/// Name detection uses multiple signals:
/// 1. Title prefixes (Mr., Dr., etc.)
/// 2. Capitalization patterns
/// 3. Position on card (typically top)
/// 4. Font size (often largest text)
class NameRule extends ClassificationRule {
  const NameRule();

  @override
  FieldType get targetType => FieldType.name;

  /// Common name prefixes/titles in English
  static const _englishPrefixes = [
    'mr',
    'mrs',
    'ms',
    'miss',
    'dr',
    'prof',
    'engr',
    'eng',
  ];

  /// Common Bangla/Bengali name prefixes
  static const _banglaPrefixes = [
    'md',
    'mohammad',
    'mohammed',
    'mohd',
    'sheikh',
    'begum',
  ];

  /// Common Hindi name prefixes
  static const _hindiPrefixes = ['sri', 'shri', 'smt', 'kumar', 'kumari'];

  @override
  ClassificationResult? evaluate({
    required String text,
    required DetectedLanguage language,
    List<double>? boundingBox,
    double? fontSizeEstimate,
    bool? isBold,
    PositionContext? position,
  }) {
    final trimmed = text.trim();

    // Skip if too short or too long
    if (trimmed.length < 2 || trimmed.length > 80) {
      return null;
    }

    // Skip if contains obvious non-name indicators
    if (_containsNonNameIndicators(trimmed)) {
      return null;
    }

    double confidence = 0.0;
    String nameValue = trimmed;

    // Check for title prefix (high signal)
    if (RegexPatterns.namePrefixes.hasMatch(trimmed)) {
      confidence += 0.40;
      // Extract name after prefix
      nameValue = trimmed.replaceFirst(RegexPatterns.namePrefixes, '').trim();
    }

    // Check for specific language prefixes
    final lowerText = trimmed.toLowerCase();
    for (final prefix in [
      ..._englishPrefixes,
      ..._banglaPrefixes,
      ..._hindiPrefixes,
    ]) {
      if (lowerText.startsWith('$prefix ') ||
          lowerText.startsWith('$prefix.')) {
        confidence += 0.35;
        break;
      }
    }

    // Check capitalization pattern (for Latin script)
    if (_hasNameLikeCapitalization(trimmed)) {
      confidence += 0.30;
    }

    // Check for Bangla/Hindi script names
    if (_hasBanglaOrHindiNamePattern(trimmed)) {
      confidence += 0.35;
    }

    // Position signals
    if (position != null) {
      // Names are typically at the top of the card
      if (position.isTop) {
        confidence += 0.15;
      }
      // Often centered or left-aligned
      if (position.isCentered || position.isLeftAligned) {
        confidence += 0.05;
      }
    }

    // Font size signals
    if (fontSizeEstimate != null && fontSizeEstimate > 1.3) {
      confidence += 0.15;
    }

    // Bold text often indicates name
    if (isBold == true) {
      confidence += 0.10;
    }

    // Word count check (names typically 2-5 words)
    final wordCount = trimmed.split(RegExp(r'\s+')).length;
    if (wordCount >= 2 && wordCount <= 5) {
      confidence += 0.10;
    } else if (wordCount == 1 && trimmed.length > 3) {
      confidence += 0.05;
    }

    // Minimum threshold
    if (confidence < 0.40) {
      return null;
    }

    return ClassificationResult(
      value: nameValue,
      type: FieldType.name,
      confidence: confidence.clamp(0.0, 0.95),
    );
  }

  bool _containsNonNameIndicators(String text) {
    final lower = text.toLowerCase();

    // Contains contact info patterns
    if (text.contains('@') || text.contains('://')) return true;
    if (RegExp(r'\d{4,}').hasMatch(text)) return true; // Long number sequences

    // Contains company indicators
    if (RegexPatterns.companySuffixes.hasMatch(text)) return true;

    // Contains address indicators
    if (RegexPatterns.addressStreet.hasMatch(text)) return true;

    // Contains obvious keywords
    final nonNameKeywords = [
      'address',
      'phone',
      'tel',
      'email',
      'fax',
      'website',
      'www',
      'floor',
      'road',
      'street',
      'avenue',
      'building',
      'office',
    ];

    return nonNameKeywords.any((kw) => lower.contains(kw));
  }

  bool _hasNameLikeCapitalization(String text) {
    // Check if text follows name capitalization pattern
    // e.g., "John Smith" or "JOHN SMITH" or "John D. Smith"

    final words = text.split(RegExp(r'\s+'));
    if (words.isEmpty) return false;

    int capitalizedCount = 0;
    for (final word in words) {
      if (word.isEmpty) continue;

      // Word starts with capital
      if (word[0] == word[0].toUpperCase() &&
          word[0] != word[0].toLowerCase()) {
        capitalizedCount++;
      }
      // All caps is also acceptable
      else if (word == word.toUpperCase() && word.length > 1) {
        capitalizedCount++;
      }
    }

    // Most words should be capitalized
    return capitalizedCount / words.length > 0.7;
  }

  bool _hasBanglaOrHindiNamePattern(String text) {
    // Check for Bengali script
    if (RegexPatterns.containsBengali(text)) {
      // Bengali names are typically 2-4 syllables
      return text.length >= 3 && text.length <= 50;
    }

    // Check for Devanagari script
    if (RegexPatterns.containsDevanagari(text)) {
      return text.length >= 3 && text.length <= 50;
    }

    return false;
  }
}

import '../../../core/constants/regex_patterns.dart';
import '../../../domain/enums/enums.dart';
import '../field_classifier_impl.dart';
import 'classification_rule.dart';

/// Rule for detecting company/organization names.
///
/// Company detection uses:
/// 1. Company suffixes (Ltd, Inc, Corp, etc.)
/// 2. Position (often at top, centered, or with logo)
/// 3. Font characteristics (often large, bold)
class CompanyRule extends ClassificationRule {
  const CompanyRule();

  @override
  FieldType get targetType => FieldType.company;

  /// Keywords that often appear in company names
  static const _companyKeywords = [
    'limited',
    'ltd',
    'llc',
    'llp',
    'inc',
    'incorporated',
    'corp',
    'corporation',
    'company',
    'co',
    'pvt',
    'private',
    'group',
    'holdings',
    'international',
    'intl',
    'enterprise',
    'enterprises',
    'industries',
    'solutions',
    'services',
    'technologies',
    'tech',
    'consulting',
    'associates',
    'partners',
    'bank',
    'hospital',
    'university',
    'institute',
    'foundation',
    'agency',
    'studio',
    'labs',
    'systems',
    'networks',
  ];

  /// Bangla company indicators
  static const _banglaCompanyKeywords = [
    'লিমিটেড',
    'প্রাইভেট',
    'কোম্পানি',
    'গ্রুপ',
    'ব্যাংক',
    'হাসপাতাল',
    'বিশ্ববিদ্যালয়',
    'প্রতিষ্ঠান',
  ];

  /// Hindi company indicators
  static const _hindiCompanyKeywords = [
    'लिमिटेड',
    'प्राइवेट',
    'कंपनी',
    'ग्रुप',
    'बैंक',
    'अस्पताल',
    'विश्वविद्यालय',
    'संस्थान',
  ];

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
    if (trimmed.length < 2 || trimmed.length > 150) {
      return null;
    }

    // Skip if contains obvious non-company indicators
    if (_containsNonCompanyIndicators(trimmed)) {
      return null;
    }

    double confidence = 0.0;

    // Check for company suffix/keyword (strong signal)
    if (RegexPatterns.companySuffixes.hasMatch(trimmed)) {
      confidence += 0.50;
    }

    // Check for company keywords in text
    final lowerText = trimmed.toLowerCase();
    for (final keyword in _companyKeywords) {
      if (lowerText.contains(keyword)) {
        confidence += 0.40;
        break;
      }
    }

    // Check Bangla keywords
    for (final keyword in _banglaCompanyKeywords) {
      if (trimmed.contains(keyword)) {
        confidence += 0.45;
        break;
      }
    }

    // Check Hindi keywords
    for (final keyword in _hindiCompanyKeywords) {
      if (trimmed.contains(keyword)) {
        confidence += 0.45;
        break;
      }
    }

    // Position signals
    if (position != null) {
      // Companies often appear at top of card
      if (position.isTop) {
        confidence += 0.10;
      }
      // Often centered
      if (position.isCentered) {
        confidence += 0.10;
      }
    }

    // Font signals - company names are often prominent
    if (fontSizeEstimate != null && fontSizeEstimate > 1.2) {
      confidence += 0.15;
    }

    if (isBold == true) {
      confidence += 0.10;
    }

    // All caps often indicates company name
    if (_isAllCaps(trimmed) && trimmed.length > 3) {
      confidence += 0.15;
    }

    // Minimum threshold
    if (confidence < 0.40) {
      return null;
    }

    return ClassificationResult(
      value: trimmed,
      type: FieldType.company,
      confidence: confidence.clamp(0.0, 0.90),
    );
  }

  bool _containsNonCompanyIndicators(String text) {
    // Contains contact patterns
    if (text.contains('@')) return true;
    if (RegExp(r'\+?\d{7,}').hasMatch(text.replaceAll(' ', ''))) return true;

    // Contains person title prefixes
    if (RegexPatterns.namePrefixes.hasMatch(text)) return true;

    // Contains address indicators
    if (RegexPatterns.addressStreet.hasMatch(text)) return true;

    // Contains job title keywords
    if (RegexPatterns.jobTitleKeywords.hasMatch(text)) return true;

    return false;
  }

  bool _isAllCaps(String text) {
    final letters = text.replaceAll(RegExp(r'[^a-zA-Z]'), '');
    if (letters.isEmpty) return false;
    return letters == letters.toUpperCase();
  }
}

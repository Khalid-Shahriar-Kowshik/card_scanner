import '../../../core/constants/regex_patterns.dart';
import '../../../domain/enums/enums.dart';
import '../field_classifier_impl.dart';
import 'classification_rule.dart';

/// Rule for detecting physical addresses.
///
/// Address detection is challenging due to high variability.
/// Uses multiple signals:
/// 1. Street/road indicators
/// 2. Floor/unit/suite indicators
/// 3. Postal/ZIP codes
/// 4. City/country names
/// 5. Position (typically at bottom of card)
class AddressRule extends ClassificationRule {
  const AddressRule();

  @override
  FieldType get targetType => FieldType.address;

  /// Address indicator words
  static const _addressKeywords = [
    // Street types
    'street', 'st', 'road', 'rd', 'avenue', 'ave', 'boulevard', 'blvd',
    'lane', 'ln', 'drive', 'dr', 'court', 'ct', 'way', 'place', 'pl',
    'circle', 'crescent', 'terrace', 'park', 'garden', 'plaza',

    // Building/unit
    'floor', 'fl', 'suite', 'ste', 'unit', 'apt', 'apartment',
    'room', 'rm', 'building', 'bldg', 'block', 'tower', 'house',
    'office', 'level',

    // General
    'address', 'location', 'p.o. box', 'po box', 'post office',
  ];

  /// Bangla address keywords
  static const _banglaAddressKeywords = [
    'রোড',
    'সড়ক',
    'লেন',
    'গলি',
    'মহল্লা',
    'এলাকা',
    'ভবন',
    'বাড়ি',
    'তলা',
    'ফ্লোর',
    'ব্লক',
    'ঢাকা',
    'চট্টগ্রাম',
    'সিলেট',
    'রাজশাহী',
    'খুলনা',
  ];

  /// Hindi address keywords
  static const _hindiAddressKeywords = [
    'रोड',
    'सड़क',
    'गली',
    'मोहल्ला',
    'क्षेत्र',
    'भवन',
    'मकान',
    'मंज़िल',
    'फ्लोर',
    'ब्लॉक',
    'दिल्ली',
    'मुंबई',
    'कोलकाता',
    'चेन्नई',
    'बैंगलोर',
  ];

  /// Common city names (expandable)
  static const _cityNames = [
    // Bangladesh
    'dhaka', 'chittagong', 'chattogram', 'sylhet', 'rajshahi',
    'khulna', 'rangpur', 'barisal', 'comilla', 'gazipur',

    // India
    'mumbai', 'delhi', 'bangalore', 'bengaluru', 'hyderabad',
    'chennai', 'kolkata', 'pune', 'ahmedabad', 'jaipur',
    'lucknow', 'kanpur', 'nagpur', 'indore', 'thane',

    // International
    'new york', 'london', 'dubai', 'singapore', 'tokyo',
    'hong kong', 'sydney', 'toronto', 'paris', 'berlin',
  ];

  /// Country names
  static const _countryNames = [
    'bangladesh',
    'india',
    'usa',
    'united states',
    'uk',
    'united kingdom',
    'canada',
    'australia',
    'uae',
    'united arab emirates',
    'singapore',
    'malaysia',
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

    // Addresses are typically longer
    if (trimmed.length < 10 || trimmed.length > 300) {
      return null;
    }

    // Skip if contains obvious non-address indicators
    if (_containsNonAddressIndicators(trimmed)) {
      return null;
    }

    double confidence = 0.0;
    final lowerText = trimmed.toLowerCase();

    // Check for address keywords
    for (final keyword in _addressKeywords) {
      if (lowerText.contains(keyword)) {
        confidence += 0.25;
        break;
      }
    }

    // Check for street pattern with number
    if (RegexPatterns.addressStreet.hasMatch(trimmed)) {
      confidence += 0.35;
    }

    // Check for floor/unit pattern
    if (RegexPatterns.addressUnit.hasMatch(trimmed)) {
      confidence += 0.20;
    }

    // Check for postal codes
    if (_hasPostalCode(trimmed)) {
      confidence += 0.25;
    }

    // Check for city names
    for (final city in _cityNames) {
      if (lowerText.contains(city)) {
        confidence += 0.25;
        break;
      }
    }

    // Check for country names
    for (final country in _countryNames) {
      if (lowerText.contains(country)) {
        confidence += 0.20;
        break;
      }
    }

    // Check Bangla address keywords
    for (final keyword in _banglaAddressKeywords) {
      if (trimmed.contains(keyword)) {
        confidence += 0.30;
        break;
      }
    }

    // Check Hindi address keywords
    for (final keyword in _hindiAddressKeywords) {
      if (trimmed.contains(keyword)) {
        confidence += 0.30;
        break;
      }
    }

    // Position signals - addresses often at bottom
    if (position != null) {
      if (position.isBottom) {
        confidence += 0.15;
      } else if (position.isMiddle) {
        confidence += 0.05;
      }
    }

    // Contains multiple commas (common in addresses)
    final commaCount = ','.allMatches(trimmed).length;
    if (commaCount >= 2) {
      confidence += 0.15;
    }

    // Contains numbers (common in addresses)
    if (RegExp(r'\d+').hasMatch(trimmed)) {
      confidence += 0.10;
    }

    // Multiple lines/parts
    final wordCount = trimmed.split(RegExp(r'\s+')).length;
    if (wordCount >= 5) {
      confidence += 0.10;
    }

    // Minimum threshold
    if (confidence < 0.45) {
      return null;
    }

    return ClassificationResult(
      value: trimmed,
      type: FieldType.address,
      confidence: confidence.clamp(0.0, 0.85),
    );
  }

  bool _containsNonAddressIndicators(String text) {
    // Contains email
    if (text.contains('@') && text.contains('.')) return true;

    // Is primarily a phone number
    final digitsOnly = text.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length >= 10 && digitsOnly.length / text.length > 0.5) {
      return true;
    }

    // Contains URL
    if (text.contains('://') || text.contains('www.')) return true;

    // Contains job title keywords without address keywords
    if (RegexPatterns.jobTitleKeywords.hasMatch(text) &&
        !_addressKeywords.any((k) => text.toLowerCase().contains(k))) {
      return true;
    }

    return false;
  }

  bool _hasPostalCode(String text) {
    // Bangladesh postal code (4 digits)
    if (RegexPatterns.postalCodeBangladesh.hasMatch(text)) return true;

    // India postal code (6 digits)
    if (RegexPatterns.postalCodeIndia.hasMatch(text)) return true;

    // US ZIP code
    if (RegexPatterns.postalCodeUSA.hasMatch(text)) return true;

    return false;
  }
}

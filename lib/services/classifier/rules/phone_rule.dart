import '../../../core/constants/regex_patterns.dart';
import '../../../domain/enums/enums.dart';
import '../field_classifier_impl.dart';
import 'classification_rule.dart';

/// Rule for detecting phone numbers.
///
/// Phone detection handles multiple formats:
/// - International (+country code)
/// - Bangladesh (01X-XXXXXXXX)
/// - India (9XXXXXXXXX)
/// - US/Canada ((XXX) XXX-XXXX)
/// - Generic (7+ digits with separators)
class PhoneRule extends ClassificationRule {
  const PhoneRule();

  @override
  FieldType get targetType => FieldType.phone;

  @override
  ClassificationResult? evaluate({
    required String text,
    required DetectedLanguage language,
    List<double>? boundingBox,
    double? fontSizeEstimate,
    bool? isBold,
    PositionContext? position,
  }) {
    // Extract phone label if present
    String? phoneLabel;
    final labelMatch = RegexPatterns.phoneLabelExtractor.firstMatch(text);
    if (labelMatch != null) {
      phoneLabel = labelMatch.group(1)?.toLowerCase();
    }

    // Try specific patterns first (higher confidence)

    // Bangladesh format
    final bdMatch = RegexPatterns.phoneBangladesh.firstMatch(text);
    if (bdMatch != null) {
      return _createResult(bdMatch.group(0)!, 0.95, phoneLabel, 'BD');
    }

    // India format
    final inMatch = RegexPatterns.phoneIndia.firstMatch(text);
    if (inMatch != null) {
      return _createResult(inMatch.group(0)!, 0.95, phoneLabel, 'IN');
    }

    // US/Canada format
    final usMatch = RegexPatterns.phoneUSA.firstMatch(text);
    if (usMatch != null) {
      return _createResult(usMatch.group(0)!, 0.95, phoneLabel, 'US');
    }

    // International format
    final intlMatch = RegexPatterns.phoneInternational.firstMatch(text);
    if (intlMatch != null) {
      final phoneText = intlMatch.group(0)!;
      // Extract digits to validate length
      final digits = phoneText.replaceAll(RegExp(r'\D'), '');
      if (digits.length >= 10 && digits.length <= 15) {
        return _createResult(phoneText, 0.93, phoneLabel, 'INTL');
      }
    }

    // Generic pattern (lower confidence)
    final genericMatch = RegexPatterns.phoneGeneric.firstMatch(text);
    if (genericMatch != null) {
      final phoneText = genericMatch.group(0)!;
      final digits = phoneText.replaceAll(RegExp(r'\D'), '');

      // Must have at least 7 digits, at most 15
      if (digits.length >= 7 && digits.length <= 15) {
        // Lower confidence for generic match
        double confidence = 0.70;

        // Boost if labeled
        if (phoneLabel != null) {
          confidence += 0.15;
        }

        // Boost if contains typical phone characters
        if (phoneText.contains('+') || phoneText.contains('(')) {
          confidence += 0.10;
        }

        return _createResult(
          phoneText,
          confidence.clamp(0.0, 0.90),
          phoneLabel,
          null,
        );
      }
    }

    return null;
  }

  ClassificationResult _createResult(
    String phone,
    double confidence,
    String? label,
    String? countryCode,
  ) {
    // Clean up the phone number
    final cleaned = phone.trim();

    return ClassificationResult(
      value: cleaned,
      type: FieldType.phone,
      confidence: confidence,
      metadata: {
        if (label != null) 'label': label,
        if (countryCode != null) 'country': countryCode,
      },
    );
  }
}

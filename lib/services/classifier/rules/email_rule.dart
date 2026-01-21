import '../../../core/constants/regex_patterns.dart';
import '../../../domain/enums/enums.dart';
import '../field_classifier_impl.dart';
import 'classification_rule.dart';

/// Rule for detecting email addresses.
///
/// Email detection is highly reliable due to the distinctive @ symbol
/// and domain pattern. This rule has one of the highest confidence scores.
class EmailRule extends ClassificationRule {
  const EmailRule();

  @override
  FieldType get targetType => FieldType.email;

  @override
  ClassificationResult? evaluate({
    required String text,
    required DetectedLanguage language,
    List<double>? boundingBox,
    double? fontSizeEstimate,
    bool? isBold,
    PositionContext? position,
  }) {
    final match = RegexPatterns.email.firstMatch(text);

    if (match != null) {
      final email = match.group(0)!;

      // Validate domain has at least one dot
      final domainPart = email.split('@').last;
      if (!domainPart.contains('.')) {
        return null;
      }

      // High confidence for valid email pattern
      double confidence = 0.95;

      // Slight boost if text is primarily the email
      if (email.length / text.length > 0.8) {
        confidence = 0.98;
      }

      // Common business email domains get extra confidence
      final commonDomains = [
        'gmail.com',
        'yahoo.com',
        'outlook.com',
        'hotmail.com',
      ];
      if (commonDomains.any((d) => domainPart.endsWith(d))) {
        confidence = 0.99;
      }

      return ClassificationResult(
        value: email.toLowerCase(),
        type: FieldType.email,
        confidence: confidence,
      );
    }

    return null;
  }
}

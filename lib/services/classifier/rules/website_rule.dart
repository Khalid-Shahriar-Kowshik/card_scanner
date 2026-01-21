import '../../../core/constants/regex_patterns.dart';
import '../../../domain/enums/enums.dart';
import '../field_classifier_impl.dart';
import 'classification_rule.dart';

/// Rule for detecting website URLs.
class WebsiteRule extends ClassificationRule {
  const WebsiteRule();

  @override
  FieldType get targetType => FieldType.website;

  @override
  ClassificationResult? evaluate({
    required String text,
    required DetectedLanguage language,
    List<double>? boundingBox,
    double? fontSizeEstimate,
    bool? isBold,
    PositionContext? position,
  }) {
    // Skip if this is clearly an email
    if (text.contains('@')) {
      return null;
    }

    // Try full URL first
    final fullMatch = RegexPatterns.urlFull.firstMatch(text);
    if (fullMatch != null) {
      return ClassificationResult(
        value: fullMatch.group(0)!,
        type: FieldType.website,
        confidence: 0.95,
      );
    }

    // Try domain-only
    final domainMatch = RegexPatterns.urlDomain.firstMatch(text);
    if (domainMatch != null) {
      final domain = domainMatch.group(0)!;

      // Validate it looks like a real domain
      if (!_isValidDomain(domain)) {
        return null;
      }

      // Determine confidence based on domain characteristics
      double confidence = 0.80;

      // Higher confidence if starts with www
      if (domain.startsWith('www.')) {
        confidence = 0.92;
      }

      // Higher confidence for common TLDs
      final commonTlds = ['.com', '.org', '.net', '.io', '.co', '.bd', '.in'];
      if (commonTlds.any((tld) => domain.endsWith(tld))) {
        confidence += 0.05;
      }

      return ClassificationResult(
        value: domain,
        type: FieldType.website,
        confidence: confidence.clamp(0.0, 0.95),
      );
    }

    return null;
  }

  bool _isValidDomain(String domain) {
    // Must have at least one dot
    if (!domain.contains('.')) return false;

    // Must not be too short
    if (domain.length < 4) return false;

    // TLD must be at least 2 characters
    final parts = domain.split('.');
    if (parts.last.length < 2) return false;

    // Avoid common false positives
    final falsePositives = ['e.g.', 'i.e.', 'etc.', 'vs.'];
    if (falsePositives.contains(domain.toLowerCase())) return false;

    return true;
  }
}

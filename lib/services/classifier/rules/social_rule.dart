import '../../../core/constants/regex_patterns.dart';
import '../../../domain/enums/enums.dart';
import '../field_classifier_impl.dart';
import 'classification_rule.dart';

/// Rule for detecting social media handles and URLs.
class SocialRule extends ClassificationRule {
  const SocialRule();

  @override
  FieldType get targetType => FieldType.social;

  @override
  ClassificationResult? evaluate({
    required String text,
    required DetectedLanguage language,
    List<double>? boundingBox,
    double? fontSizeEstimate,
    bool? isBold,
    PositionContext? position,
  }) {
    // Check for LinkedIn
    final linkedInMatch = RegexPatterns.linkedInUrl.firstMatch(text);
    if (linkedInMatch != null) {
      return ClassificationResult(
        value: linkedInMatch.group(0)!,
        type: FieldType.social,
        confidence: 0.95,
        metadata: {'platform': 'linkedin'},
      );
    }

    // Check for Twitter/X
    final twitterMatch = RegexPatterns.twitter.firstMatch(text);
    if (twitterMatch != null) {
      final handle = twitterMatch.group(0)!;
      // Ensure it's not just a random @ mention in longer text
      if (handle.length > 2) {
        return ClassificationResult(
          value: handle,
          type: FieldType.social,
          confidence: 0.90,
          metadata: {'platform': 'twitter'},
        );
      }
    }

    // Check for Facebook
    final facebookMatch = RegexPatterns.facebook.firstMatch(text);
    if (facebookMatch != null) {
      return ClassificationResult(
        value: facebookMatch.group(0)!,
        type: FieldType.social,
        confidence: 0.92,
        metadata: {'platform': 'facebook'},
      );
    }

    // Check for Instagram
    final instagramMatch = RegexPatterns.instagram.firstMatch(text);
    if (instagramMatch != null) {
      return ClassificationResult(
        value: instagramMatch.group(0)!,
        type: FieldType.social,
        confidence: 0.90,
        metadata: {'platform': 'instagram'},
      );
    }

    // Check for WhatsApp
    final whatsappMatch = RegexPatterns.whatsapp.firstMatch(text);
    if (whatsappMatch != null) {
      return ClassificationResult(
        value: whatsappMatch.group(0)!,
        type: FieldType.social,
        confidence: 0.85,
        metadata: {'platform': 'whatsapp'},
      );
    }

    // Generic @ handle (lower confidence)
    final handleMatch = RegexPatterns.socialHandle.firstMatch(text);
    if (handleMatch != null) {
      final handle = handleMatch.group(0)!;

      // Skip if it looks like an email
      if (text.contains('@') &&
          text.contains('.') &&
          text.indexOf('@') < text.lastIndexOf('.')) {
        return null;
      }

      // Must be reasonably long
      if (handle.length >= 3) {
        return ClassificationResult(
          value: handle,
          type: FieldType.social,
          confidence: 0.70,
          metadata: {'platform': 'unknown'},
        );
      }
    }

    return null;
  }
}

import '../../../core/constants/regex_patterns.dart';
import '../../../domain/enums/enums.dart';
import '../field_classifier_impl.dart';
import 'classification_rule.dart';

/// Rule for detecting job titles and designations.
///
/// Job title detection uses:
/// 1. Known job title keywords (CEO, Manager, Engineer, etc.)
/// 2. Position context (typically below name)
/// 3. Specific patterns common in business cards
class JobTitleRule extends ClassificationRule {
  const JobTitleRule();

  @override
  FieldType get targetType => FieldType.jobTitle;

  /// Comprehensive list of job title keywords/patterns
  static const _titleKeywords = [
    // C-Suite
    'ceo', 'cto', 'cfo', 'coo', 'cmo', 'cio', 'cso', 'cpo',
    'chief executive', 'chief technology', 'chief financial',
    'chief operating', 'chief marketing', 'chief information',

    // Executive
    'president', 'vice president', 'vp', 'evp', 'svp',
    'managing director', 'executive director', 'director',
    'general manager', 'regional manager', 'country manager',

    // Management
    'manager', 'head', 'lead', 'supervisor', 'coordinator',
    'team lead', 'project manager', 'product manager',
    'account manager', 'operations manager', 'sales manager',

    // Professional
    'engineer', 'developer', 'programmer', 'architect',
    'designer', 'analyst', 'consultant', 'specialist',
    'advisor', 'strategist', 'scientist', 'researcher',

    // Business
    'founder', 'co-founder', 'owner', 'proprietor', 'partner',
    'associate', 'executive', 'officer', 'representative',
    'agent', 'broker', 'trader',

    // Administrative
    'secretary', 'assistant', 'administrator', 'clerk',
    'receptionist', 'coordinator',

    // Technical
    'software', 'hardware', 'systems', 'network', 'data',
    'security', 'cloud', 'devops', 'qa', 'quality',

    // Other common titles
    'senior', 'junior', 'principal', 'staff', 'intern',
  ];

  /// Bangla job title keywords
  static const _banglaTitleKeywords = [
    'ব্যবস্থাপক',
    'পরিচালক',
    'প্রধান',
    'সভাপতি',
    'সচিব',
    'কর্মকর্তা',
    'প্রকৌশলী',
    'ডাক্তার',
    'শিক্ষক',
    'অধ্যাপক',
    'হিসাবরক্ষক',
    'সহকারী',
    'নির্বাহী',
  ];

  /// Hindi job title keywords
  static const _hindiTitleKeywords = [
    'प्रबंधक',
    'निदेशक',
    'प्रमुख',
    'अध्यक्ष',
    'सचिव',
    'अधिकारी',
    'इंजीनियर',
    'डॉक्टर',
    'शिक्षक',
    'प्रोफेसर',
    'लेखाकार',
    'सहायक',
    'कार्यकारी',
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
    if (trimmed.length < 2 || trimmed.length > 100) {
      return null;
    }

    // Skip if contains obvious non-title indicators
    if (_containsNonTitleIndicators(trimmed)) {
      return null;
    }

    double confidence = 0.0;

    // Check for job title keywords using regex
    if (RegexPatterns.jobTitleKeywords.hasMatch(trimmed)) {
      confidence += 0.55;
    }

    // Check against our keyword list
    final lowerText = trimmed.toLowerCase();
    for (final keyword in _titleKeywords) {
      if (lowerText.contains(keyword)) {
        confidence += 0.45;
        break;
      }
    }

    // Check Bangla keywords
    for (final keyword in _banglaTitleKeywords) {
      if (trimmed.contains(keyword)) {
        confidence += 0.50;
        break;
      }
    }

    // Check Hindi keywords
    for (final keyword in _hindiTitleKeywords) {
      if (trimmed.contains(keyword)) {
        confidence += 0.50;
        break;
      }
    }

    // Check for "of" pattern (e.g., "Head of Engineering")
    if (lowerText.contains(' of ')) {
      confidence += 0.15;
    }

    // Check for department patterns
    final departments = [
      'sales',
      'marketing',
      'engineering',
      'finance',
      'hr',
      'human resources',
      'operations',
      'product',
      'design',
      'research',
      'development',
      'it',
      'legal',
      'admin',
    ];

    for (final dept in departments) {
      if (lowerText.contains(dept)) {
        confidence += 0.10;
        break;
      }
    }

    // Position signals
    if (position != null) {
      // Job titles typically appear in top or middle region
      if (position.isTop || position.isMiddle) {
        confidence += 0.10;
      }
    }

    // Font signals - titles are often slightly smaller than names
    if (fontSizeEstimate != null) {
      if (fontSizeEstimate >= 0.9 && fontSizeEstimate <= 1.3) {
        confidence += 0.05;
      }
    }

    // Minimum threshold
    if (confidence < 0.40) {
      return null;
    }

    return ClassificationResult(
      value: trimmed,
      type: FieldType.jobTitle,
      confidence: confidence.clamp(0.0, 0.90),
    );
  }

  bool _containsNonTitleIndicators(String text) {
    final lower = text.toLowerCase();

    // Contains contact patterns
    if (text.contains('@')) return true;
    if (RegExp(r'\+?\d{7,}').hasMatch(text.replaceAll(' ', ''))) return true;

    // Contains address indicators
    if (RegexPatterns.addressStreet.hasMatch(text)) return true;

    // Contains company suffix (but the whole text is company name)
    if (RegexPatterns.companySuffixes.hasMatch(text) &&
        !_titleKeywords.any((k) => lower.contains(k))) {
      return true;
    }

    return false;
  }
}

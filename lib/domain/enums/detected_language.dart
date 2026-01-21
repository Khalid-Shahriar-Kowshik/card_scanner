/// Represents detected languages in OCR text.
///
/// We support three primary languages based on requirements:
/// - English (Latin script)
/// - Bangla (Bengali script)
/// - Hindi (Devanagari script)
enum DetectedLanguage {
  /// English or other Latin-script languages
  english('en', 'English', 'Latin', '🇬🇧'),

  /// Bangla / Bengali
  bangla('bn', 'বাংলা', 'Bengali', '🇧🇩'),

  /// Hindi
  hindi('hi', 'हिंदी', 'Devanagari', '🇮🇳'),

  /// Mixed or undetermined language
  mixed('mixed', 'Mixed', 'Multiple', '🌐'),

  /// Could not detect language
  unknown('unknown', 'Unknown', 'Unknown', '❓');

  const DetectedLanguage(this.code, this.displayName, this.script, this.flag);

  /// ISO 639-1 language code
  final String code;

  /// Native display name
  final String displayName;

  /// Script/writing system name
  final String script;

  /// Flag emoji for visual representation
  final String flag;

  /// Returns true if this language uses right-to-left script
  /// (None of our supported languages are RTL, but useful for future)
  bool get isRTL => false;

  /// Returns the ML Kit language tag for OCR
  String get mlKitTag => switch (this) {
    DetectedLanguage.english => 'en',
    DetectedLanguage.bangla => 'bn',
    DetectedLanguage.hindi => 'hi',
    DetectedLanguage.mixed => 'und',
    DetectedLanguage.unknown => 'und',
  };

  /// Creates from ISO language code
  static DetectedLanguage fromCode(String code) {
    return DetectedLanguage.values.firstWhere(
      (l) => l.code == code.toLowerCase(),
      orElse: () => DetectedLanguage.unknown,
    );
  }
}

/// Enumeration of all supported business card field types.
///
/// The order matters for display priority - fields are typically
/// shown in this order on the detail screen.
enum FieldType {
  /// Person's name (may include title like Dr., Mr., etc.)
  name('Name', '👤'),

  /// Job title / designation
  jobTitle('Job Title', '💼'),

  /// Company or organization name
  company('Company', '🏢'),

  /// Phone number (mobile, office, fax)
  phone('Phone', '📞'),

  /// Email address
  email('Email', '✉️'),

  /// Website URL
  website('Website', '🌐'),

  /// Physical address
  address('Address', '📍'),

  /// Social media handle or URL (LinkedIn, Twitter, etc.)
  social('Social', '🔗'),

  /// Any field that couldn't be categorized
  unknown('Other', '📝');

  const FieldType(this.displayName, this.emoji);

  /// Human-readable name for UI display
  final String displayName;

  /// Emoji icon for visual representation
  final String emoji;

  /// Alias for UI code compatibility - maps to 'social'
  static FieldType get socialMedia => FieldType.social;

  /// Alias for UI code compatibility - maps to 'unknown'
  static FieldType get other => FieldType.unknown;

  /// Label for display (alias for displayName)
  String get label => displayName;

  /// Returns true if this field type typically appears only once per card
  bool get isSingular => switch (this) {
    FieldType.name => true,
    FieldType.company => true,
    FieldType.address => true,
    _ => false,
  };

  /// Returns true if this field type can have multiple values
  bool get isMultiple => !isSingular;

  /// Priority for sorting (lower = higher priority)
  int get sortPriority => index;
}

/// Comprehensive regex patterns for business card field detection.
///
/// These patterns are designed to handle various international formats,
/// especially focusing on English, Bangla, and Hindi contexts.
///
/// ## Pattern Design Philosophy
///
/// 1. **Permissive but precise**: Capture valid variants without false positives
/// 2. **International-aware**: Support country codes, scripts, formats
/// 3. **Business card specific**: Tuned for typical business card layouts
class RegexPatterns {
  RegexPatterns._();

  // ============ EMAIL PATTERNS ============

  /// Standard email pattern - handles most common formats
  /// Matches: john@example.com, john.doe@company.co.uk
  static final email = RegExp(
    r'[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}',
    caseSensitive: false,
  );

  // ============ PHONE PATTERNS ============

  /// International phone with country code
  /// Matches: +880 1712345678, +91 9876543210, +1 (555) 123-4567
  static final phoneInternational = RegExp(
    r'\+\d{1,3}[\s.-]?\(?\d{1,4}\)?[\s.-]?\d{1,4}[\s.-]?\d{1,4}[\s.-]?\d{0,4}',
  );

  /// Bangladesh phone numbers
  /// Matches: 01712345678, +880 1712345678, 880-1712345678
  static final phoneBangladesh = RegExp(r'(?:\+?880[\s.-]?)?0?1[3-9]\d{8}');

  /// Indian phone numbers
  /// Matches: 9876543210, +91 9876543210, 091-9876543210
  static final phoneIndia = RegExp(r'(?:\+?91[\s.-]?)?[6-9]\d{9}');

  /// US/Canada phone numbers
  /// Matches: (555) 123-4567, 555-123-4567, +1 555 123 4567
  static final phoneUSA = RegExp(
    r'(?:\+?1[\s.-]?)?\(?[2-9]\d{2}\)?[\s.-]?\d{3}[\s.-]?\d{4}',
  );

  /// Generic phone (fallback) - 7+ digits with separators
  static final phoneGeneric = RegExp(r'[\d\s.()+/-]{7,20}');

  /// Phone with label (Office:, Mobile:, Tel:, etc.)
  static final phoneLabeledPattern = RegExp(
    r'(?:(?:phone|tel|mobile|cell|office|fax|direct|work|home)[\s.:]*)?'
    r'[\d\s.()+/-]{7,20}',
    caseSensitive: false,
  );

  /// Extract phone label
  static final phoneLabelExtractor = RegExp(
    r'(phone|tel|mobile|cell|office|fax|direct|work|home)[\s.:]*',
    caseSensitive: false,
  );

  // ============ WEBSITE PATTERNS ============

  /// Full URL with protocol
  /// Matches: https://www.example.com, http://example.com/path
  static final urlFull = RegExp(
    r'https?://[a-zA-Z0-9][-a-zA-Z0-9]*(?:\.[a-zA-Z0-9][-a-zA-Z0-9]*)+[/\w\-.?&=%#]*',
    caseSensitive: false,
  );

  /// Domain without protocol
  /// Matches: www.example.com, example.com
  static final urlDomain = RegExp(
    r'(?:www\.)?[a-zA-Z0-9][-a-zA-Z0-9]*(?:\.[a-zA-Z0-9][-a-zA-Z0-9]*)+',
    caseSensitive: false,
  );

  // ============ SOCIAL MEDIA PATTERNS ============

  /// LinkedIn URL or handle
  static final linkedIn = RegExp(
    r'(?:linkedin\.com/in/|linkedin\.com/company/|@)?[a-zA-Z0-9_-]{3,100}',
    caseSensitive: false,
  );

  /// LinkedIn URL specifically
  static final linkedInUrl = RegExp(
    r'(?:https?://)?(?:www\.)?linkedin\.com/(?:in|company)/[a-zA-Z0-9_-]+/?',
    caseSensitive: false,
  );

  /// Twitter/X handle or URL
  static final twitter = RegExp(
    r'(?:twitter\.com/|x\.com/|@)[a-zA-Z0-9_]{1,15}',
    caseSensitive: false,
  );

  /// Facebook URL
  static final facebook = RegExp(
    r'(?:https?://)?(?:www\.)?facebook\.com/[a-zA-Z0-9._-]+/?',
    caseSensitive: false,
  );

  /// Instagram handle or URL
  static final instagram = RegExp(
    r'(?:instagram\.com/|@)[a-zA-Z0-9._]{1,30}',
    caseSensitive: false,
  );

  /// WhatsApp (often just a phone number with label)
  static final whatsapp = RegExp(
    r'(?:whatsapp|wa)[\s.:]*[\d\s.+()-]{7,20}',
    caseSensitive: false,
  );

  /// Generic social handle (@ mention)
  static final socialHandle = RegExp(r'@[a-zA-Z0-9._]{1,50}');

  // ============ ADDRESS PATTERNS ============

  /// Street address indicators
  static final addressStreet = RegExp(
    r'\d+[\s,]+(?:[\w\s]+)?(?:street|st|road|rd|avenue|ave|boulevard|blvd|lane|ln|drive|dr|court|ct|way|place|pl)\.?',
    caseSensitive: false,
  );

  /// Floor/Suite/Unit indicators
  static final addressUnit = RegExp(
    r'(?:floor|fl|suite|ste|unit|apt|apartment|room|rm)[\s.:]*\d+[a-zA-Z]?',
    caseSensitive: false,
  );

  /// Postal/ZIP code patterns
  static final postalCodeBangladesh = RegExp(r'\b\d{4}\b');
  static final postalCodeIndia = RegExp(r'\b\d{6}\b');
  static final postalCodeUSA = RegExp(r'\b\d{5}(?:-\d{4})?\b');
  static final postalCodeGeneric = RegExp(r'\b[A-Z0-9]{3,10}\b');

  /// City/Country keywords (partial list - expandable)
  static final cityKeywords = RegExp(
    r'\b(?:dhaka|chittagong|sylhet|rajshahi|khulna|mumbai|delhi|kolkata|chennai|bangalore|new york|london|tokyo|singapore|dubai)\b',
    caseSensitive: false,
  );

  // ============ NAME PATTERNS ============

  /// Common name prefixes/titles
  static final namePrefixes = RegExp(
    r'\b(?:Mr|Mrs|Ms|Miss|Dr|Prof|Engr|Eng|Md|Mohammad|Mohammed|Mohd|Sri|Shri|Smt|Begum|Sheikh)\.?\s+',
    caseSensitive: false,
  );

  /// Suffixes that might follow a name
  static final nameSuffixes = RegExp(
    r'\s+(?:Jr|Sr|II|III|IV|PhD|MD|MBA|CPA|Esq)\.?$',
    caseSensitive: false,
  );

  /// Capitalized words (potential name)
  static final capitalizedWords = RegExp(r'\b[A-Z][a-z]+(?:\s+[A-Z][a-z]+)+\b');

  // ============ COMPANY PATTERNS ============

  /// Company suffixes/indicators
  static final companySuffixes = RegExp(
    r'\b(?:Ltd|Limited|Inc|Incorporated|Corp|Corporation|LLC|LLP|Pvt|Private|Co|Company|Group|Holdings|International|Intl|Solutions|Services|Technologies|Tech|Consulting|Associates|Partners|Enterprise|Industries|Bank|Hospital|University|Institute|Foundation)\.?\b',
    caseSensitive: false,
  );

  // ============ JOB TITLE PATTERNS ============

  /// Common job title keywords
  static final jobTitleKeywords = RegExp(
    r'\b(?:CEO|CTO|CFO|COO|CMO|CIO|President|Vice President|VP|Director|Manager|Executive|Officer|Head|Lead|Senior|Junior|Chief|Principal|Associate|Assistant|Consultant|Analyst|Engineer|Developer|Designer|Architect|Specialist|Coordinator|Administrator|Supervisor|Representative|Agent|Advisor|Strategist|Partner|Founder|Co-Founder|Owner|Proprietor|Chairman|Chairperson|Secretary|Treasurer)\b',
    caseSensitive: false,
  );

  /// Job titles in Bangla (common ones)
  static final jobTitleBangla = RegExp(
    r'(?:ব্যবস্থাপনা|পরিচালক|প্রধান|সভাপতি|সচিব|কর্মকর্তা|প্রকৌশলী|ডাক্তার|শিক্ষক)',
  );

  /// Job titles in Hindi (common ones)
  static final jobTitleHindi = RegExp(
    r'(?:प्रबंधक|निदेशक|प्रमुख|अध्यक्ष|सचिव|अधिकारी|इंजीनियर|डॉक्टर|शिक्षक)',
  );

  // ============ UTILITY PATTERNS ============

  /// Multiple whitespace normalizer
  static final multipleWhitespace = RegExp(r'\s+');

  /// Non-printable characters
  static final nonPrintable = RegExp(r'[\x00-\x1F\x7F]');

  /// Only digits
  static final digitsOnly = RegExp(r'^\d+$');

  /// Only letters (including Unicode)
  static final lettersOnly = RegExp(r'^[\p{L}\s]+$', unicode: true);

  // ============ SCRIPT DETECTION ============

  /// Bengali/Bangla script (Unicode range)
  static final bengaliScript = RegExp(r'[\u0980-\u09FF]');

  /// Devanagari script (Hindi) (Unicode range)
  static final devanagariScript = RegExp(r'[\u0900-\u097F]');

  /// Latin script
  static final latinScript = RegExp(r'[a-zA-Z]');

  /// Check if text contains Bengali script
  static bool containsBengali(String text) => bengaliScript.hasMatch(text);

  /// Check if text contains Devanagari script
  static bool containsDevanagari(String text) =>
      devanagariScript.hasMatch(text);

  /// Check if text contains Latin script
  static bool containsLatin(String text) => latinScript.hasMatch(text);
}

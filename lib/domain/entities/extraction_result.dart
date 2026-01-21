import 'package:equatable/equatable.dart';
import '../enums/enums.dart';

/// Represents a text block extracted from OCR with layout information.
///
/// This is the raw output from the OCR engine before field classification.
/// Layout information is crucial for intelligent field categorization.
class TextBlock extends Equatable {
  /// The extracted text content
  final String text;

  /// Bounding box as percentages [left, top, right, bottom]
  final List<double> boundingBox;

  /// Individual lines within this block
  final List<TextLine> lines;

  /// Detected language of this block
  final DetectedLanguage language;

  /// Font size estimate (relative, 1.0 = normal)
  final double fontSizeEstimate;

  /// Whether this text appears to be bold
  final bool isBold;

  const TextBlock({
    required this.text,
    required this.boundingBox,
    required this.lines,
    this.language = DetectedLanguage.unknown,
    this.fontSizeEstimate = 1.0,
    this.isBold = false,
  });

  /// Returns the center Y position (0.0 = top, 1.0 = bottom)
  double get centerY => (boundingBox[1] + boundingBox[3]) / 2;

  /// Returns the center X position (0.0 = left, 1.0 = right)
  double get centerX => (boundingBox[0] + boundingBox[2]) / 2;

  /// Returns the height as percentage of image
  double get height => boundingBox[3] - boundingBox[1];

  /// Returns the width as percentage of image
  double get width => boundingBox[2] - boundingBox[0];

  /// Returns true if this block is in the top third of the card
  bool get isInTopRegion => centerY < 0.33;

  /// Returns true if this block is in the middle third
  bool get isInMiddleRegion => centerY >= 0.33 && centerY < 0.66;

  /// Returns true if this block is in the bottom third
  bool get isInBottomRegion => centerY >= 0.66;

  /// Returns true if this appears to be a header (large, top, bold)
  bool get looksLikeHeader =>
      isInTopRegion && (fontSizeEstimate > 1.2 || isBold);

  @override
  List<Object?> get props => [
    text,
    boundingBox,
    lines,
    language,
    fontSizeEstimate,
    isBold,
  ];
}

/// Represents a single line of text within a TextBlock.
class TextLine extends Equatable {
  /// The text content of this line
  final String text;

  /// Bounding box as percentages [left, top, right, bottom]
  final List<double> boundingBox;

  /// Individual elements (words) in this line
  final List<TextElement> elements;

  const TextLine({
    required this.text,
    required this.boundingBox,
    required this.elements,
  });

  @override
  List<Object?> get props => [text, boundingBox, elements];
}

/// Represents a single word/element within a TextLine.
class TextElement extends Equatable {
  /// The text content
  final String text;

  /// Bounding box as percentages [left, top, right, bottom]
  final List<double> boundingBox;

  const TextElement({required this.text, required this.boundingBox});

  @override
  List<Object?> get props => [text, boundingBox];
}

/// The complete result of OCR processing on an image.
class ExtractionResult extends Equatable {
  /// All extracted text blocks
  final List<TextBlock> blocks;

  /// The full concatenated text
  final String fullText;

  /// Which side this extraction is from
  final CardSide side;

  /// Primary detected language
  final DetectedLanguage primaryLanguage;

  /// All detected languages
  final Set<DetectedLanguage> allLanguages;

  /// Processing time in milliseconds
  final int processingTimeMs;

  /// Overall confidence of the OCR (0.0 - 1.0)
  final double ocrConfidence;

  /// Whether preprocessing was applied
  final bool wasPreprocessed;

  /// Any warnings or notes from processing
  final List<String> warnings;

  const ExtractionResult({
    required this.blocks,
    required this.fullText,
    required this.side,
    required this.primaryLanguage,
    required this.allLanguages,
    required this.processingTimeMs,
    required this.ocrConfidence,
    this.wasPreprocessed = false,
    this.warnings = const [],
  });

  /// Returns true if extraction found meaningful text
  bool get hasText => blocks.isNotEmpty && fullText.trim().isNotEmpty;

  /// Returns the number of text blocks
  int get blockCount => blocks.length;

  /// Returns total line count across all blocks
  int get lineCount => blocks.fold(0, (sum, b) => sum + b.lines.length);

  /// Returns blocks sorted by vertical position (top to bottom)
  List<TextBlock> get blocksByPosition {
    final sorted = List<TextBlock>.from(blocks);
    sorted.sort((a, b) => a.centerY.compareTo(b.centerY));
    return sorted;
  }

  @override
  List<Object?> get props => [
    blocks,
    fullText,
    side,
    primaryLanguage,
    allLanguages,
    processingTimeMs,
    ocrConfidence,
    wasPreprocessed,
    warnings,
  ];
}

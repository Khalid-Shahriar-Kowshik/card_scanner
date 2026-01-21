import 'package:drift/drift.dart';

/// Database table for storing business cards.
///
/// This is the primary table - each row represents one scanned business card.
/// Related data (fields, images) are in separate tables with foreign keys.
class CardsTable extends Table {
  /// Primary key - UUID
  TextColumn get id => text()();

  /// User-visible title (defaults to name or "Untitled Card")
  TextColumn get title => text().withLength(min: 1, max: 200)();

  /// Optional user notes
  TextColumn get notes => text().nullable()();

  /// Front image path (required)
  TextColumn get frontImagePath => text()();

  /// Front image thumbnail path
  TextColumn get frontThumbnailPath => text().nullable()();

  /// Back image path (optional)
  TextColumn get backImagePath => text().nullable()();

  /// Back image thumbnail path
  TextColumn get backThumbnailPath => text().nullable()();

  /// Primary detected language code (en, bn, hi, mixed, unknown)
  TextColumn get primaryLanguage => text().withDefault(const Constant('en'))();

  /// All detected languages as comma-separated codes
  TextColumn get detectedLanguages =>
      text().withDefault(const Constant('en'))();

  /// Overall confidence score (0.0 - 1.0)
  RealColumn get overallConfidence => real().withDefault(const Constant(0.0))();

  /// Is this card marked as favorite
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();

  /// Tags as comma-separated values
  TextColumn get tags => text().withDefault(const Constant(''))();

  /// Creation timestamp
  DateTimeColumn get createdAt => dateTime()();

  /// Last update timestamp
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>>? get uniqueKeys => null;
}

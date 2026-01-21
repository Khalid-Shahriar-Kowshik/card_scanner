import 'package:drift/drift.dart';
import 'cards_table.dart';

/// Database table for storing extracted fields from business cards.
///
/// Each card can have multiple fields. Fields store both the raw value
/// and classification metadata.
class FieldsTable extends Table {
  /// Primary key - UUID
  TextColumn get id => text()();

  /// Foreign key to cards table
  TextColumn get cardId => text().references(CardsTable, #id)();

  /// The extracted text value
  TextColumn get value => text()();

  /// Normalized/cleaned value
  TextColumn get normalizedValue => text()();

  /// Field type (name, phone, email, company, jobTitle, address, website, social, unknown)
  TextColumn get type => text()();

  /// Classification confidence (0.0 - 1.0)
  RealColumn get confidence => real()();

  /// Source side (front, back)
  TextColumn get source => text()();

  /// Detected language code
  TextColumn get language => text().withDefault(const Constant('en'))();

  /// Whether user manually edited this field
  BoolColumn get isManuallyEdited =>
      boolean().withDefault(const Constant(false))();

  /// Bounding box as JSON string [left, top, right, bottom]
  TextColumn get boundingBox => text().nullable()();

  /// Additional metadata as JSON
  TextColumn get metadata => text().nullable()();

  /// Sort order for display
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

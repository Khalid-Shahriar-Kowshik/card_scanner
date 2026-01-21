import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/fields_table.dart';

part 'fields_dao.g.dart';

/// Data Access Object for Fields table operations.
@DriftAccessor(tables: [FieldsTable])
class FieldsDao extends DatabaseAccessor<AppDatabase> with _$FieldsDaoMixin {
  FieldsDao(super.db);

  /// Get all fields for a card
  Future<List<FieldsTableData>> getFieldsForCard(String cardId) {
    return (select(fieldsTable)
          ..where((t) => t.cardId.equals(cardId))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
  }

  /// Watch fields for a card (reactive)
  Stream<List<FieldsTableData>> watchFieldsForCard(String cardId) {
    return (select(fieldsTable)
          ..where((t) => t.cardId.equals(cardId))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .watch();
  }

  /// Get a single field by ID
  Future<FieldsTableData?> getFieldById(String id) {
    return (select(
      fieldsTable,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  /// Insert a new field
  Future<void> insertField(FieldsTableCompanion field) {
    return into(fieldsTable).insert(field);
  }

  /// Insert multiple fields
  Future<void> insertFields(List<FieldsTableCompanion> fields) {
    return batch((batch) {
      batch.insertAll(fieldsTable, fields);
    });
  }

  /// Update a field
  Future<bool> updateField(FieldsTableCompanion field) {
    return update(fieldsTable).replace(field);
  }

  /// Delete a field
  Future<int> deleteField(String id) {
    return (delete(fieldsTable)..where((t) => t.id.equals(id))).go();
  }

  /// Delete all fields for a card
  Future<int> deleteFieldsForCard(String cardId) {
    return (delete(fieldsTable)..where((t) => t.cardId.equals(cardId))).go();
  }

  /// Get fields by type for a card
  Future<List<FieldsTableData>> getFieldsByType(String cardId, String type) {
    return (select(fieldsTable)
          ..where((t) => t.cardId.equals(cardId) & t.type.equals(type))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
  }

  /// Search fields by value
  Future<List<FieldsTableData>> searchFields(String query) {
    final searchPattern = '%$query%';
    return (select(fieldsTable)..where(
          (t) =>
              t.value.like(searchPattern) |
              t.normalizedValue.like(searchPattern),
        ))
        .get();
  }

  /// Update sort order for fields
  Future<void> updateSortOrders(Map<String, int> fieldOrders) {
    return batch((batch) {
      for (final entry in fieldOrders.entries) {
        batch.update(
          fieldsTable,
          FieldsTableCompanion(sortOrder: Value(entry.value)),
          where: (t) => t.id.equals(entry.key),
        );
      }
    });
  }
}

import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/cards_table.dart';
import '../tables/fields_table.dart';

part 'cards_dao.g.dart';

/// Data Access Object for Cards table operations.
///
/// Provides type-safe database operations for business cards.
@DriftAccessor(tables: [CardsTable, FieldsTable])
class CardsDao extends DatabaseAccessor<AppDatabase> with _$CardsDaoMixin {
  CardsDao(super.db);

  /// Get all cards ordered by most recent first
  Future<List<CardsTableData>> getAllCards() {
    return (select(
      cardsTable,
    )..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])).get();
  }

  /// Get all cards as a stream for reactive UI
  Stream<List<CardsTableData>> watchAllCards() {
    return (select(
      cardsTable,
    )..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])).watch();
  }

  /// Get cards with pagination
  Future<List<CardsTableData>> getCardsPaginated({
    required int limit,
    required int offset,
    bool? favoritesOnly,
  }) {
    var query = select(cardsTable)
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])
      ..limit(limit, offset: offset);

    if (favoritesOnly == true) {
      query = query..where((t) => t.isFavorite.equals(true));
    }

    return query.get();
  }

  /// Get a single card by ID
  Future<CardsTableData?> getCardById(String id) {
    return (select(
      cardsTable,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  /// Watch a single card
  Stream<CardsTableData?> watchCard(String id) {
    return (select(
      cardsTable,
    )..where((t) => t.id.equals(id))).watchSingleOrNull();
  }

  /// Insert a new card
  Future<void> insertCard(CardsTableCompanion card) {
    return into(cardsTable).insert(card);
  }

  /// Update an existing card
  Future<bool> updateCard(CardsTableCompanion card) {
    return update(cardsTable).replace(card);
  }

  /// Delete a card by ID
  Future<int> deleteCard(String id) {
    return (delete(cardsTable)..where((t) => t.id.equals(id))).go();
  }

  /// Delete multiple cards
  Future<int> deleteCards(List<String> ids) {
    return (delete(cardsTable)..where((t) => t.id.isIn(ids))).go();
  }

  /// Search cards by text (searches title and notes)
  Future<List<CardsTableData>> searchCards(String query) {
    final searchPattern = '%$query%';
    return (select(cardsTable)
          ..where(
            (t) => t.title.like(searchPattern) | t.notes.like(searchPattern),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get();
  }

  /// Search cards including field values
  Future<List<CardsTableData>> searchCardsWithFields(String query) async {
    final searchPattern = '%$query%';

    // Get card IDs that match in fields
    final matchingFieldCardIds =
        await (selectOnly(fieldsTable, distinct: true)
              ..addColumns([fieldsTable.cardId])
              ..where(
                fieldsTable.value.like(searchPattern) |
                    fieldsTable.normalizedValue.like(searchPattern),
              ))
            .map((row) => row.read(fieldsTable.cardId)!)
            .get();

    // Get cards that match in title/notes OR have matching fields
    return (select(cardsTable)
          ..where(
            (t) =>
                t.title.like(searchPattern) |
                t.notes.like(searchPattern) |
                t.id.isIn(matchingFieldCardIds),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get();
  }

  /// Get cards by tag
  Future<List<CardsTableData>> getCardsByTag(String tag) {
    return (select(cardsTable)
          ..where((t) => t.tags.like('%$tag%'))
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get();
  }

  /// Get favorite cards
  Future<List<CardsTableData>> getFavoriteCards() {
    return (select(cardsTable)
          ..where((t) => t.isFavorite.equals(true))
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get();
  }

  /// Get all unique tags
  Future<List<String>> getAllTags() async {
    final cards =
        await (selectOnly(cardsTable)
              ..addColumns([cardsTable.tags])
              ..where(cardsTable.tags.length.isBiggerThanValue(0)))
            .get();

    final tags = <String>{};
    for (final row in cards) {
      final cardTags = row.read(cardsTable.tags);
      if (cardTags != null && cardTags.isNotEmpty) {
        tags.addAll(cardTags.split(',').map((t) => t.trim()));
      }
    }

    return tags.toList()..sort();
  }

  /// Get card count
  Future<int> getCardCount() async {
    final count = cardsTable.id.count();
    final query = selectOnly(cardsTable)..addColumns([count]);
    final result = await query.getSingle();
    return result.read(count) ?? 0;
  }

  /// Toggle favorite status
  Future<void> toggleFavorite(String id) async {
    final card = await getCardById(id);
    if (card != null) {
      await (update(cardsTable)..where((t) => t.id.equals(id))).write(
        CardsTableCompanion(
          isFavorite: Value(!card.isFavorite),
          updatedAt: Value(DateTime.now()),
        ),
      );
    }
  }
}

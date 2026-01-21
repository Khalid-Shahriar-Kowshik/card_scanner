import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/card_repository.dart';
import '../datasources/local/database/app_database.dart';
import '../datasources/local/database/daos/cards_dao.dart';
import '../datasources/local/database/daos/fields_dao.dart';
import '../mappers/card_mapper.dart';
import '../mappers/field_mapper.dart';

/// Implementation of CardRepository using Drift database.
class CardRepositoryImpl implements CardRepository {
  final CardsDao _cardsDao;
  final FieldsDao _fieldsDao;

  CardRepositoryImpl({required CardsDao cardsDao, required FieldsDao fieldsDao})
    : _cardsDao = cardsDao,
      _fieldsDao = fieldsDao;

  @override
  Future<Either<Failure, List<BusinessCard>>> getAllCards() async {
    try {
      final cardRows = await _cardsDao.getAllCards();
      final cards = await _convertToBusinessCards(cardRows);
      return Right(cards);
    } catch (e, stack) {
      return Left(
        DatabaseFailure(
          message: 'Failed to fetch cards',
          originalError: e,
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<BusinessCard>>> getCardsPaginated({
    required int page,
    required int pageSize,
    String? searchQuery,
    List<String>? tags,
    bool? favoritesOnly,
  }) async {
    try {
      List<CardsTableData> cardRows;

      if (searchQuery != null && searchQuery.isNotEmpty) {
        cardRows = await _cardsDao.searchCardsWithFields(searchQuery);
        // Apply pagination manually for search results
        final start = page * pageSize;
        final end = start + pageSize;
        if (start < cardRows.length) {
          cardRows = cardRows.sublist(
            start,
            end > cardRows.length ? cardRows.length : end,
          );
        } else {
          cardRows = [];
        }
      } else {
        cardRows = await _cardsDao.getCardsPaginated(
          limit: pageSize,
          offset: page * pageSize,
          favoritesOnly: favoritesOnly,
        );
      }

      // Filter by tags if specified
      if (tags != null && tags.isNotEmpty) {
        cardRows = cardRows.where((card) {
          final cardTags = card.tags.split(',').map((t) => t.trim()).toSet();
          return tags.any((tag) => cardTags.contains(tag));
        }).toList();
      }

      final cards = await _convertToBusinessCards(cardRows);
      return Right(cards);
    } catch (e, stack) {
      return Left(
        DatabaseFailure(
          message: 'Failed to fetch cards',
          originalError: e,
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, BusinessCard>> getCardById(String id) async {
    try {
      final cardRow = await _cardsDao.getCardById(id);
      if (cardRow == null) {
        return Left(DatabaseFailure.notFound('Card', id));
      }

      final fields = await _fieldsDao.getFieldsForCard(id);
      final domainFields = fields.map(FieldMapper.toDomain).toList();

      return Right(CardMapper.toDomain(data: cardRow, fields: domainFields));
    } catch (e, stack) {
      return Left(
        DatabaseFailure(
          message: 'Failed to fetch card',
          originalError: e,
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, BusinessCard>> saveCard(BusinessCard card) async {
    try {
      // Save card
      await _cardsDao.insertCard(CardMapper.toCompanion(card));

      // Save fields
      final fieldCompanions = FieldMapper.toCompanions(card.fields, card.id);
      await _fieldsDao.insertFields(fieldCompanions);

      return Right(card);
    } catch (e, stack) {
      return Left(
        DatabaseFailure(
          message: 'Failed to save card',
          originalError: e,
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, BusinessCard>> updateCard(BusinessCard card) async {
    try {
      // Update card
      await _cardsDao.updateCard(CardMapper.toCompanion(card));

      // Replace fields (delete old, insert new)
      await _fieldsDao.deleteFieldsForCard(card.id);
      final fieldCompanions = FieldMapper.toCompanions(card.fields, card.id);
      await _fieldsDao.insertFields(fieldCompanions);

      return Right(card);
    } catch (e, stack) {
      return Left(
        DatabaseFailure(
          message: 'Failed to update card',
          originalError: e,
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> deleteCard(String id) async {
    try {
      // Delete fields first (foreign key constraint)
      await _fieldsDao.deleteFieldsForCard(id);
      // Delete card
      await _cardsDao.deleteCard(id);
      return const Right(null);
    } catch (e, stack) {
      return Left(
        DatabaseFailure(
          message: 'Failed to delete card',
          originalError: e,
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> deleteCards(List<String> ids) async {
    try {
      for (final id in ids) {
        await _fieldsDao.deleteFieldsForCard(id);
      }
      await _cardsDao.deleteCards(ids);
      return const Right(null);
    } catch (e, stack) {
      return Left(
        DatabaseFailure(
          message: 'Failed to delete cards',
          originalError: e,
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<BusinessCard>>> searchCards(String query) async {
    try {
      final cardRows = await _cardsDao.searchCardsWithFields(query);
      final cards = await _convertToBusinessCards(cardRows);
      return Right(cards);
    } catch (e, stack) {
      return Left(
        DatabaseFailure(
          message: 'Failed to search cards',
          originalError: e,
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<String>>> getAllTags() async {
    try {
      final tags = await _cardsDao.getAllTags();
      return Right(tags);
    } catch (e, stack) {
      return Left(
        DatabaseFailure(
          message: 'Failed to fetch tags',
          originalError: e,
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<BusinessCard>>> getCardsByTag(String tag) async {
    try {
      final cardRows = await _cardsDao.getCardsByTag(tag);
      final cards = await _convertToBusinessCards(cardRows);
      return Right(cards);
    } catch (e, stack) {
      return Left(
        DatabaseFailure(
          message: 'Failed to fetch cards by tag',
          originalError: e,
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<BusinessCard>>> getFavoriteCards() async {
    try {
      final cardRows = await _cardsDao.getFavoriteCards();
      final cards = await _convertToBusinessCards(cardRows);
      return Right(cards);
    } catch (e, stack) {
      return Left(
        DatabaseFailure(
          message: 'Failed to fetch favorite cards',
          originalError: e,
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, int>> getCardCount() async {
    try {
      final count = await _cardsDao.getCardCount();
      return Right(count);
    } catch (e, stack) {
      return Left(
        DatabaseFailure(
          message: 'Failed to get card count',
          originalError: e,
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Stream<List<BusinessCard>> watchAllCards() {
    return _cardsDao.watchAllCards().asyncMap((cardRows) async {
      return _convertToBusinessCards(cardRows);
    });
  }

  @override
  Stream<BusinessCard?> watchCard(String id) {
    return _cardsDao.watchCard(id).asyncMap((cardRow) async {
      if (cardRow == null) return null;

      final fields = await _fieldsDao.getFieldsForCard(id);
      final domainFields = fields.map(FieldMapper.toDomain).toList();

      return CardMapper.toDomain(data: cardRow, fields: domainFields);
    });
  }

  // Helper method to convert card rows to business cards
  Future<List<BusinessCard>> _convertToBusinessCards(
    List<CardsTableData> cardRows,
  ) async {
    final cards = <BusinessCard>[];

    for (final cardRow in cardRows) {
      final fields = await _fieldsDao.getFieldsForCard(cardRow.id);
      final domainFields = fields.map(FieldMapper.toDomain).toList();

      cards.add(CardMapper.toDomain(data: cardRow, fields: domainFields));
    }

    return cards;
  }
}

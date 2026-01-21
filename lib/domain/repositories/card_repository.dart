import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/entities.dart';

/// Repository interface for BusinessCard CRUD operations.
///
/// This defines the contract for data persistence, following the
/// Repository pattern from Clean Architecture. The implementation
/// can use SQLite, Hive, or any other storage mechanism.
abstract class CardRepository {
  /// Get all cards, sorted by most recent first
  Future<Either<Failure, List<BusinessCard>>> getAllCards();

  /// Get cards with pagination
  Future<Either<Failure, List<BusinessCard>>> getCardsPaginated({
    required int page,
    required int pageSize,
    String? searchQuery,
    List<String>? tags,
    bool? favoritesOnly,
  });

  /// Get a single card by ID
  Future<Either<Failure, BusinessCard>> getCardById(String id);

  /// Save a new card (returns the saved card with generated ID if needed)
  Future<Either<Failure, BusinessCard>> saveCard(BusinessCard card);

  /// Update an existing card
  Future<Either<Failure, BusinessCard>> updateCard(BusinessCard card);

  /// Delete a card by ID
  Future<Either<Failure, void>> deleteCard(String id);

  /// Delete multiple cards
  Future<Either<Failure, void>> deleteCards(List<String> ids);

  /// Search cards by text (searches across all fields)
  Future<Either<Failure, List<BusinessCard>>> searchCards(String query);

  /// Get all unique tags across all cards
  Future<Either<Failure, List<String>>> getAllTags();

  /// Get cards by tag
  Future<Either<Failure, List<BusinessCard>>> getCardsByTag(String tag);

  /// Get favorite cards
  Future<Either<Failure, List<BusinessCard>>> getFavoriteCards();

  /// Get card count
  Future<Either<Failure, int>> getCardCount();

  /// Stream of all cards (for reactive UI)
  Stream<List<BusinessCard>> watchAllCards();

  /// Stream of a single card
  Stream<BusinessCard?> watchCard(String id);
}

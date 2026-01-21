import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:equatable/equatable.dart';

import '../../core/di/providers.dart';
import '../../domain/entities/entities.dart';

/// State for the cards list
class CardsState extends Equatable {
  final List<BusinessCard> cards;
  final bool isLoading;
  final String? error;
  final String searchQuery;
  final List<String> selectedTags;
  final bool showFavoritesOnly;
  final int totalCount;

  const CardsState({
    this.cards = const [],
    this.isLoading = false,
    this.error,
    this.searchQuery = '',
    this.selectedTags = const [],
    this.showFavoritesOnly = false,
    this.totalCount = 0,
  });

  CardsState copyWith({
    List<BusinessCard>? cards,
    bool? isLoading,
    String? error,
    bool clearError = false,
    String? searchQuery,
    List<String>? selectedTags,
    bool? showFavoritesOnly,
    int? totalCount,
  }) {
    return CardsState(
      cards: cards ?? this.cards,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      searchQuery: searchQuery ?? this.searchQuery,
      selectedTags: selectedTags ?? this.selectedTags,
      showFavoritesOnly: showFavoritesOnly ?? this.showFavoritesOnly,
      totalCount: totalCount ?? this.totalCount,
    );
  }

  @override
  List<Object?> get props => [
    cards,
    isLoading,
    error,
    searchQuery,
    selectedTags,
    showFavoritesOnly,
    totalCount,
  ];
}

/// Notifier for managing cards list state
class CardsNotifier extends StateNotifier<CardsState> {
  final Ref _ref;

  CardsNotifier(this._ref) : super(const CardsState()) {
    loadCards();
  }

  /// Load all cards
  Future<void> loadCards() async {
    state = state.copyWith(isLoading: true, clearError: true);

    final repository = _ref.read(cardRepositoryProvider);
    final result = await repository.getAllCards();

    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, error: failure.message),
      (cards) => state = state.copyWith(
        isLoading: false,
        cards: cards,
        totalCount: cards.length,
      ),
    );
  }

  /// Search cards
  Future<void> search(String query) async {
    state = state.copyWith(searchQuery: query, isLoading: true);

    if (query.isEmpty) {
      await loadCards();
      return;
    }

    final repository = _ref.read(cardRepositoryProvider);
    final result = await repository.searchCards(query);

    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, error: failure.message),
      (cards) => state = state.copyWith(isLoading: false, cards: cards),
    );
  }

  /// Toggle favorites filter
  void toggleFavoritesFilter() {
    state = state.copyWith(showFavoritesOnly: !state.showFavoritesOnly);
    loadCards();
  }

  /// Add a new card
  Future<bool> addCard(BusinessCard card) async {
    final repository = _ref.read(cardRepositoryProvider);
    final result = await repository.saveCard(card);

    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return false;
      },
      (savedCard) {
        state = state.copyWith(
          cards: [savedCard, ...state.cards],
          totalCount: state.totalCount + 1,
        );
        return true;
      },
    );
  }

  /// Update a card
  Future<bool> updateCard(BusinessCard card) async {
    final repository = _ref.read(cardRepositoryProvider);
    final result = await repository.updateCard(card);

    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return false;
      },
      (updatedCard) {
        final updatedCards = state.cards.map((c) {
          return c.id == card.id ? updatedCard : c;
        }).toList();
        state = state.copyWith(cards: updatedCards);
        return true;
      },
    );
  }

  /// Delete a card
  Future<bool> deleteCard(String id) async {
    final repository = _ref.read(cardRepositoryProvider);
    final imageRepo = _ref.read(imageRepositoryProvider);

    // Delete images first
    await imageRepo.deleteCardImages(id);

    // Delete card
    final result = await repository.deleteCard(id);

    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return false;
      },
      (_) {
        final updatedCards = state.cards.where((c) => c.id != id).toList();
        state = state.copyWith(
          cards: updatedCards,
          totalCount: state.totalCount - 1,
        );
        return true;
      },
    );
  }

  /// Toggle favorite for a card
  Future<void> toggleFavorite(String id) async {
    final cardIndex = state.cards.indexWhere((c) => c.id == id);
    if (cardIndex == -1) return;

    final card = state.cards[cardIndex];
    final updatedCard = card.toggleFavorite();

    final repository = _ref.read(cardRepositoryProvider);
    final result = await repository.updateCard(updatedCard);

    result.fold((failure) => state = state.copyWith(error: failure.message), (
      _,
    ) {
      final updatedCards = List<BusinessCard>.from(state.cards);
      updatedCards[cardIndex] = updatedCard;
      state = state.copyWith(cards: updatedCards);
    });
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

/// Provider for cards state
final cardsProvider = StateNotifierProvider<CardsNotifier, CardsState>((ref) {
  return CardsNotifier(ref);
});

/// Provider for filtered cards based on current filters
final filteredCardsProvider = Provider<List<BusinessCard>>((ref) {
  final state = ref.watch(cardsProvider);
  var cards = state.cards;

  // Apply favorites filter
  if (state.showFavoritesOnly) {
    cards = cards.where((c) => c.isFavorite).toList();
  }

  // Apply tag filter
  if (state.selectedTags.isNotEmpty) {
    cards = cards.where((c) {
      return state.selectedTags.any((tag) => c.tags.contains(tag));
    }).toList();
  }

  return cards;
});

/// Provider for all tags
final allTagsProvider = FutureProvider<List<String>>((ref) async {
  final repository = ref.watch(cardRepositoryProvider);
  final result = await repository.getAllTags();
  return result.fold((failure) => [], (tags) => tags);
});

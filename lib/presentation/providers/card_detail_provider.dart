import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:equatable/equatable.dart';

import '../../core/di/providers.dart';
import '../../domain/entities/entities.dart';

/// State for viewing/editing a single card
class CardDetailState extends Equatable {
  final BusinessCard? card;
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final bool isEditing;
  final List<CardField> editedFields;

  const CardDetailState({
    this.card,
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.isEditing = false,
    this.editedFields = const [],
  });

  CardDetailState copyWith({
    BusinessCard? card,
    bool clearCard = false,
    bool? isLoading,
    bool? isSaving,
    String? error,
    bool clearError = false,
    bool? isEditing,
    List<CardField>? editedFields,
  }) {
    return CardDetailState(
      card: clearCard ? null : (card ?? this.card),
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : (error ?? this.error),
      isEditing: isEditing ?? this.isEditing,
      editedFields: editedFields ?? this.editedFields,
    );
  }

  @override
  List<Object?> get props => [
    card,
    isLoading,
    isSaving,
    error,
    isEditing,
    editedFields,
  ];
}

/// Notifier for card detail state
class CardDetailNotifier extends StateNotifier<CardDetailState> {
  final Ref _ref;
  final String cardId;

  CardDetailNotifier(this._ref, this.cardId) : super(const CardDetailState()) {
    loadCard();
  }

  /// Load the card
  Future<void> loadCard() async {
    state = state.copyWith(isLoading: true, clearError: true);

    final repository = _ref.read(cardRepositoryProvider);
    final result = await repository.getCardById(cardId);

    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, error: failure.message),
      (card) => state = state.copyWith(
        isLoading: false,
        card: card,
        editedFields: card.fields,
      ),
    );
  }

  /// Enter edit mode
  void startEditing() {
    if (state.card != null) {
      state = state.copyWith(
        isEditing: true,
        editedFields: List.from(state.card!.fields),
      );
    }
  }

  /// Cancel editing
  void cancelEditing() {
    state = state.copyWith(
      isEditing: false,
      editedFields: state.card?.fields ?? [],
    );
  }

  /// Update a field during editing
  void updateField(String fieldId, CardField updatedField) {
    final updatedFields = state.editedFields.map((f) {
      return f.id == fieldId ? updatedField.markAsEdited() : f;
    }).toList();
    state = state.copyWith(editedFields: updatedFields);
  }

  /// Add a new field
  void addField(CardField field) {
    state = state.copyWith(editedFields: [...state.editedFields, field]);
  }

  /// Remove a field
  void removeField(String fieldId) {
    state = state.copyWith(
      editedFields: state.editedFields.where((f) => f.id != fieldId).toList(),
    );
  }

  /// Save changes
  Future<bool> saveChanges({String? title, String? notes}) async {
    if (state.card == null) return false;

    state = state.copyWith(isSaving: true, clearError: true);

    final updatedCard = state.card!.copyWith(
      title: title ?? state.card!.title,
      notes: notes ?? state.card!.notes,
      fields: state.editedFields,
      updatedAt: DateTime.now(),
    );

    final repository = _ref.read(cardRepositoryProvider);
    final result = await repository.updateCard(updatedCard);

    return result.fold(
      (failure) {
        state = state.copyWith(isSaving: false, error: failure.message);
        return false;
      },
      (card) {
        state = state.copyWith(isSaving: false, isEditing: false, card: card);
        return true;
      },
    );
  }

  /// Toggle favorite
  Future<void> toggleFavorite() async {
    if (state.card == null) return;

    final updatedCard = state.card!.toggleFavorite();

    final repository = _ref.read(cardRepositoryProvider);
    final result = await repository.updateCard(updatedCard);

    result.fold(
      (failure) => state = state.copyWith(error: failure.message),
      (card) => state = state.copyWith(card: card),
    );
  }

  /// Add a tag
  Future<void> addTag(String tag) async {
    if (state.card == null) return;
    if (state.card!.tags.contains(tag)) return;

    final updatedCard = state.card!.addTag(tag);

    final repository = _ref.read(cardRepositoryProvider);
    final result = await repository.updateCard(updatedCard);

    result.fold(
      (failure) => state = state.copyWith(error: failure.message),
      (card) => state = state.copyWith(card: card),
    );
  }

  /// Remove a tag
  Future<void> removeTag(String tag) async {
    if (state.card == null) return;

    final updatedCard = state.card!.removeTag(tag);

    final repository = _ref.read(cardRepositoryProvider);
    final result = await repository.updateCard(updatedCard);

    result.fold(
      (failure) => state = state.copyWith(error: failure.message),
      (card) => state = state.copyWith(card: card),
    );
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

/// Provider family for card detail (parameterized by card ID)
final cardDetailProvider =
    StateNotifierProvider.family<CardDetailNotifier, CardDetailState, String>((
      ref,
      cardId,
    ) {
      return CardDetailNotifier(ref, cardId);
    });

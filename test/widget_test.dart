// Business Card Scanner - Widget Tests
//
// These tests verify the basic widget rendering and interactions.
// Uses mocked providers to isolate from database/services.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dartz/dartz.dart';

import 'package:card_scanner/app/app.dart';
import 'package:card_scanner/core/di/providers.dart';
import 'package:card_scanner/core/errors/failures.dart';
import 'package:card_scanner/domain/entities/entities.dart';
import 'package:card_scanner/domain/enums/enums.dart';
import 'package:card_scanner/domain/repositories/card_repository.dart';
import 'package:card_scanner/presentation/providers/cards_provider.dart';

// =============================================================================
// MOCK IMPLEMENTATIONS
// =============================================================================

/// Mock Card Repository that returns empty list
class MockCardRepository implements CardRepository {
  final List<BusinessCard> _cards = [];

  @override
  Future<Either<Failure, List<BusinessCard>>> getAllCards() async {
    return Right(_cards);
  }

  @override
  Future<Either<Failure, List<BusinessCard>>> getCardsPaginated({
    required int page,
    required int pageSize,
    String? searchQuery,
    List<String>? tags,
    bool? favoritesOnly,
  }) async {
    return Right(_cards);
  }

  @override
  Future<Either<Failure, BusinessCard>> getCardById(String id) async {
    final card = _cards.where((c) => c.id == id).firstOrNull;
    if (card != null) {
      return Right(card);
    }
    return Left(DatabaseFailure.notFound('Card', id));
  }

  @override
  Future<Either<Failure, BusinessCard>> saveCard(BusinessCard card) async {
    _cards.add(card);
    return Right(card);
  }

  @override
  Future<Either<Failure, BusinessCard>> updateCard(BusinessCard card) async {
    final index = _cards.indexWhere((c) => c.id == card.id);
    if (index >= 0) {
      _cards[index] = card;
    }
    return Right(card);
  }

  @override
  Future<Either<Failure, void>> deleteCard(String id) async {
    _cards.removeWhere((c) => c.id == id);
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> deleteCards(List<String> ids) async {
    _cards.removeWhere((c) => ids.contains(c.id));
    return const Right(null);
  }

  @override
  Future<Either<Failure, List<BusinessCard>>> searchCards(String query) async {
    final results = _cards
        .where((c) => c.title.toLowerCase().contains(query.toLowerCase()))
        .toList();
    return Right(results);
  }

  @override
  Future<Either<Failure, List<String>>> getAllTags() async {
    final tags = _cards.expand((c) => c.tags).toSet().toList();
    return Right(tags);
  }

  @override
  Future<Either<Failure, List<BusinessCard>>> getCardsByTag(String tag) async {
    return Right(_cards.where((c) => c.tags.contains(tag)).toList());
  }

  @override
  Future<Either<Failure, List<BusinessCard>>> getFavoriteCards() async {
    return Right(_cards.where((c) => c.isFavorite).toList());
  }

  @override
  Future<Either<Failure, int>> getCardCount() async {
    return Right(_cards.length);
  }

  @override
  Stream<List<BusinessCard>> watchAllCards() {
    return Stream.value(_cards);
  }

  @override
  Stream<BusinessCard?> watchCard(String id) {
    return Stream.value(_cards.where((c) => c.id == id).firstOrNull);
  }
}

// =============================================================================
// TEST HELPER
// =============================================================================

/// Creates a testable app with mocked providers
Widget createTestableApp({List<Override> overrides = const []}) {
  return ProviderScope(
    overrides: [
      // Override card repository with mock
      cardRepositoryProvider.overrideWithValue(MockCardRepository()),
      ...overrides,
    ],
    child: const CardScannerApp(),
  );
}

// =============================================================================
// TESTS
// =============================================================================

void main() {
  group('App Initialization', () {
    testWidgets('App loads and shows home screen', (WidgetTester tester) async {
      await tester.pumpWidget(createTestableApp());

      // Allow time for providers to initialize
      await tester.pumpAndSettle();

      // The app should show "My Cards" title on home screen
      // SliverAppBar.large creates both collapsed and expanded titles, so we expect at least 1
      expect(find.text('My Cards'), findsAtLeastNWidgets(1));
    });

    testWidgets('App shows empty state when no cards', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(createTestableApp());
      await tester.pumpAndSettle();

      // Should show some empty state indicator
      // This could be an icon, text, or illustration
      expect(find.byIcon(Icons.credit_card_off), findsOneWidget);
    });

    testWidgets('Scan FAB is visible on home screen', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(createTestableApp());
      await tester.pumpAndSettle();

      // FAB should be visible for scanning
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });
  });

  group('Home Screen UI', () {
    testWidgets('Search icon is visible', (WidgetTester tester) async {
      await tester.pumpWidget(createTestableApp());
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('Favorites filter icon is visible', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(createTestableApp());
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    });

    testWidgets('Tapping search shows search field', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(createTestableApp());
      await tester.pumpAndSettle();

      // Tap search icon
      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();

      // Search field should appear - SliverAppBar may create duplicate widgets
      expect(find.byType(TextField), findsAtLeastNWidgets(1));
      expect(find.byIcon(Icons.close), findsOneWidget);
    });
  });

  group('Cards Provider', () {
    test('CardsState has correct initial values', () {
      const state = CardsState();

      expect(state.cards, isEmpty);
      expect(state.isLoading, isFalse);
      expect(state.error, isNull);
      expect(state.searchQuery, isEmpty);
      expect(state.showFavoritesOnly, isFalse);
    });

    test('CardsState copyWith works correctly', () {
      const state = CardsState();
      final newState = state.copyWith(isLoading: true, searchQuery: 'test');

      expect(newState.isLoading, isTrue);
      expect(newState.searchQuery, 'test');
      expect(newState.cards, isEmpty); // Unchanged
    });
  });

  group('Business Card Entity', () {
    test('BusinessCard creation with required fields', () {
      final card = BusinessCard(
        id: 'test-id',
        title: 'John Doe',
        frontImage: CardImage(
          id: 'img-1',
          side: CardSide.front,
          filePath: '/path/to/image.jpg',
          width: 1920,
          height: 1080,
          fileSize: 1024,
          capturedAt: DateTime.now(),
        ),
        fields: const [],
        primaryLanguage: DetectedLanguage.english,
        detectedLanguages: {DetectedLanguage.english},
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        overallConfidence: 0.95,
      );

      expect(card.id, 'test-id');
      expect(card.title, 'John Doe');
      expect(card.isFavorite, isFalse);
    });

    test('BusinessCard toggleFavorite works', () {
      final card = BusinessCard(
        id: 'test-id',
        title: 'John Doe',
        frontImage: CardImage(
          id: 'img-1',
          side: CardSide.front,
          filePath: '/path/to/image.jpg',
          width: 1920,
          height: 1080,
          fileSize: 1024,
          capturedAt: DateTime.now(),
        ),
        fields: const [],
        primaryLanguage: DetectedLanguage.english,
        detectedLanguages: {DetectedLanguage.english},
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        overallConfidence: 0.95,
      );

      expect(card.isFavorite, isFalse);

      final favorited = card.toggleFavorite();
      expect(favorited.isFavorite, isTrue);

      final unfavorited = favorited.toggleFavorite();
      expect(unfavorited.isFavorite, isFalse);
    });
  });

  group('CardField Entity', () {
    test('CardField creation with required fields', () {
      final field = CardField(
        id: 'field-1',
        value: 'john@example.com',
        normalizedValue: 'john@example.com',
        type: FieldType.email,
        confidence: 0.95,
        source: CardSide.front,
      );

      expect(field.type, FieldType.email);
      expect(field.confidence, 0.95);
      expect(field.needsReview, isFalse); // High confidence
    });

    test('CardField needsReview for low confidence', () {
      final field = CardField(
        id: 'field-1',
        value: 'unclear text',
        normalizedValue: 'unclear text',
        type: FieldType.unknown,
        confidence: 0.4,
        source: CardSide.front,
      );

      expect(field.needsReview, isTrue); // Low confidence
    });

    test('CardField markAsEdited sets confidence to 1.0', () {
      final field = CardField(
        id: 'field-1',
        value: 'test',
        normalizedValue: 'test',
        type: FieldType.name,
        confidence: 0.5,
        source: CardSide.front,
      );

      final edited = field.markAsEdited();
      expect(edited.confidence, 1.0);
      expect(edited.isManuallyEdited, isTrue);
    });
  });

  group('FieldType Enum', () {
    test('FieldType has correct display names', () {
      expect(FieldType.name.displayName, 'Name');
      expect(FieldType.email.displayName, 'Email');
      expect(FieldType.phone.displayName, 'Phone');
      expect(FieldType.company.displayName, 'Company');
      expect(FieldType.website.displayName, 'Website');
    });

    test('FieldType label getter works', () {
      expect(FieldType.name.label, 'Name');
      expect(FieldType.jobTitle.label, 'Job Title');
    });

    test('FieldType singular detection works', () {
      expect(FieldType.name.isSingular, isTrue);
      expect(FieldType.company.isSingular, isTrue);
      expect(FieldType.phone.isSingular, isFalse);
      expect(FieldType.email.isSingular, isFalse);
    });
  });

  group('DetectedLanguage Enum', () {
    test('DetectedLanguage has correct codes', () {
      expect(DetectedLanguage.english.code, 'en');
      expect(DetectedLanguage.bangla.code, 'bn');
      expect(DetectedLanguage.hindi.code, 'hi');
    });

    test('DetectedLanguage fromCode works', () {
      expect(DetectedLanguage.fromCode('en'), DetectedLanguage.english);
      expect(DetectedLanguage.fromCode('bn'), DetectedLanguage.bangla);
      expect(DetectedLanguage.fromCode('hi'), DetectedLanguage.hindi);
      expect(DetectedLanguage.fromCode('xx'), DetectedLanguage.unknown);
    });

    test('DetectedLanguage has flag emojis', () {
      expect(DetectedLanguage.english.flag, '🇬🇧');
      expect(DetectedLanguage.bangla.flag, '🇧🇩');
      expect(DetectedLanguage.hindi.flag, '🇮🇳');
    });
  });
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../presentation/screens/home/home_screen.dart';
import '../presentation/screens/scan/scan_screen.dart';
import '../presentation/screens/detail/card_detail_screen.dart';
import '../presentation/screens/edit/edit_card_screen.dart';

/// Router configuration using GoRouter
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      // Home screen - cards list
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),

      // Scan workflow
      GoRoute(
        path: '/scan',
        name: 'scan',
        builder: (context, state) => const ScanScreen(),
      ),

      // Card detail
      GoRoute(
        path: '/card/:id',
        name: 'card-detail',
        builder: (context, state) {
          final cardId = state.pathParameters['id']!;
          return CardDetailScreen(cardId: cardId);
        },
      ),

      // Edit card
      GoRoute(
        path: '/card/:id/edit',
        name: 'card-edit',
        builder: (context, state) {
          final cardId = state.pathParameters['id']!;
          return EditCardScreen(cardId: cardId);
        },
      ),
    ],

    // Error handling
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              state.uri.toString(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.go('/'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
});

/// Navigation helper extensions
extension NavigationExtensions on BuildContext {
  /// Navigate to scan screen
  void goToScan() => push('/scan');

  /// Navigate to card detail
  void goToCardDetail(String cardId) => push('/card/$cardId');

  /// Navigate to edit card
  void goToEditCard(String cardId) => push('/card/$cardId/edit');

  /// Go back or to home
  void goBackOrHome() {
    if (canPop()) {
      pop();
    } else {
      go('/');
    }
  }
}

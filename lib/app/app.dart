import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'theme/app_theme.dart';
import 'router.dart';
import '../presentation/providers/theme_provider.dart';

/// Main application widget
class CardScannerApp extends ConsumerWidget {
  const CardScannerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final primaryColor = ref.watch(primaryColorProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Card Scanner',
      debugShowCheckedModeBanner: false,

      // Theme configuration
      theme: AppTheme.light(seedColor: primaryColor),
      darkTheme: AppTheme.dark(seedColor: primaryColor),
      themeMode: themeMode,

      // Router configuration
      routerConfig: router,
    );
  }
}

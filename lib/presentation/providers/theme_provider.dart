import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Theme mode provider
final themeModeProvider = StateProvider<ThemeMode>((ref) {
  return ThemeMode.system;
});

/// Primary color provider (for customization)
final primaryColorProvider = StateProvider<Color>((ref) {
  return const Color(0xFF6750A4); // Material 3 purple
});

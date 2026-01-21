import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/local/database/app_database.dart';
import '../../data/datasources/local/database/daos/cards_dao.dart';
import '../../data/datasources/local/database/daos/fields_dao.dart';
import '../../data/repositories/card_repository_impl.dart';
import '../../data/repositories/image_repository_impl.dart';
import '../../domain/repositories/card_repository.dart';
import '../../domain/repositories/image_repository.dart';
import '../../domain/services/ocr_service.dart';
import '../../domain/services/classifier_service.dart';
import '../../services/ocr/ocr_service_impl.dart';
import '../../services/classifier/field_classifier_impl.dart';

/// =========================================
/// DATABASE PROVIDERS
/// =========================================

/// The main database instance
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

/// Cards DAO
final cardsDaoProvider = Provider<CardsDao>((ref) {
  return ref.watch(databaseProvider).cardsDao;
});

/// Fields DAO
final fieldsDaoProvider = Provider<FieldsDao>((ref) {
  return ref.watch(databaseProvider).fieldsDao;
});

/// =========================================
/// REPOSITORY PROVIDERS
/// =========================================

/// Card repository
final cardRepositoryProvider = Provider<CardRepository>((ref) {
  return CardRepositoryImpl(
    cardsDao: ref.watch(cardsDaoProvider),
    fieldsDao: ref.watch(fieldsDaoProvider),
  );
});

/// Image repository
final imageRepositoryProvider = Provider<ImageRepository>((ref) {
  return ImageRepositoryImpl();
});

/// =========================================
/// SERVICE PROVIDERS
/// =========================================

/// OCR service
final ocrServiceProvider = Provider<OcrService>((ref) {
  final service = OcrServiceImpl();
  // Dispose not needed as ML Kit manages its own resources
  return service;
});

/// Field classifier service
final classifierServiceProvider = Provider<ClassifierService>((ref) {
  return ClassifierServiceImpl();
});

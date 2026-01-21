import 'package:drift/drift.dart';

import '../datasources/local/database/app_database.dart';
import '../../domain/entities/entities.dart';
import '../../domain/enums/enums.dart';

/// Mapper for converting between database models and domain entities for Cards.
class CardMapper {
  /// Convert database row to domain entity
  static BusinessCard toDomain({
    required CardsTableData data,
    required List<CardField> fields,
  }) {
    return BusinessCard(
      id: data.id,
      title: data.title,
      notes: data.notes,
      frontImage: CardImage(
        id: '${data.id}_front',
        side: CardSide.front,
        filePath: data.frontImagePath,
        width: 0, // Would need to be stored or calculated
        height: 0,
        fileSize: 0,
        capturedAt: data.createdAt,
        thumbnailPath: data.frontThumbnailPath,
      ),
      backImage: data.backImagePath != null
          ? CardImage(
              id: '${data.id}_back',
              side: CardSide.back,
              filePath: data.backImagePath!,
              width: 0,
              height: 0,
              fileSize: 0,
              capturedAt: data.createdAt,
              thumbnailPath: data.backThumbnailPath,
            )
          : null,
      fields: fields,
      primaryLanguage: DetectedLanguage.fromCode(data.primaryLanguage),
      detectedLanguages: data.detectedLanguages
          .split(',')
          .map((code) => DetectedLanguage.fromCode(code.trim()))
          .toSet(),
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      isFavorite: data.isFavorite,
      tags: data.tags.isEmpty
          ? []
          : data.tags.split(',').map((t) => t.trim()).toList(),
      overallConfidence: data.overallConfidence,
    );
  }

  /// Convert domain entity to database companion for insert/update
  static CardsTableCompanion toCompanion(BusinessCard card) {
    return CardsTableCompanion(
      id: Value(card.id),
      title: Value(card.title),
      notes: Value(card.notes),
      frontImagePath: Value(card.frontImage.filePath),
      frontThumbnailPath: Value(card.frontImage.thumbnailPath),
      backImagePath: Value(card.backImage?.filePath),
      backThumbnailPath: Value(card.backImage?.thumbnailPath),
      primaryLanguage: Value(card.primaryLanguage.code),
      detectedLanguages: Value(
        card.detectedLanguages.map((l) => l.code).join(','),
      ),
      overallConfidence: Value(card.overallConfidence),
      isFavorite: Value(card.isFavorite),
      tags: Value(card.tags.join(',')),
      createdAt: Value(card.createdAt),
      updatedAt: Value(card.updatedAt),
    );
  }
}

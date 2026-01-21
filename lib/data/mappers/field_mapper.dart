import 'dart:convert';
import 'package:drift/drift.dart';

import '../datasources/local/database/app_database.dart';
import '../../domain/entities/entities.dart';
import '../../domain/enums/enums.dart';

/// Mapper for converting between database models and domain entities for Fields.
class FieldMapper {
  /// Convert database row to domain entity
  static CardField toDomain(FieldsTableData data) {
    return CardField(
      id: data.id,
      value: data.value,
      normalizedValue: data.normalizedValue,
      type: _parseFieldType(data.type),
      confidence: data.confidence,
      source: _parseCardSide(data.source),
      language: DetectedLanguage.fromCode(data.language),
      isManuallyEdited: data.isManuallyEdited,
      boundingBox: data.boundingBox != null
          ? List<double>.from(jsonDecode(data.boundingBox!))
          : null,
      metadata: data.metadata != null
          ? Map<String, dynamic>.from(jsonDecode(data.metadata!))
          : null,
    );
  }

  /// Convert domain entity to database companion
  static FieldsTableCompanion toCompanion(
    CardField field,
    String cardId,
    int sortOrder,
  ) {
    return FieldsTableCompanion(
      id: Value(field.id),
      cardId: Value(cardId),
      value: Value(field.value),
      normalizedValue: Value(field.normalizedValue),
      type: Value(field.type.name),
      confidence: Value(field.confidence),
      source: Value(field.source.name),
      language: Value(field.language.code),
      isManuallyEdited: Value(field.isManuallyEdited),
      boundingBox: Value(
        field.boundingBox != null ? jsonEncode(field.boundingBox) : null,
      ),
      metadata: Value(
        field.metadata != null ? jsonEncode(field.metadata) : null,
      ),
      sortOrder: Value(sortOrder),
    );
  }

  /// Convert list of domain fields to companions
  static List<FieldsTableCompanion> toCompanions(
    List<CardField> fields,
    String cardId,
  ) {
    return fields.asMap().entries.map((entry) {
      return toCompanion(entry.value, cardId, entry.key);
    }).toList();
  }

  /// Parse field type from string
  static FieldType _parseFieldType(String value) {
    return FieldType.values.firstWhere(
      (t) => t.name == value,
      orElse: () => FieldType.unknown,
    );
  }

  /// Parse card side from string
  static CardSide _parseCardSide(String value) {
    return CardSide.values.firstWhere(
      (s) => s.name == value,
      orElse: () => CardSide.front,
    );
  }
}

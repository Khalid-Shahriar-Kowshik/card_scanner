import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../../../../core/constants/app_constants.dart';
import 'tables/cards_table.dart';
import 'tables/fields_table.dart';
import 'daos/cards_dao.dart';
import 'daos/fields_dao.dart';

part 'app_database.g.dart';

/// The main Drift database for the Card Scanner app.
///
/// ## Why Drift over Hive/Isar?
///
/// 1. **Type Safety**: Compile-time SQL validation
/// 2. **Relational**: Proper foreign keys for Card→Fields relationship
/// 3. **Querying**: Complex queries with JOINs for search
/// 4. **Migrations**: Built-in schema migration support
/// 5. **Reactive**: Stream-based queries for live UI updates
///
/// ## Schema Overview
///
/// ```
/// ┌─────────────────┐       ┌─────────────────┐
/// │   CardsTable    │───1:N─│  FieldsTable    │
/// ├─────────────────┤       ├─────────────────┤
/// │ id (PK)         │       │ id (PK)         │
/// │ title           │       │ cardId (FK)     │
/// │ notes           │       │ value           │
/// │ frontImagePath  │       │ normalizedValue │
/// │ backImagePath   │       │ type            │
/// │ primaryLanguage │       │ confidence      │
/// │ createdAt       │       │ source          │
/// │ updatedAt       │       │ language        │
/// │ ...             │       │ ...             │
/// └─────────────────┘       └─────────────────┘
/// ```
@DriftDatabase(tables: [CardsTable, FieldsTable], daos: [CardsDao, FieldsDao])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// For testing with in-memory database
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => AppConstants.databaseVersion;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Handle future migrations here
        // Example:
        // if (from < 2) {
        //   await m.addColumn(cardsTable, cardsTable.newColumn);
        // }
      },
      beforeOpen: (details) async {
        // Enable foreign keys
        await customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }
}

/// Opens a connection to the SQLite database.
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, AppConstants.databaseName));
    return NativeDatabase.createInBackground(file);
  });
}

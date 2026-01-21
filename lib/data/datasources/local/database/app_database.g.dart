// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CardsTableTable extends CardsTable
    with TableInfo<$CardsTableTable, CardsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 200),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _frontImagePathMeta =
      const VerificationMeta('frontImagePath');
  @override
  late final GeneratedColumn<String> frontImagePath = GeneratedColumn<String>(
      'front_image_path', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _frontThumbnailPathMeta =
      const VerificationMeta('frontThumbnailPath');
  @override
  late final GeneratedColumn<String> frontThumbnailPath =
      GeneratedColumn<String>('front_thumbnail_path', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _backImagePathMeta =
      const VerificationMeta('backImagePath');
  @override
  late final GeneratedColumn<String> backImagePath = GeneratedColumn<String>(
      'back_image_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _backThumbnailPathMeta =
      const VerificationMeta('backThumbnailPath');
  @override
  late final GeneratedColumn<String> backThumbnailPath =
      GeneratedColumn<String>('back_thumbnail_path', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _primaryLanguageMeta =
      const VerificationMeta('primaryLanguage');
  @override
  late final GeneratedColumn<String> primaryLanguage = GeneratedColumn<String>(
      'primary_language', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('en'));
  static const VerificationMeta _detectedLanguagesMeta =
      const VerificationMeta('detectedLanguages');
  @override
  late final GeneratedColumn<String> detectedLanguages =
      GeneratedColumn<String>('detected_languages', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant('en'));
  static const VerificationMeta _overallConfidenceMeta =
      const VerificationMeta('overallConfidence');
  @override
  late final GeneratedColumn<double> overallConfidence =
      GeneratedColumn<double>('overall_confidence', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(0.0));
  static const VerificationMeta _isFavoriteMeta =
      const VerificationMeta('isFavorite');
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
      'is_favorite', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_favorite" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
      'tags', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        title,
        notes,
        frontImagePath,
        frontThumbnailPath,
        backImagePath,
        backThumbnailPath,
        primaryLanguage,
        detectedLanguages,
        overallConfidence,
        isFavorite,
        tags,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cards_table';
  @override
  VerificationContext validateIntegrity(Insertable<CardsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('front_image_path')) {
      context.handle(
          _frontImagePathMeta,
          frontImagePath.isAcceptableOrUnknown(
              data['front_image_path']!, _frontImagePathMeta));
    } else if (isInserting) {
      context.missing(_frontImagePathMeta);
    }
    if (data.containsKey('front_thumbnail_path')) {
      context.handle(
          _frontThumbnailPathMeta,
          frontThumbnailPath.isAcceptableOrUnknown(
              data['front_thumbnail_path']!, _frontThumbnailPathMeta));
    }
    if (data.containsKey('back_image_path')) {
      context.handle(
          _backImagePathMeta,
          backImagePath.isAcceptableOrUnknown(
              data['back_image_path']!, _backImagePathMeta));
    }
    if (data.containsKey('back_thumbnail_path')) {
      context.handle(
          _backThumbnailPathMeta,
          backThumbnailPath.isAcceptableOrUnknown(
              data['back_thumbnail_path']!, _backThumbnailPathMeta));
    }
    if (data.containsKey('primary_language')) {
      context.handle(
          _primaryLanguageMeta,
          primaryLanguage.isAcceptableOrUnknown(
              data['primary_language']!, _primaryLanguageMeta));
    }
    if (data.containsKey('detected_languages')) {
      context.handle(
          _detectedLanguagesMeta,
          detectedLanguages.isAcceptableOrUnknown(
              data['detected_languages']!, _detectedLanguagesMeta));
    }
    if (data.containsKey('overall_confidence')) {
      context.handle(
          _overallConfidenceMeta,
          overallConfidence.isAcceptableOrUnknown(
              data['overall_confidence']!, _overallConfidenceMeta));
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
          _isFavoriteMeta,
          isFavorite.isAcceptableOrUnknown(
              data['is_favorite']!, _isFavoriteMeta));
    }
    if (data.containsKey('tags')) {
      context.handle(
          _tagsMeta, tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CardsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardsTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      frontImagePath: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}front_image_path'])!,
      frontThumbnailPath: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}front_thumbnail_path']),
      backImagePath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}back_image_path']),
      backThumbnailPath: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}back_thumbnail_path']),
      primaryLanguage: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}primary_language'])!,
      detectedLanguages: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}detected_languages'])!,
      overallConfidence: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}overall_confidence'])!,
      isFavorite: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_favorite'])!,
      tags: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tags'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $CardsTableTable createAlias(String alias) {
    return $CardsTableTable(attachedDatabase, alias);
  }
}

class CardsTableData extends DataClass implements Insertable<CardsTableData> {
  /// Primary key - UUID
  final String id;

  /// User-visible title (defaults to name or "Untitled Card")
  final String title;

  /// Optional user notes
  final String? notes;

  /// Front image path (required)
  final String frontImagePath;

  /// Front image thumbnail path
  final String? frontThumbnailPath;

  /// Back image path (optional)
  final String? backImagePath;

  /// Back image thumbnail path
  final String? backThumbnailPath;

  /// Primary detected language code (en, bn, hi, mixed, unknown)
  final String primaryLanguage;

  /// All detected languages as comma-separated codes
  final String detectedLanguages;

  /// Overall confidence score (0.0 - 1.0)
  final double overallConfidence;

  /// Is this card marked as favorite
  final bool isFavorite;

  /// Tags as comma-separated values
  final String tags;

  /// Creation timestamp
  final DateTime createdAt;

  /// Last update timestamp
  final DateTime updatedAt;
  const CardsTableData(
      {required this.id,
      required this.title,
      this.notes,
      required this.frontImagePath,
      this.frontThumbnailPath,
      this.backImagePath,
      this.backThumbnailPath,
      required this.primaryLanguage,
      required this.detectedLanguages,
      required this.overallConfidence,
      required this.isFavorite,
      required this.tags,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['front_image_path'] = Variable<String>(frontImagePath);
    if (!nullToAbsent || frontThumbnailPath != null) {
      map['front_thumbnail_path'] = Variable<String>(frontThumbnailPath);
    }
    if (!nullToAbsent || backImagePath != null) {
      map['back_image_path'] = Variable<String>(backImagePath);
    }
    if (!nullToAbsent || backThumbnailPath != null) {
      map['back_thumbnail_path'] = Variable<String>(backThumbnailPath);
    }
    map['primary_language'] = Variable<String>(primaryLanguage);
    map['detected_languages'] = Variable<String>(detectedLanguages);
    map['overall_confidence'] = Variable<double>(overallConfidence);
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['tags'] = Variable<String>(tags);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CardsTableCompanion toCompanion(bool nullToAbsent) {
    return CardsTableCompanion(
      id: Value(id),
      title: Value(title),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      frontImagePath: Value(frontImagePath),
      frontThumbnailPath: frontThumbnailPath == null && nullToAbsent
          ? const Value.absent()
          : Value(frontThumbnailPath),
      backImagePath: backImagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(backImagePath),
      backThumbnailPath: backThumbnailPath == null && nullToAbsent
          ? const Value.absent()
          : Value(backThumbnailPath),
      primaryLanguage: Value(primaryLanguage),
      detectedLanguages: Value(detectedLanguages),
      overallConfidence: Value(overallConfidence),
      isFavorite: Value(isFavorite),
      tags: Value(tags),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CardsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardsTableData(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      notes: serializer.fromJson<String?>(json['notes']),
      frontImagePath: serializer.fromJson<String>(json['frontImagePath']),
      frontThumbnailPath:
          serializer.fromJson<String?>(json['frontThumbnailPath']),
      backImagePath: serializer.fromJson<String?>(json['backImagePath']),
      backThumbnailPath:
          serializer.fromJson<String?>(json['backThumbnailPath']),
      primaryLanguage: serializer.fromJson<String>(json['primaryLanguage']),
      detectedLanguages: serializer.fromJson<String>(json['detectedLanguages']),
      overallConfidence: serializer.fromJson<double>(json['overallConfidence']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      tags: serializer.fromJson<String>(json['tags']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'notes': serializer.toJson<String?>(notes),
      'frontImagePath': serializer.toJson<String>(frontImagePath),
      'frontThumbnailPath': serializer.toJson<String?>(frontThumbnailPath),
      'backImagePath': serializer.toJson<String?>(backImagePath),
      'backThumbnailPath': serializer.toJson<String?>(backThumbnailPath),
      'primaryLanguage': serializer.toJson<String>(primaryLanguage),
      'detectedLanguages': serializer.toJson<String>(detectedLanguages),
      'overallConfidence': serializer.toJson<double>(overallConfidence),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'tags': serializer.toJson<String>(tags),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CardsTableData copyWith(
          {String? id,
          String? title,
          Value<String?> notes = const Value.absent(),
          String? frontImagePath,
          Value<String?> frontThumbnailPath = const Value.absent(),
          Value<String?> backImagePath = const Value.absent(),
          Value<String?> backThumbnailPath = const Value.absent(),
          String? primaryLanguage,
          String? detectedLanguages,
          double? overallConfidence,
          bool? isFavorite,
          String? tags,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      CardsTableData(
        id: id ?? this.id,
        title: title ?? this.title,
        notes: notes.present ? notes.value : this.notes,
        frontImagePath: frontImagePath ?? this.frontImagePath,
        frontThumbnailPath: frontThumbnailPath.present
            ? frontThumbnailPath.value
            : this.frontThumbnailPath,
        backImagePath:
            backImagePath.present ? backImagePath.value : this.backImagePath,
        backThumbnailPath: backThumbnailPath.present
            ? backThumbnailPath.value
            : this.backThumbnailPath,
        primaryLanguage: primaryLanguage ?? this.primaryLanguage,
        detectedLanguages: detectedLanguages ?? this.detectedLanguages,
        overallConfidence: overallConfidence ?? this.overallConfidence,
        isFavorite: isFavorite ?? this.isFavorite,
        tags: tags ?? this.tags,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  CardsTableData copyWithCompanion(CardsTableCompanion data) {
    return CardsTableData(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      notes: data.notes.present ? data.notes.value : this.notes,
      frontImagePath: data.frontImagePath.present
          ? data.frontImagePath.value
          : this.frontImagePath,
      frontThumbnailPath: data.frontThumbnailPath.present
          ? data.frontThumbnailPath.value
          : this.frontThumbnailPath,
      backImagePath: data.backImagePath.present
          ? data.backImagePath.value
          : this.backImagePath,
      backThumbnailPath: data.backThumbnailPath.present
          ? data.backThumbnailPath.value
          : this.backThumbnailPath,
      primaryLanguage: data.primaryLanguage.present
          ? data.primaryLanguage.value
          : this.primaryLanguage,
      detectedLanguages: data.detectedLanguages.present
          ? data.detectedLanguages.value
          : this.detectedLanguages,
      overallConfidence: data.overallConfidence.present
          ? data.overallConfidence.value
          : this.overallConfidence,
      isFavorite:
          data.isFavorite.present ? data.isFavorite.value : this.isFavorite,
      tags: data.tags.present ? data.tags.value : this.tags,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardsTableData(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('frontImagePath: $frontImagePath, ')
          ..write('frontThumbnailPath: $frontThumbnailPath, ')
          ..write('backImagePath: $backImagePath, ')
          ..write('backThumbnailPath: $backThumbnailPath, ')
          ..write('primaryLanguage: $primaryLanguage, ')
          ..write('detectedLanguages: $detectedLanguages, ')
          ..write('overallConfidence: $overallConfidence, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('tags: $tags, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      title,
      notes,
      frontImagePath,
      frontThumbnailPath,
      backImagePath,
      backThumbnailPath,
      primaryLanguage,
      detectedLanguages,
      overallConfidence,
      isFavorite,
      tags,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardsTableData &&
          other.id == this.id &&
          other.title == this.title &&
          other.notes == this.notes &&
          other.frontImagePath == this.frontImagePath &&
          other.frontThumbnailPath == this.frontThumbnailPath &&
          other.backImagePath == this.backImagePath &&
          other.backThumbnailPath == this.backThumbnailPath &&
          other.primaryLanguage == this.primaryLanguage &&
          other.detectedLanguages == this.detectedLanguages &&
          other.overallConfidence == this.overallConfidence &&
          other.isFavorite == this.isFavorite &&
          other.tags == this.tags &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CardsTableCompanion extends UpdateCompanion<CardsTableData> {
  final Value<String> id;
  final Value<String> title;
  final Value<String?> notes;
  final Value<String> frontImagePath;
  final Value<String?> frontThumbnailPath;
  final Value<String?> backImagePath;
  final Value<String?> backThumbnailPath;
  final Value<String> primaryLanguage;
  final Value<String> detectedLanguages;
  final Value<double> overallConfidence;
  final Value<bool> isFavorite;
  final Value<String> tags;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CardsTableCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.notes = const Value.absent(),
    this.frontImagePath = const Value.absent(),
    this.frontThumbnailPath = const Value.absent(),
    this.backImagePath = const Value.absent(),
    this.backThumbnailPath = const Value.absent(),
    this.primaryLanguage = const Value.absent(),
    this.detectedLanguages = const Value.absent(),
    this.overallConfidence = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.tags = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardsTableCompanion.insert({
    required String id,
    required String title,
    this.notes = const Value.absent(),
    required String frontImagePath,
    this.frontThumbnailPath = const Value.absent(),
    this.backImagePath = const Value.absent(),
    this.backThumbnailPath = const Value.absent(),
    this.primaryLanguage = const Value.absent(),
    this.detectedLanguages = const Value.absent(),
    this.overallConfidence = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.tags = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        title = Value(title),
        frontImagePath = Value(frontImagePath),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<CardsTableData> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? notes,
    Expression<String>? frontImagePath,
    Expression<String>? frontThumbnailPath,
    Expression<String>? backImagePath,
    Expression<String>? backThumbnailPath,
    Expression<String>? primaryLanguage,
    Expression<String>? detectedLanguages,
    Expression<double>? overallConfidence,
    Expression<bool>? isFavorite,
    Expression<String>? tags,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (notes != null) 'notes': notes,
      if (frontImagePath != null) 'front_image_path': frontImagePath,
      if (frontThumbnailPath != null)
        'front_thumbnail_path': frontThumbnailPath,
      if (backImagePath != null) 'back_image_path': backImagePath,
      if (backThumbnailPath != null) 'back_thumbnail_path': backThumbnailPath,
      if (primaryLanguage != null) 'primary_language': primaryLanguage,
      if (detectedLanguages != null) 'detected_languages': detectedLanguages,
      if (overallConfidence != null) 'overall_confidence': overallConfidence,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (tags != null) 'tags': tags,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardsTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? title,
      Value<String?>? notes,
      Value<String>? frontImagePath,
      Value<String?>? frontThumbnailPath,
      Value<String?>? backImagePath,
      Value<String?>? backThumbnailPath,
      Value<String>? primaryLanguage,
      Value<String>? detectedLanguages,
      Value<double>? overallConfidence,
      Value<bool>? isFavorite,
      Value<String>? tags,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return CardsTableCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      frontImagePath: frontImagePath ?? this.frontImagePath,
      frontThumbnailPath: frontThumbnailPath ?? this.frontThumbnailPath,
      backImagePath: backImagePath ?? this.backImagePath,
      backThumbnailPath: backThumbnailPath ?? this.backThumbnailPath,
      primaryLanguage: primaryLanguage ?? this.primaryLanguage,
      detectedLanguages: detectedLanguages ?? this.detectedLanguages,
      overallConfidence: overallConfidence ?? this.overallConfidence,
      isFavorite: isFavorite ?? this.isFavorite,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (frontImagePath.present) {
      map['front_image_path'] = Variable<String>(frontImagePath.value);
    }
    if (frontThumbnailPath.present) {
      map['front_thumbnail_path'] = Variable<String>(frontThumbnailPath.value);
    }
    if (backImagePath.present) {
      map['back_image_path'] = Variable<String>(backImagePath.value);
    }
    if (backThumbnailPath.present) {
      map['back_thumbnail_path'] = Variable<String>(backThumbnailPath.value);
    }
    if (primaryLanguage.present) {
      map['primary_language'] = Variable<String>(primaryLanguage.value);
    }
    if (detectedLanguages.present) {
      map['detected_languages'] = Variable<String>(detectedLanguages.value);
    }
    if (overallConfidence.present) {
      map['overall_confidence'] = Variable<double>(overallConfidence.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardsTableCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('frontImagePath: $frontImagePath, ')
          ..write('frontThumbnailPath: $frontThumbnailPath, ')
          ..write('backImagePath: $backImagePath, ')
          ..write('backThumbnailPath: $backThumbnailPath, ')
          ..write('primaryLanguage: $primaryLanguage, ')
          ..write('detectedLanguages: $detectedLanguages, ')
          ..write('overallConfidence: $overallConfidence, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('tags: $tags, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FieldsTableTable extends FieldsTable
    with TableInfo<$FieldsTableTable, FieldsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FieldsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<String> cardId = GeneratedColumn<String>(
      'card_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES cards_table (id)'));
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
      'value', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _normalizedValueMeta =
      const VerificationMeta('normalizedValue');
  @override
  late final GeneratedColumn<String> normalizedValue = GeneratedColumn<String>(
      'normalized_value', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _confidenceMeta =
      const VerificationMeta('confidence');
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
      'confidence', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _languageMeta =
      const VerificationMeta('language');
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
      'language', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('en'));
  static const VerificationMeta _isManuallyEditedMeta =
      const VerificationMeta('isManuallyEdited');
  @override
  late final GeneratedColumn<bool> isManuallyEdited = GeneratedColumn<bool>(
      'is_manually_edited', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_manually_edited" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _boundingBoxMeta =
      const VerificationMeta('boundingBox');
  @override
  late final GeneratedColumn<String> boundingBox = GeneratedColumn<String>(
      'bounding_box', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _metadataMeta =
      const VerificationMeta('metadata');
  @override
  late final GeneratedColumn<String> metadata = GeneratedColumn<String>(
      'metadata', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        cardId,
        value,
        normalizedValue,
        type,
        confidence,
        source,
        language,
        isManuallyEdited,
        boundingBox,
        metadata,
        sortOrder
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fields_table';
  @override
  VerificationContext validateIntegrity(Insertable<FieldsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('card_id')) {
      context.handle(_cardIdMeta,
          cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta));
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('normalized_value')) {
      context.handle(
          _normalizedValueMeta,
          normalizedValue.isAcceptableOrUnknown(
              data['normalized_value']!, _normalizedValueMeta));
    } else if (isInserting) {
      context.missing(_normalizedValueMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('confidence')) {
      context.handle(
          _confidenceMeta,
          confidence.isAcceptableOrUnknown(
              data['confidence']!, _confidenceMeta));
    } else if (isInserting) {
      context.missing(_confidenceMeta);
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('language')) {
      context.handle(_languageMeta,
          language.isAcceptableOrUnknown(data['language']!, _languageMeta));
    }
    if (data.containsKey('is_manually_edited')) {
      context.handle(
          _isManuallyEditedMeta,
          isManuallyEdited.isAcceptableOrUnknown(
              data['is_manually_edited']!, _isManuallyEditedMeta));
    }
    if (data.containsKey('bounding_box')) {
      context.handle(
          _boundingBoxMeta,
          boundingBox.isAcceptableOrUnknown(
              data['bounding_box']!, _boundingBoxMeta));
    }
    if (data.containsKey('metadata')) {
      context.handle(_metadataMeta,
          metadata.isAcceptableOrUnknown(data['metadata']!, _metadataMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FieldsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FieldsTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      cardId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}card_id'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value'])!,
      normalizedValue: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}normalized_value'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      confidence: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}confidence'])!,
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      language: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}language'])!,
      isManuallyEdited: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}is_manually_edited'])!,
      boundingBox: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bounding_box']),
      metadata: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}metadata']),
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
    );
  }

  @override
  $FieldsTableTable createAlias(String alias) {
    return $FieldsTableTable(attachedDatabase, alias);
  }
}

class FieldsTableData extends DataClass implements Insertable<FieldsTableData> {
  /// Primary key - UUID
  final String id;

  /// Foreign key to cards table
  final String cardId;

  /// The extracted text value
  final String value;

  /// Normalized/cleaned value
  final String normalizedValue;

  /// Field type (name, phone, email, company, jobTitle, address, website, social, unknown)
  final String type;

  /// Classification confidence (0.0 - 1.0)
  final double confidence;

  /// Source side (front, back)
  final String source;

  /// Detected language code
  final String language;

  /// Whether user manually edited this field
  final bool isManuallyEdited;

  /// Bounding box as JSON string [left, top, right, bottom]
  final String? boundingBox;

  /// Additional metadata as JSON
  final String? metadata;

  /// Sort order for display
  final int sortOrder;
  const FieldsTableData(
      {required this.id,
      required this.cardId,
      required this.value,
      required this.normalizedValue,
      required this.type,
      required this.confidence,
      required this.source,
      required this.language,
      required this.isManuallyEdited,
      this.boundingBox,
      this.metadata,
      required this.sortOrder});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['card_id'] = Variable<String>(cardId);
    map['value'] = Variable<String>(value);
    map['normalized_value'] = Variable<String>(normalizedValue);
    map['type'] = Variable<String>(type);
    map['confidence'] = Variable<double>(confidence);
    map['source'] = Variable<String>(source);
    map['language'] = Variable<String>(language);
    map['is_manually_edited'] = Variable<bool>(isManuallyEdited);
    if (!nullToAbsent || boundingBox != null) {
      map['bounding_box'] = Variable<String>(boundingBox);
    }
    if (!nullToAbsent || metadata != null) {
      map['metadata'] = Variable<String>(metadata);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  FieldsTableCompanion toCompanion(bool nullToAbsent) {
    return FieldsTableCompanion(
      id: Value(id),
      cardId: Value(cardId),
      value: Value(value),
      normalizedValue: Value(normalizedValue),
      type: Value(type),
      confidence: Value(confidence),
      source: Value(source),
      language: Value(language),
      isManuallyEdited: Value(isManuallyEdited),
      boundingBox: boundingBox == null && nullToAbsent
          ? const Value.absent()
          : Value(boundingBox),
      metadata: metadata == null && nullToAbsent
          ? const Value.absent()
          : Value(metadata),
      sortOrder: Value(sortOrder),
    );
  }

  factory FieldsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FieldsTableData(
      id: serializer.fromJson<String>(json['id']),
      cardId: serializer.fromJson<String>(json['cardId']),
      value: serializer.fromJson<String>(json['value']),
      normalizedValue: serializer.fromJson<String>(json['normalizedValue']),
      type: serializer.fromJson<String>(json['type']),
      confidence: serializer.fromJson<double>(json['confidence']),
      source: serializer.fromJson<String>(json['source']),
      language: serializer.fromJson<String>(json['language']),
      isManuallyEdited: serializer.fromJson<bool>(json['isManuallyEdited']),
      boundingBox: serializer.fromJson<String?>(json['boundingBox']),
      metadata: serializer.fromJson<String?>(json['metadata']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'cardId': serializer.toJson<String>(cardId),
      'value': serializer.toJson<String>(value),
      'normalizedValue': serializer.toJson<String>(normalizedValue),
      'type': serializer.toJson<String>(type),
      'confidence': serializer.toJson<double>(confidence),
      'source': serializer.toJson<String>(source),
      'language': serializer.toJson<String>(language),
      'isManuallyEdited': serializer.toJson<bool>(isManuallyEdited),
      'boundingBox': serializer.toJson<String?>(boundingBox),
      'metadata': serializer.toJson<String?>(metadata),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  FieldsTableData copyWith(
          {String? id,
          String? cardId,
          String? value,
          String? normalizedValue,
          String? type,
          double? confidence,
          String? source,
          String? language,
          bool? isManuallyEdited,
          Value<String?> boundingBox = const Value.absent(),
          Value<String?> metadata = const Value.absent(),
          int? sortOrder}) =>
      FieldsTableData(
        id: id ?? this.id,
        cardId: cardId ?? this.cardId,
        value: value ?? this.value,
        normalizedValue: normalizedValue ?? this.normalizedValue,
        type: type ?? this.type,
        confidence: confidence ?? this.confidence,
        source: source ?? this.source,
        language: language ?? this.language,
        isManuallyEdited: isManuallyEdited ?? this.isManuallyEdited,
        boundingBox: boundingBox.present ? boundingBox.value : this.boundingBox,
        metadata: metadata.present ? metadata.value : this.metadata,
        sortOrder: sortOrder ?? this.sortOrder,
      );
  FieldsTableData copyWithCompanion(FieldsTableCompanion data) {
    return FieldsTableData(
      id: data.id.present ? data.id.value : this.id,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      value: data.value.present ? data.value.value : this.value,
      normalizedValue: data.normalizedValue.present
          ? data.normalizedValue.value
          : this.normalizedValue,
      type: data.type.present ? data.type.value : this.type,
      confidence:
          data.confidence.present ? data.confidence.value : this.confidence,
      source: data.source.present ? data.source.value : this.source,
      language: data.language.present ? data.language.value : this.language,
      isManuallyEdited: data.isManuallyEdited.present
          ? data.isManuallyEdited.value
          : this.isManuallyEdited,
      boundingBox:
          data.boundingBox.present ? data.boundingBox.value : this.boundingBox,
      metadata: data.metadata.present ? data.metadata.value : this.metadata,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FieldsTableData(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('value: $value, ')
          ..write('normalizedValue: $normalizedValue, ')
          ..write('type: $type, ')
          ..write('confidence: $confidence, ')
          ..write('source: $source, ')
          ..write('language: $language, ')
          ..write('isManuallyEdited: $isManuallyEdited, ')
          ..write('boundingBox: $boundingBox, ')
          ..write('metadata: $metadata, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      cardId,
      value,
      normalizedValue,
      type,
      confidence,
      source,
      language,
      isManuallyEdited,
      boundingBox,
      metadata,
      sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FieldsTableData &&
          other.id == this.id &&
          other.cardId == this.cardId &&
          other.value == this.value &&
          other.normalizedValue == this.normalizedValue &&
          other.type == this.type &&
          other.confidence == this.confidence &&
          other.source == this.source &&
          other.language == this.language &&
          other.isManuallyEdited == this.isManuallyEdited &&
          other.boundingBox == this.boundingBox &&
          other.metadata == this.metadata &&
          other.sortOrder == this.sortOrder);
}

class FieldsTableCompanion extends UpdateCompanion<FieldsTableData> {
  final Value<String> id;
  final Value<String> cardId;
  final Value<String> value;
  final Value<String> normalizedValue;
  final Value<String> type;
  final Value<double> confidence;
  final Value<String> source;
  final Value<String> language;
  final Value<bool> isManuallyEdited;
  final Value<String?> boundingBox;
  final Value<String?> metadata;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const FieldsTableCompanion({
    this.id = const Value.absent(),
    this.cardId = const Value.absent(),
    this.value = const Value.absent(),
    this.normalizedValue = const Value.absent(),
    this.type = const Value.absent(),
    this.confidence = const Value.absent(),
    this.source = const Value.absent(),
    this.language = const Value.absent(),
    this.isManuallyEdited = const Value.absent(),
    this.boundingBox = const Value.absent(),
    this.metadata = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FieldsTableCompanion.insert({
    required String id,
    required String cardId,
    required String value,
    required String normalizedValue,
    required String type,
    required double confidence,
    required String source,
    this.language = const Value.absent(),
    this.isManuallyEdited = const Value.absent(),
    this.boundingBox = const Value.absent(),
    this.metadata = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        cardId = Value(cardId),
        value = Value(value),
        normalizedValue = Value(normalizedValue),
        type = Value(type),
        confidence = Value(confidence),
        source = Value(source);
  static Insertable<FieldsTableData> custom({
    Expression<String>? id,
    Expression<String>? cardId,
    Expression<String>? value,
    Expression<String>? normalizedValue,
    Expression<String>? type,
    Expression<double>? confidence,
    Expression<String>? source,
    Expression<String>? language,
    Expression<bool>? isManuallyEdited,
    Expression<String>? boundingBox,
    Expression<String>? metadata,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardId != null) 'card_id': cardId,
      if (value != null) 'value': value,
      if (normalizedValue != null) 'normalized_value': normalizedValue,
      if (type != null) 'type': type,
      if (confidence != null) 'confidence': confidence,
      if (source != null) 'source': source,
      if (language != null) 'language': language,
      if (isManuallyEdited != null) 'is_manually_edited': isManuallyEdited,
      if (boundingBox != null) 'bounding_box': boundingBox,
      if (metadata != null) 'metadata': metadata,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FieldsTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? cardId,
      Value<String>? value,
      Value<String>? normalizedValue,
      Value<String>? type,
      Value<double>? confidence,
      Value<String>? source,
      Value<String>? language,
      Value<bool>? isManuallyEdited,
      Value<String?>? boundingBox,
      Value<String?>? metadata,
      Value<int>? sortOrder,
      Value<int>? rowid}) {
    return FieldsTableCompanion(
      id: id ?? this.id,
      cardId: cardId ?? this.cardId,
      value: value ?? this.value,
      normalizedValue: normalizedValue ?? this.normalizedValue,
      type: type ?? this.type,
      confidence: confidence ?? this.confidence,
      source: source ?? this.source,
      language: language ?? this.language,
      isManuallyEdited: isManuallyEdited ?? this.isManuallyEdited,
      boundingBox: boundingBox ?? this.boundingBox,
      metadata: metadata ?? this.metadata,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<String>(cardId.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (normalizedValue.present) {
      map['normalized_value'] = Variable<String>(normalizedValue.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (isManuallyEdited.present) {
      map['is_manually_edited'] = Variable<bool>(isManuallyEdited.value);
    }
    if (boundingBox.present) {
      map['bounding_box'] = Variable<String>(boundingBox.value);
    }
    if (metadata.present) {
      map['metadata'] = Variable<String>(metadata.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FieldsTableCompanion(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('value: $value, ')
          ..write('normalizedValue: $normalizedValue, ')
          ..write('type: $type, ')
          ..write('confidence: $confidence, ')
          ..write('source: $source, ')
          ..write('language: $language, ')
          ..write('isManuallyEdited: $isManuallyEdited, ')
          ..write('boundingBox: $boundingBox, ')
          ..write('metadata: $metadata, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CardsTableTable cardsTable = $CardsTableTable(this);
  late final $FieldsTableTable fieldsTable = $FieldsTableTable(this);
  late final CardsDao cardsDao = CardsDao(this as AppDatabase);
  late final FieldsDao fieldsDao = FieldsDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [cardsTable, fieldsTable];
}

typedef $$CardsTableTableCreateCompanionBuilder = CardsTableCompanion Function({
  required String id,
  required String title,
  Value<String?> notes,
  required String frontImagePath,
  Value<String?> frontThumbnailPath,
  Value<String?> backImagePath,
  Value<String?> backThumbnailPath,
  Value<String> primaryLanguage,
  Value<String> detectedLanguages,
  Value<double> overallConfidence,
  Value<bool> isFavorite,
  Value<String> tags,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$CardsTableTableUpdateCompanionBuilder = CardsTableCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String?> notes,
  Value<String> frontImagePath,
  Value<String?> frontThumbnailPath,
  Value<String?> backImagePath,
  Value<String?> backThumbnailPath,
  Value<String> primaryLanguage,
  Value<String> detectedLanguages,
  Value<double> overallConfidence,
  Value<bool> isFavorite,
  Value<String> tags,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$CardsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CardsTableTable,
    CardsTableData,
    $$CardsTableTableFilterComposer,
    $$CardsTableTableOrderingComposer,
    $$CardsTableTableCreateCompanionBuilder,
    $$CardsTableTableUpdateCompanionBuilder> {
  $$CardsTableTableTableManager(_$AppDatabase db, $CardsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$CardsTableTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$CardsTableTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String> frontImagePath = const Value.absent(),
            Value<String?> frontThumbnailPath = const Value.absent(),
            Value<String?> backImagePath = const Value.absent(),
            Value<String?> backThumbnailPath = const Value.absent(),
            Value<String> primaryLanguage = const Value.absent(),
            Value<String> detectedLanguages = const Value.absent(),
            Value<double> overallConfidence = const Value.absent(),
            Value<bool> isFavorite = const Value.absent(),
            Value<String> tags = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CardsTableCompanion(
            id: id,
            title: title,
            notes: notes,
            frontImagePath: frontImagePath,
            frontThumbnailPath: frontThumbnailPath,
            backImagePath: backImagePath,
            backThumbnailPath: backThumbnailPath,
            primaryLanguage: primaryLanguage,
            detectedLanguages: detectedLanguages,
            overallConfidence: overallConfidence,
            isFavorite: isFavorite,
            tags: tags,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String title,
            Value<String?> notes = const Value.absent(),
            required String frontImagePath,
            Value<String?> frontThumbnailPath = const Value.absent(),
            Value<String?> backImagePath = const Value.absent(),
            Value<String?> backThumbnailPath = const Value.absent(),
            Value<String> primaryLanguage = const Value.absent(),
            Value<String> detectedLanguages = const Value.absent(),
            Value<double> overallConfidence = const Value.absent(),
            Value<bool> isFavorite = const Value.absent(),
            Value<String> tags = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              CardsTableCompanion.insert(
            id: id,
            title: title,
            notes: notes,
            frontImagePath: frontImagePath,
            frontThumbnailPath: frontThumbnailPath,
            backImagePath: backImagePath,
            backThumbnailPath: backThumbnailPath,
            primaryLanguage: primaryLanguage,
            detectedLanguages: detectedLanguages,
            overallConfidence: overallConfidence,
            isFavorite: isFavorite,
            tags: tags,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
        ));
}

class $$CardsTableTableFilterComposer
    extends FilterComposer<_$AppDatabase, $CardsTableTable> {
  $$CardsTableTableFilterComposer(super.$state);
  ColumnFilters<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get title => $state.composableBuilder(
      column: $state.table.title,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get notes => $state.composableBuilder(
      column: $state.table.notes,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get frontImagePath => $state.composableBuilder(
      column: $state.table.frontImagePath,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get frontThumbnailPath => $state.composableBuilder(
      column: $state.table.frontThumbnailPath,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get backImagePath => $state.composableBuilder(
      column: $state.table.backImagePath,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get backThumbnailPath => $state.composableBuilder(
      column: $state.table.backThumbnailPath,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get primaryLanguage => $state.composableBuilder(
      column: $state.table.primaryLanguage,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get detectedLanguages => $state.composableBuilder(
      column: $state.table.detectedLanguages,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<double> get overallConfidence => $state.composableBuilder(
      column: $state.table.overallConfidence,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<bool> get isFavorite => $state.composableBuilder(
      column: $state.table.isFavorite,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get tags => $state.composableBuilder(
      column: $state.table.tags,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get updatedAt => $state.composableBuilder(
      column: $state.table.updatedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ComposableFilter fieldsTableRefs(
      ComposableFilter Function($$FieldsTableTableFilterComposer f) f) {
    final $$FieldsTableTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $state.db.fieldsTable,
        getReferencedColumn: (t) => t.cardId,
        builder: (joinBuilder, parentComposers) =>
            $$FieldsTableTableFilterComposer(ComposerState($state.db,
                $state.db.fieldsTable, joinBuilder, parentComposers)));
    return f(composer);
  }
}

class $$CardsTableTableOrderingComposer
    extends OrderingComposer<_$AppDatabase, $CardsTableTable> {
  $$CardsTableTableOrderingComposer(super.$state);
  ColumnOrderings<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get title => $state.composableBuilder(
      column: $state.table.title,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get notes => $state.composableBuilder(
      column: $state.table.notes,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get frontImagePath => $state.composableBuilder(
      column: $state.table.frontImagePath,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get frontThumbnailPath => $state.composableBuilder(
      column: $state.table.frontThumbnailPath,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get backImagePath => $state.composableBuilder(
      column: $state.table.backImagePath,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get backThumbnailPath => $state.composableBuilder(
      column: $state.table.backThumbnailPath,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get primaryLanguage => $state.composableBuilder(
      column: $state.table.primaryLanguage,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get detectedLanguages => $state.composableBuilder(
      column: $state.table.detectedLanguages,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<double> get overallConfidence => $state.composableBuilder(
      column: $state.table.overallConfidence,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<bool> get isFavorite => $state.composableBuilder(
      column: $state.table.isFavorite,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get tags => $state.composableBuilder(
      column: $state.table.tags,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get updatedAt => $state.composableBuilder(
      column: $state.table.updatedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));
}

typedef $$FieldsTableTableCreateCompanionBuilder = FieldsTableCompanion
    Function({
  required String id,
  required String cardId,
  required String value,
  required String normalizedValue,
  required String type,
  required double confidence,
  required String source,
  Value<String> language,
  Value<bool> isManuallyEdited,
  Value<String?> boundingBox,
  Value<String?> metadata,
  Value<int> sortOrder,
  Value<int> rowid,
});
typedef $$FieldsTableTableUpdateCompanionBuilder = FieldsTableCompanion
    Function({
  Value<String> id,
  Value<String> cardId,
  Value<String> value,
  Value<String> normalizedValue,
  Value<String> type,
  Value<double> confidence,
  Value<String> source,
  Value<String> language,
  Value<bool> isManuallyEdited,
  Value<String?> boundingBox,
  Value<String?> metadata,
  Value<int> sortOrder,
  Value<int> rowid,
});

class $$FieldsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $FieldsTableTable,
    FieldsTableData,
    $$FieldsTableTableFilterComposer,
    $$FieldsTableTableOrderingComposer,
    $$FieldsTableTableCreateCompanionBuilder,
    $$FieldsTableTableUpdateCompanionBuilder> {
  $$FieldsTableTableTableManager(_$AppDatabase db, $FieldsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$FieldsTableTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$FieldsTableTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> cardId = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<String> normalizedValue = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<double> confidence = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<String> language = const Value.absent(),
            Value<bool> isManuallyEdited = const Value.absent(),
            Value<String?> boundingBox = const Value.absent(),
            Value<String?> metadata = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              FieldsTableCompanion(
            id: id,
            cardId: cardId,
            value: value,
            normalizedValue: normalizedValue,
            type: type,
            confidence: confidence,
            source: source,
            language: language,
            isManuallyEdited: isManuallyEdited,
            boundingBox: boundingBox,
            metadata: metadata,
            sortOrder: sortOrder,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String cardId,
            required String value,
            required String normalizedValue,
            required String type,
            required double confidence,
            required String source,
            Value<String> language = const Value.absent(),
            Value<bool> isManuallyEdited = const Value.absent(),
            Value<String?> boundingBox = const Value.absent(),
            Value<String?> metadata = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              FieldsTableCompanion.insert(
            id: id,
            cardId: cardId,
            value: value,
            normalizedValue: normalizedValue,
            type: type,
            confidence: confidence,
            source: source,
            language: language,
            isManuallyEdited: isManuallyEdited,
            boundingBox: boundingBox,
            metadata: metadata,
            sortOrder: sortOrder,
            rowid: rowid,
          ),
        ));
}

class $$FieldsTableTableFilterComposer
    extends FilterComposer<_$AppDatabase, $FieldsTableTable> {
  $$FieldsTableTableFilterComposer(super.$state);
  ColumnFilters<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get value => $state.composableBuilder(
      column: $state.table.value,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get normalizedValue => $state.composableBuilder(
      column: $state.table.normalizedValue,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get type => $state.composableBuilder(
      column: $state.table.type,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<double> get confidence => $state.composableBuilder(
      column: $state.table.confidence,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get source => $state.composableBuilder(
      column: $state.table.source,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get language => $state.composableBuilder(
      column: $state.table.language,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<bool> get isManuallyEdited => $state.composableBuilder(
      column: $state.table.isManuallyEdited,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get boundingBox => $state.composableBuilder(
      column: $state.table.boundingBox,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get metadata => $state.composableBuilder(
      column: $state.table.metadata,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<int> get sortOrder => $state.composableBuilder(
      column: $state.table.sortOrder,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  $$CardsTableTableFilterComposer get cardId {
    final $$CardsTableTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.cardId,
        referencedTable: $state.db.cardsTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$CardsTableTableFilterComposer(ComposerState($state.db,
                $state.db.cardsTable, joinBuilder, parentComposers)));
    return composer;
  }
}

class $$FieldsTableTableOrderingComposer
    extends OrderingComposer<_$AppDatabase, $FieldsTableTable> {
  $$FieldsTableTableOrderingComposer(super.$state);
  ColumnOrderings<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get value => $state.composableBuilder(
      column: $state.table.value,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get normalizedValue => $state.composableBuilder(
      column: $state.table.normalizedValue,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get type => $state.composableBuilder(
      column: $state.table.type,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<double> get confidence => $state.composableBuilder(
      column: $state.table.confidence,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get source => $state.composableBuilder(
      column: $state.table.source,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get language => $state.composableBuilder(
      column: $state.table.language,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<bool> get isManuallyEdited => $state.composableBuilder(
      column: $state.table.isManuallyEdited,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get boundingBox => $state.composableBuilder(
      column: $state.table.boundingBox,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get metadata => $state.composableBuilder(
      column: $state.table.metadata,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<int> get sortOrder => $state.composableBuilder(
      column: $state.table.sortOrder,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  $$CardsTableTableOrderingComposer get cardId {
    final $$CardsTableTableOrderingComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.cardId,
        referencedTable: $state.db.cardsTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$CardsTableTableOrderingComposer(ComposerState($state.db,
                $state.db.cardsTable, joinBuilder, parentComposers)));
    return composer;
  }
}

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CardsTableTableTableManager get cardsTable =>
      $$CardsTableTableTableManager(_db, _db.cardsTable);
  $$FieldsTableTableTableManager get fieldsTable =>
      $$FieldsTableTableTableManager(_db, _db.fieldsTable);
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String key;
  final String value;
  final int updatedAt;
  const AppSetting({
    required this.key,
    required this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  AppSetting copyWith({String? key, String? value, int? updatedAt}) =>
      AppSetting(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value),
       updatedAt = Value(updatedAt);
  static Insertable<AppSetting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LibraryShowsTable extends LibraryShows
    with TableInfo<$LibraryShowsTable, LibraryShowRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LibraryShowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleRomajiMeta = const VerificationMeta(
    'titleRomaji',
  );
  @override
  late final GeneratedColumn<String> titleRomaji = GeneratedColumn<String>(
    'title_romaji',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleNativeMeta = const VerificationMeta(
    'titleNative',
  );
  @override
  late final GeneratedColumn<String> titleNative = GeneratedColumn<String>(
    'title_native',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _anilistIdMeta = const VerificationMeta(
    'anilistId',
  );
  @override
  late final GeneratedColumn<int> anilistId = GeneratedColumn<int>(
    'anilist_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coverPathMeta = const VerificationMeta(
    'coverPath',
  );
  @override
  late final GeneratedColumn<String> coverPath = GeneratedColumn<String>(
    'cover_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bannerPathMeta = const VerificationMeta(
    'bannerPath',
  );
  @override
  late final GeneratedColumn<String> bannerPath = GeneratedColumn<String>(
    'banner_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _genresJsonMeta = const VerificationMeta(
    'genresJson',
  );
  @override
  late final GeneratedColumn<String> genresJson = GeneratedColumn<String>(
    'genres_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _totalEpisodesMeta = const VerificationMeta(
    'totalEpisodes',
  );
  @override
  late final GeneratedColumn<int> totalEpisodes = GeneratedColumn<int>(
    'total_episodes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seasonYearMeta = const VerificationMeta(
    'seasonYear',
  );
  @override
  late final GeneratedColumn<int> seasonYear = GeneratedColumn<int>(
    'season_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _metadataJsonMeta = const VerificationMeta(
    'metadataJson',
  );
  @override
  late final GeneratedColumn<String> metadataJson = GeneratedColumn<String>(
    'metadata_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    titleRomaji,
    titleNative,
    anilistId,
    coverPath,
    bannerPath,
    description,
    genresJson,
    totalEpisodes,
    seasonYear,
    format,
    status,
    metadataJson,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'library_shows';
  @override
  VerificationContext validateIntegrity(
    Insertable<LibraryShowRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('title_romaji')) {
      context.handle(
        _titleRomajiMeta,
        titleRomaji.isAcceptableOrUnknown(
          data['title_romaji']!,
          _titleRomajiMeta,
        ),
      );
    }
    if (data.containsKey('title_native')) {
      context.handle(
        _titleNativeMeta,
        titleNative.isAcceptableOrUnknown(
          data['title_native']!,
          _titleNativeMeta,
        ),
      );
    }
    if (data.containsKey('anilist_id')) {
      context.handle(
        _anilistIdMeta,
        anilistId.isAcceptableOrUnknown(data['anilist_id']!, _anilistIdMeta),
      );
    }
    if (data.containsKey('cover_path')) {
      context.handle(
        _coverPathMeta,
        coverPath.isAcceptableOrUnknown(data['cover_path']!, _coverPathMeta),
      );
    }
    if (data.containsKey('banner_path')) {
      context.handle(
        _bannerPathMeta,
        bannerPath.isAcceptableOrUnknown(data['banner_path']!, _bannerPathMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('genres_json')) {
      context.handle(
        _genresJsonMeta,
        genresJson.isAcceptableOrUnknown(data['genres_json']!, _genresJsonMeta),
      );
    }
    if (data.containsKey('total_episodes')) {
      context.handle(
        _totalEpisodesMeta,
        totalEpisodes.isAcceptableOrUnknown(
          data['total_episodes']!,
          _totalEpisodesMeta,
        ),
      );
    }
    if (data.containsKey('season_year')) {
      context.handle(
        _seasonYearMeta,
        seasonYear.isAcceptableOrUnknown(data['season_year']!, _seasonYearMeta),
      );
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('metadata_json')) {
      context.handle(
        _metadataJsonMeta,
        metadataJson.isAcceptableOrUnknown(
          data['metadata_json']!,
          _metadataJsonMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LibraryShowRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LibraryShowRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      titleRomaji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_romaji'],
      ),
      titleNative: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_native'],
      ),
      anilistId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anilist_id'],
      ),
      coverPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_path'],
      ),
      bannerPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}banner_path'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      genresJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genres_json'],
      )!,
      totalEpisodes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_episodes'],
      ),
      seasonYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}season_year'],
      ),
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      ),
      metadataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metadata_json'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LibraryShowsTable createAlias(String alias) {
    return $LibraryShowsTable(attachedDatabase, alias);
  }
}

class LibraryShowRow extends DataClass implements Insertable<LibraryShowRow> {
  final String id;
  final String title;
  final String? titleRomaji;
  final String? titleNative;
  final int? anilistId;
  final String? coverPath;
  final String? bannerPath;
  final String? description;
  final String genresJson;
  final int? totalEpisodes;
  final int? seasonYear;
  final String? format;
  final String? status;
  final String? metadataJson;
  final int createdAt;
  final int updatedAt;
  const LibraryShowRow({
    required this.id,
    required this.title,
    this.titleRomaji,
    this.titleNative,
    this.anilistId,
    this.coverPath,
    this.bannerPath,
    this.description,
    required this.genresJson,
    this.totalEpisodes,
    this.seasonYear,
    this.format,
    this.status,
    this.metadataJson,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || titleRomaji != null) {
      map['title_romaji'] = Variable<String>(titleRomaji);
    }
    if (!nullToAbsent || titleNative != null) {
      map['title_native'] = Variable<String>(titleNative);
    }
    if (!nullToAbsent || anilistId != null) {
      map['anilist_id'] = Variable<int>(anilistId);
    }
    if (!nullToAbsent || coverPath != null) {
      map['cover_path'] = Variable<String>(coverPath);
    }
    if (!nullToAbsent || bannerPath != null) {
      map['banner_path'] = Variable<String>(bannerPath);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['genres_json'] = Variable<String>(genresJson);
    if (!nullToAbsent || totalEpisodes != null) {
      map['total_episodes'] = Variable<int>(totalEpisodes);
    }
    if (!nullToAbsent || seasonYear != null) {
      map['season_year'] = Variable<int>(seasonYear);
    }
    if (!nullToAbsent || format != null) {
      map['format'] = Variable<String>(format);
    }
    if (!nullToAbsent || status != null) {
      map['status'] = Variable<String>(status);
    }
    if (!nullToAbsent || metadataJson != null) {
      map['metadata_json'] = Variable<String>(metadataJson);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  LibraryShowsCompanion toCompanion(bool nullToAbsent) {
    return LibraryShowsCompanion(
      id: Value(id),
      title: Value(title),
      titleRomaji: titleRomaji == null && nullToAbsent
          ? const Value.absent()
          : Value(titleRomaji),
      titleNative: titleNative == null && nullToAbsent
          ? const Value.absent()
          : Value(titleNative),
      anilistId: anilistId == null && nullToAbsent
          ? const Value.absent()
          : Value(anilistId),
      coverPath: coverPath == null && nullToAbsent
          ? const Value.absent()
          : Value(coverPath),
      bannerPath: bannerPath == null && nullToAbsent
          ? const Value.absent()
          : Value(bannerPath),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      genresJson: Value(genresJson),
      totalEpisodes: totalEpisodes == null && nullToAbsent
          ? const Value.absent()
          : Value(totalEpisodes),
      seasonYear: seasonYear == null && nullToAbsent
          ? const Value.absent()
          : Value(seasonYear),
      format: format == null && nullToAbsent
          ? const Value.absent()
          : Value(format),
      status: status == null && nullToAbsent
          ? const Value.absent()
          : Value(status),
      metadataJson: metadataJson == null && nullToAbsent
          ? const Value.absent()
          : Value(metadataJson),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LibraryShowRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LibraryShowRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      titleRomaji: serializer.fromJson<String?>(json['titleRomaji']),
      titleNative: serializer.fromJson<String?>(json['titleNative']),
      anilistId: serializer.fromJson<int?>(json['anilistId']),
      coverPath: serializer.fromJson<String?>(json['coverPath']),
      bannerPath: serializer.fromJson<String?>(json['bannerPath']),
      description: serializer.fromJson<String?>(json['description']),
      genresJson: serializer.fromJson<String>(json['genresJson']),
      totalEpisodes: serializer.fromJson<int?>(json['totalEpisodes']),
      seasonYear: serializer.fromJson<int?>(json['seasonYear']),
      format: serializer.fromJson<String?>(json['format']),
      status: serializer.fromJson<String?>(json['status']),
      metadataJson: serializer.fromJson<String?>(json['metadataJson']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'titleRomaji': serializer.toJson<String?>(titleRomaji),
      'titleNative': serializer.toJson<String?>(titleNative),
      'anilistId': serializer.toJson<int?>(anilistId),
      'coverPath': serializer.toJson<String?>(coverPath),
      'bannerPath': serializer.toJson<String?>(bannerPath),
      'description': serializer.toJson<String?>(description),
      'genresJson': serializer.toJson<String>(genresJson),
      'totalEpisodes': serializer.toJson<int?>(totalEpisodes),
      'seasonYear': serializer.toJson<int?>(seasonYear),
      'format': serializer.toJson<String?>(format),
      'status': serializer.toJson<String?>(status),
      'metadataJson': serializer.toJson<String?>(metadataJson),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  LibraryShowRow copyWith({
    String? id,
    String? title,
    Value<String?> titleRomaji = const Value.absent(),
    Value<String?> titleNative = const Value.absent(),
    Value<int?> anilistId = const Value.absent(),
    Value<String?> coverPath = const Value.absent(),
    Value<String?> bannerPath = const Value.absent(),
    Value<String?> description = const Value.absent(),
    String? genresJson,
    Value<int?> totalEpisodes = const Value.absent(),
    Value<int?> seasonYear = const Value.absent(),
    Value<String?> format = const Value.absent(),
    Value<String?> status = const Value.absent(),
    Value<String?> metadataJson = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => LibraryShowRow(
    id: id ?? this.id,
    title: title ?? this.title,
    titleRomaji: titleRomaji.present ? titleRomaji.value : this.titleRomaji,
    titleNative: titleNative.present ? titleNative.value : this.titleNative,
    anilistId: anilistId.present ? anilistId.value : this.anilistId,
    coverPath: coverPath.present ? coverPath.value : this.coverPath,
    bannerPath: bannerPath.present ? bannerPath.value : this.bannerPath,
    description: description.present ? description.value : this.description,
    genresJson: genresJson ?? this.genresJson,
    totalEpisodes: totalEpisodes.present
        ? totalEpisodes.value
        : this.totalEpisodes,
    seasonYear: seasonYear.present ? seasonYear.value : this.seasonYear,
    format: format.present ? format.value : this.format,
    status: status.present ? status.value : this.status,
    metadataJson: metadataJson.present ? metadataJson.value : this.metadataJson,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LibraryShowRow copyWithCompanion(LibraryShowsCompanion data) {
    return LibraryShowRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      titleRomaji: data.titleRomaji.present
          ? data.titleRomaji.value
          : this.titleRomaji,
      titleNative: data.titleNative.present
          ? data.titleNative.value
          : this.titleNative,
      anilistId: data.anilistId.present ? data.anilistId.value : this.anilistId,
      coverPath: data.coverPath.present ? data.coverPath.value : this.coverPath,
      bannerPath: data.bannerPath.present
          ? data.bannerPath.value
          : this.bannerPath,
      description: data.description.present
          ? data.description.value
          : this.description,
      genresJson: data.genresJson.present
          ? data.genresJson.value
          : this.genresJson,
      totalEpisodes: data.totalEpisodes.present
          ? data.totalEpisodes.value
          : this.totalEpisodes,
      seasonYear: data.seasonYear.present
          ? data.seasonYear.value
          : this.seasonYear,
      format: data.format.present ? data.format.value : this.format,
      status: data.status.present ? data.status.value : this.status,
      metadataJson: data.metadataJson.present
          ? data.metadataJson.value
          : this.metadataJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LibraryShowRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('titleRomaji: $titleRomaji, ')
          ..write('titleNative: $titleNative, ')
          ..write('anilistId: $anilistId, ')
          ..write('coverPath: $coverPath, ')
          ..write('bannerPath: $bannerPath, ')
          ..write('description: $description, ')
          ..write('genresJson: $genresJson, ')
          ..write('totalEpisodes: $totalEpisodes, ')
          ..write('seasonYear: $seasonYear, ')
          ..write('format: $format, ')
          ..write('status: $status, ')
          ..write('metadataJson: $metadataJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    titleRomaji,
    titleNative,
    anilistId,
    coverPath,
    bannerPath,
    description,
    genresJson,
    totalEpisodes,
    seasonYear,
    format,
    status,
    metadataJson,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LibraryShowRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.titleRomaji == this.titleRomaji &&
          other.titleNative == this.titleNative &&
          other.anilistId == this.anilistId &&
          other.coverPath == this.coverPath &&
          other.bannerPath == this.bannerPath &&
          other.description == this.description &&
          other.genresJson == this.genresJson &&
          other.totalEpisodes == this.totalEpisodes &&
          other.seasonYear == this.seasonYear &&
          other.format == this.format &&
          other.status == this.status &&
          other.metadataJson == this.metadataJson &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LibraryShowsCompanion extends UpdateCompanion<LibraryShowRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String?> titleRomaji;
  final Value<String?> titleNative;
  final Value<int?> anilistId;
  final Value<String?> coverPath;
  final Value<String?> bannerPath;
  final Value<String?> description;
  final Value<String> genresJson;
  final Value<int?> totalEpisodes;
  final Value<int?> seasonYear;
  final Value<String?> format;
  final Value<String?> status;
  final Value<String?> metadataJson;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const LibraryShowsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.titleRomaji = const Value.absent(),
    this.titleNative = const Value.absent(),
    this.anilistId = const Value.absent(),
    this.coverPath = const Value.absent(),
    this.bannerPath = const Value.absent(),
    this.description = const Value.absent(),
    this.genresJson = const Value.absent(),
    this.totalEpisodes = const Value.absent(),
    this.seasonYear = const Value.absent(),
    this.format = const Value.absent(),
    this.status = const Value.absent(),
    this.metadataJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LibraryShowsCompanion.insert({
    required String id,
    required String title,
    this.titleRomaji = const Value.absent(),
    this.titleNative = const Value.absent(),
    this.anilistId = const Value.absent(),
    this.coverPath = const Value.absent(),
    this.bannerPath = const Value.absent(),
    this.description = const Value.absent(),
    this.genresJson = const Value.absent(),
    this.totalEpisodes = const Value.absent(),
    this.seasonYear = const Value.absent(),
    this.format = const Value.absent(),
    this.status = const Value.absent(),
    this.metadataJson = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<LibraryShowRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? titleRomaji,
    Expression<String>? titleNative,
    Expression<int>? anilistId,
    Expression<String>? coverPath,
    Expression<String>? bannerPath,
    Expression<String>? description,
    Expression<String>? genresJson,
    Expression<int>? totalEpisodes,
    Expression<int>? seasonYear,
    Expression<String>? format,
    Expression<String>? status,
    Expression<String>? metadataJson,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (titleRomaji != null) 'title_romaji': titleRomaji,
      if (titleNative != null) 'title_native': titleNative,
      if (anilistId != null) 'anilist_id': anilistId,
      if (coverPath != null) 'cover_path': coverPath,
      if (bannerPath != null) 'banner_path': bannerPath,
      if (description != null) 'description': description,
      if (genresJson != null) 'genres_json': genresJson,
      if (totalEpisodes != null) 'total_episodes': totalEpisodes,
      if (seasonYear != null) 'season_year': seasonYear,
      if (format != null) 'format': format,
      if (status != null) 'status': status,
      if (metadataJson != null) 'metadata_json': metadataJson,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LibraryShowsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String?>? titleRomaji,
    Value<String?>? titleNative,
    Value<int?>? anilistId,
    Value<String?>? coverPath,
    Value<String?>? bannerPath,
    Value<String?>? description,
    Value<String>? genresJson,
    Value<int?>? totalEpisodes,
    Value<int?>? seasonYear,
    Value<String?>? format,
    Value<String?>? status,
    Value<String?>? metadataJson,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return LibraryShowsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      titleRomaji: titleRomaji ?? this.titleRomaji,
      titleNative: titleNative ?? this.titleNative,
      anilistId: anilistId ?? this.anilistId,
      coverPath: coverPath ?? this.coverPath,
      bannerPath: bannerPath ?? this.bannerPath,
      description: description ?? this.description,
      genresJson: genresJson ?? this.genresJson,
      totalEpisodes: totalEpisodes ?? this.totalEpisodes,
      seasonYear: seasonYear ?? this.seasonYear,
      format: format ?? this.format,
      status: status ?? this.status,
      metadataJson: metadataJson ?? this.metadataJson,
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
    if (titleRomaji.present) {
      map['title_romaji'] = Variable<String>(titleRomaji.value);
    }
    if (titleNative.present) {
      map['title_native'] = Variable<String>(titleNative.value);
    }
    if (anilistId.present) {
      map['anilist_id'] = Variable<int>(anilistId.value);
    }
    if (coverPath.present) {
      map['cover_path'] = Variable<String>(coverPath.value);
    }
    if (bannerPath.present) {
      map['banner_path'] = Variable<String>(bannerPath.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (genresJson.present) {
      map['genres_json'] = Variable<String>(genresJson.value);
    }
    if (totalEpisodes.present) {
      map['total_episodes'] = Variable<int>(totalEpisodes.value);
    }
    if (seasonYear.present) {
      map['season_year'] = Variable<int>(seasonYear.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (metadataJson.present) {
      map['metadata_json'] = Variable<String>(metadataJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LibraryShowsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('titleRomaji: $titleRomaji, ')
          ..write('titleNative: $titleNative, ')
          ..write('anilistId: $anilistId, ')
          ..write('coverPath: $coverPath, ')
          ..write('bannerPath: $bannerPath, ')
          ..write('description: $description, ')
          ..write('genresJson: $genresJson, ')
          ..write('totalEpisodes: $totalEpisodes, ')
          ..write('seasonYear: $seasonYear, ')
          ..write('format: $format, ')
          ..write('status: $status, ')
          ..write('metadataJson: $metadataJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LibraryEpisodesTable extends LibraryEpisodes
    with TableInfo<$LibraryEpisodesTable, LibraryEpisodeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LibraryEpisodesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _showIdMeta = const VerificationMeta('showId');
  @override
  late final GeneratedColumn<String> showId = GeneratedColumn<String>(
    'show_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES library_shows (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<double> number = GeneratedColumn<double>(
    'number',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _videoPathMeta = const VerificationMeta(
    'videoPath',
  );
  @override
  late final GeneratedColumn<String> videoPath = GeneratedColumn<String>(
    'video_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _videoHashMeta = const VerificationMeta(
    'videoHash',
  );
  @override
  late final GeneratedColumn<String> videoHash = GeneratedColumn<String>(
    'video_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thumbnailPathMeta = const VerificationMeta(
    'thumbnailPath',
  );
  @override
  late final GeneratedColumn<String> thumbnailPath = GeneratedColumn<String>(
    'thumbnail_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastPositionMsMeta = const VerificationMeta(
    'lastPositionMs',
  );
  @override
  late final GeneratedColumn<int> lastPositionMs = GeneratedColumn<int>(
    'last_position_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _watchedMsMeta = const VerificationMeta(
    'watchedMs',
  );
  @override
  late final GeneratedColumn<int> watchedMs = GeneratedColumn<int>(
    'watched_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _finishedMeta = const VerificationMeta(
    'finished',
  );
  @override
  late final GeneratedColumn<bool> finished = GeneratedColumn<bool>(
    'finished',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("finished" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<int> addedAt = GeneratedColumn<int>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metadataJsonMeta = const VerificationMeta(
    'metadataJson',
  );
  @override
  late final GeneratedColumn<String> metadataJson = GeneratedColumn<String>(
    'metadata_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    showId,
    number,
    title,
    videoPath,
    videoHash,
    thumbnailPath,
    durationMs,
    lastPositionMs,
    watchedMs,
    finished,
    addedAt,
    updatedAt,
    metadataJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'library_episodes';
  @override
  VerificationContext validateIntegrity(
    Insertable<LibraryEpisodeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('show_id')) {
      context.handle(
        _showIdMeta,
        showId.isAcceptableOrUnknown(data['show_id']!, _showIdMeta),
      );
    } else if (isInserting) {
      context.missing(_showIdMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('video_path')) {
      context.handle(
        _videoPathMeta,
        videoPath.isAcceptableOrUnknown(data['video_path']!, _videoPathMeta),
      );
    } else if (isInserting) {
      context.missing(_videoPathMeta);
    }
    if (data.containsKey('video_hash')) {
      context.handle(
        _videoHashMeta,
        videoHash.isAcceptableOrUnknown(data['video_hash']!, _videoHashMeta),
      );
    }
    if (data.containsKey('thumbnail_path')) {
      context.handle(
        _thumbnailPathMeta,
        thumbnailPath.isAcceptableOrUnknown(
          data['thumbnail_path']!,
          _thumbnailPathMeta,
        ),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('last_position_ms')) {
      context.handle(
        _lastPositionMsMeta,
        lastPositionMs.isAcceptableOrUnknown(
          data['last_position_ms']!,
          _lastPositionMsMeta,
        ),
      );
    }
    if (data.containsKey('watched_ms')) {
      context.handle(
        _watchedMsMeta,
        watchedMs.isAcceptableOrUnknown(data['watched_ms']!, _watchedMsMeta),
      );
    }
    if (data.containsKey('finished')) {
      context.handle(
        _finishedMeta,
        finished.isAcceptableOrUnknown(data['finished']!, _finishedMeta),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('metadata_json')) {
      context.handle(
        _metadataJsonMeta,
        metadataJson.isAcceptableOrUnknown(
          data['metadata_json']!,
          _metadataJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LibraryEpisodeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LibraryEpisodeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      showId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}show_id'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}number'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      videoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_path'],
      )!,
      videoHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_hash'],
      ),
      thumbnailPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_path'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      lastPositionMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_position_ms'],
      )!,
      watchedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}watched_ms'],
      )!,
      finished: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}finished'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}added_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      metadataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metadata_json'],
      ),
    );
  }

  @override
  $LibraryEpisodesTable createAlias(String alias) {
    return $LibraryEpisodesTable(attachedDatabase, alias);
  }
}

class LibraryEpisodeRow extends DataClass
    implements Insertable<LibraryEpisodeRow> {
  final String id;
  final String showId;
  final double? number;
  final String? title;
  final String videoPath;
  final String? videoHash;
  final String? thumbnailPath;
  final int? durationMs;
  final int lastPositionMs;
  final int watchedMs;
  final bool finished;
  final int addedAt;
  final int updatedAt;
  final String? metadataJson;
  const LibraryEpisodeRow({
    required this.id,
    required this.showId,
    this.number,
    this.title,
    required this.videoPath,
    this.videoHash,
    this.thumbnailPath,
    this.durationMs,
    required this.lastPositionMs,
    required this.watchedMs,
    required this.finished,
    required this.addedAt,
    required this.updatedAt,
    this.metadataJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['show_id'] = Variable<String>(showId);
    if (!nullToAbsent || number != null) {
      map['number'] = Variable<double>(number);
    }
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    map['video_path'] = Variable<String>(videoPath);
    if (!nullToAbsent || videoHash != null) {
      map['video_hash'] = Variable<String>(videoHash);
    }
    if (!nullToAbsent || thumbnailPath != null) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath);
    }
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    map['last_position_ms'] = Variable<int>(lastPositionMs);
    map['watched_ms'] = Variable<int>(watchedMs);
    map['finished'] = Variable<bool>(finished);
    map['added_at'] = Variable<int>(addedAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || metadataJson != null) {
      map['metadata_json'] = Variable<String>(metadataJson);
    }
    return map;
  }

  LibraryEpisodesCompanion toCompanion(bool nullToAbsent) {
    return LibraryEpisodesCompanion(
      id: Value(id),
      showId: Value(showId),
      number: number == null && nullToAbsent
          ? const Value.absent()
          : Value(number),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      videoPath: Value(videoPath),
      videoHash: videoHash == null && nullToAbsent
          ? const Value.absent()
          : Value(videoHash),
      thumbnailPath: thumbnailPath == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailPath),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      lastPositionMs: Value(lastPositionMs),
      watchedMs: Value(watchedMs),
      finished: Value(finished),
      addedAt: Value(addedAt),
      updatedAt: Value(updatedAt),
      metadataJson: metadataJson == null && nullToAbsent
          ? const Value.absent()
          : Value(metadataJson),
    );
  }

  factory LibraryEpisodeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LibraryEpisodeRow(
      id: serializer.fromJson<String>(json['id']),
      showId: serializer.fromJson<String>(json['showId']),
      number: serializer.fromJson<double?>(json['number']),
      title: serializer.fromJson<String?>(json['title']),
      videoPath: serializer.fromJson<String>(json['videoPath']),
      videoHash: serializer.fromJson<String?>(json['videoHash']),
      thumbnailPath: serializer.fromJson<String?>(json['thumbnailPath']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      lastPositionMs: serializer.fromJson<int>(json['lastPositionMs']),
      watchedMs: serializer.fromJson<int>(json['watchedMs']),
      finished: serializer.fromJson<bool>(json['finished']),
      addedAt: serializer.fromJson<int>(json['addedAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      metadataJson: serializer.fromJson<String?>(json['metadataJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'showId': serializer.toJson<String>(showId),
      'number': serializer.toJson<double?>(number),
      'title': serializer.toJson<String?>(title),
      'videoPath': serializer.toJson<String>(videoPath),
      'videoHash': serializer.toJson<String?>(videoHash),
      'thumbnailPath': serializer.toJson<String?>(thumbnailPath),
      'durationMs': serializer.toJson<int?>(durationMs),
      'lastPositionMs': serializer.toJson<int>(lastPositionMs),
      'watchedMs': serializer.toJson<int>(watchedMs),
      'finished': serializer.toJson<bool>(finished),
      'addedAt': serializer.toJson<int>(addedAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'metadataJson': serializer.toJson<String?>(metadataJson),
    };
  }

  LibraryEpisodeRow copyWith({
    String? id,
    String? showId,
    Value<double?> number = const Value.absent(),
    Value<String?> title = const Value.absent(),
    String? videoPath,
    Value<String?> videoHash = const Value.absent(),
    Value<String?> thumbnailPath = const Value.absent(),
    Value<int?> durationMs = const Value.absent(),
    int? lastPositionMs,
    int? watchedMs,
    bool? finished,
    int? addedAt,
    int? updatedAt,
    Value<String?> metadataJson = const Value.absent(),
  }) => LibraryEpisodeRow(
    id: id ?? this.id,
    showId: showId ?? this.showId,
    number: number.present ? number.value : this.number,
    title: title.present ? title.value : this.title,
    videoPath: videoPath ?? this.videoPath,
    videoHash: videoHash.present ? videoHash.value : this.videoHash,
    thumbnailPath: thumbnailPath.present
        ? thumbnailPath.value
        : this.thumbnailPath,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    lastPositionMs: lastPositionMs ?? this.lastPositionMs,
    watchedMs: watchedMs ?? this.watchedMs,
    finished: finished ?? this.finished,
    addedAt: addedAt ?? this.addedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    metadataJson: metadataJson.present ? metadataJson.value : this.metadataJson,
  );
  LibraryEpisodeRow copyWithCompanion(LibraryEpisodesCompanion data) {
    return LibraryEpisodeRow(
      id: data.id.present ? data.id.value : this.id,
      showId: data.showId.present ? data.showId.value : this.showId,
      number: data.number.present ? data.number.value : this.number,
      title: data.title.present ? data.title.value : this.title,
      videoPath: data.videoPath.present ? data.videoPath.value : this.videoPath,
      videoHash: data.videoHash.present ? data.videoHash.value : this.videoHash,
      thumbnailPath: data.thumbnailPath.present
          ? data.thumbnailPath.value
          : this.thumbnailPath,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      lastPositionMs: data.lastPositionMs.present
          ? data.lastPositionMs.value
          : this.lastPositionMs,
      watchedMs: data.watchedMs.present ? data.watchedMs.value : this.watchedMs,
      finished: data.finished.present ? data.finished.value : this.finished,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      metadataJson: data.metadataJson.present
          ? data.metadataJson.value
          : this.metadataJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LibraryEpisodeRow(')
          ..write('id: $id, ')
          ..write('showId: $showId, ')
          ..write('number: $number, ')
          ..write('title: $title, ')
          ..write('videoPath: $videoPath, ')
          ..write('videoHash: $videoHash, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('durationMs: $durationMs, ')
          ..write('lastPositionMs: $lastPositionMs, ')
          ..write('watchedMs: $watchedMs, ')
          ..write('finished: $finished, ')
          ..write('addedAt: $addedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('metadataJson: $metadataJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    showId,
    number,
    title,
    videoPath,
    videoHash,
    thumbnailPath,
    durationMs,
    lastPositionMs,
    watchedMs,
    finished,
    addedAt,
    updatedAt,
    metadataJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LibraryEpisodeRow &&
          other.id == this.id &&
          other.showId == this.showId &&
          other.number == this.number &&
          other.title == this.title &&
          other.videoPath == this.videoPath &&
          other.videoHash == this.videoHash &&
          other.thumbnailPath == this.thumbnailPath &&
          other.durationMs == this.durationMs &&
          other.lastPositionMs == this.lastPositionMs &&
          other.watchedMs == this.watchedMs &&
          other.finished == this.finished &&
          other.addedAt == this.addedAt &&
          other.updatedAt == this.updatedAt &&
          other.metadataJson == this.metadataJson);
}

class LibraryEpisodesCompanion extends UpdateCompanion<LibraryEpisodeRow> {
  final Value<String> id;
  final Value<String> showId;
  final Value<double?> number;
  final Value<String?> title;
  final Value<String> videoPath;
  final Value<String?> videoHash;
  final Value<String?> thumbnailPath;
  final Value<int?> durationMs;
  final Value<int> lastPositionMs;
  final Value<int> watchedMs;
  final Value<bool> finished;
  final Value<int> addedAt;
  final Value<int> updatedAt;
  final Value<String?> metadataJson;
  final Value<int> rowid;
  const LibraryEpisodesCompanion({
    this.id = const Value.absent(),
    this.showId = const Value.absent(),
    this.number = const Value.absent(),
    this.title = const Value.absent(),
    this.videoPath = const Value.absent(),
    this.videoHash = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.lastPositionMs = const Value.absent(),
    this.watchedMs = const Value.absent(),
    this.finished = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.metadataJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LibraryEpisodesCompanion.insert({
    required String id,
    required String showId,
    this.number = const Value.absent(),
    this.title = const Value.absent(),
    required String videoPath,
    this.videoHash = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.lastPositionMs = const Value.absent(),
    this.watchedMs = const Value.absent(),
    this.finished = const Value.absent(),
    required int addedAt,
    required int updatedAt,
    this.metadataJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       showId = Value(showId),
       videoPath = Value(videoPath),
       addedAt = Value(addedAt),
       updatedAt = Value(updatedAt);
  static Insertable<LibraryEpisodeRow> custom({
    Expression<String>? id,
    Expression<String>? showId,
    Expression<double>? number,
    Expression<String>? title,
    Expression<String>? videoPath,
    Expression<String>? videoHash,
    Expression<String>? thumbnailPath,
    Expression<int>? durationMs,
    Expression<int>? lastPositionMs,
    Expression<int>? watchedMs,
    Expression<bool>? finished,
    Expression<int>? addedAt,
    Expression<int>? updatedAt,
    Expression<String>? metadataJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (showId != null) 'show_id': showId,
      if (number != null) 'number': number,
      if (title != null) 'title': title,
      if (videoPath != null) 'video_path': videoPath,
      if (videoHash != null) 'video_hash': videoHash,
      if (thumbnailPath != null) 'thumbnail_path': thumbnailPath,
      if (durationMs != null) 'duration_ms': durationMs,
      if (lastPositionMs != null) 'last_position_ms': lastPositionMs,
      if (watchedMs != null) 'watched_ms': watchedMs,
      if (finished != null) 'finished': finished,
      if (addedAt != null) 'added_at': addedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (metadataJson != null) 'metadata_json': metadataJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LibraryEpisodesCompanion copyWith({
    Value<String>? id,
    Value<String>? showId,
    Value<double?>? number,
    Value<String?>? title,
    Value<String>? videoPath,
    Value<String?>? videoHash,
    Value<String?>? thumbnailPath,
    Value<int?>? durationMs,
    Value<int>? lastPositionMs,
    Value<int>? watchedMs,
    Value<bool>? finished,
    Value<int>? addedAt,
    Value<int>? updatedAt,
    Value<String?>? metadataJson,
    Value<int>? rowid,
  }) {
    return LibraryEpisodesCompanion(
      id: id ?? this.id,
      showId: showId ?? this.showId,
      number: number ?? this.number,
      title: title ?? this.title,
      videoPath: videoPath ?? this.videoPath,
      videoHash: videoHash ?? this.videoHash,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      durationMs: durationMs ?? this.durationMs,
      lastPositionMs: lastPositionMs ?? this.lastPositionMs,
      watchedMs: watchedMs ?? this.watchedMs,
      finished: finished ?? this.finished,
      addedAt: addedAt ?? this.addedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      metadataJson: metadataJson ?? this.metadataJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (showId.present) {
      map['show_id'] = Variable<String>(showId.value);
    }
    if (number.present) {
      map['number'] = Variable<double>(number.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (videoPath.present) {
      map['video_path'] = Variable<String>(videoPath.value);
    }
    if (videoHash.present) {
      map['video_hash'] = Variable<String>(videoHash.value);
    }
    if (thumbnailPath.present) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (lastPositionMs.present) {
      map['last_position_ms'] = Variable<int>(lastPositionMs.value);
    }
    if (watchedMs.present) {
      map['watched_ms'] = Variable<int>(watchedMs.value);
    }
    if (finished.present) {
      map['finished'] = Variable<bool>(finished.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<int>(addedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (metadataJson.present) {
      map['metadata_json'] = Variable<String>(metadataJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LibraryEpisodesCompanion(')
          ..write('id: $id, ')
          ..write('showId: $showId, ')
          ..write('number: $number, ')
          ..write('title: $title, ')
          ..write('videoPath: $videoPath, ')
          ..write('videoHash: $videoHash, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('durationMs: $durationMs, ')
          ..write('lastPositionMs: $lastPositionMs, ')
          ..write('watchedMs: $watchedMs, ')
          ..write('finished: $finished, ')
          ..write('addedAt: $addedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('metadataJson: $metadataJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SubtitleTracksTable extends SubtitleTracks
    with TableInfo<$SubtitleTracksTable, SubtitleTrackRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubtitleTracksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _episodeIdMeta = const VerificationMeta(
    'episodeId',
  );
  @override
  late final GeneratedColumn<String> episodeId = GeneratedColumn<String>(
    'episode_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES library_episodes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ja'),
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _offsetMsMeta = const VerificationMeta(
    'offsetMs',
  );
  @override
  late final GeneratedColumn<int> offsetMs = GeneratedColumn<int>(
    'offset_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isPrimaryMeta = const VerificationMeta(
    'isPrimary',
  );
  @override
  late final GeneratedColumn<bool> isPrimary = GeneratedColumn<bool>(
    'is_primary',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_primary" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _encodingMeta = const VerificationMeta(
    'encoding',
  );
  @override
  late final GeneratedColumn<String> encoding = GeneratedColumn<String>(
    'encoding',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('utf8'),
  );
  static const VerificationMeta _metaJsonMeta = const VerificationMeta(
    'metaJson',
  );
  @override
  late final GeneratedColumn<String> metaJson = GeneratedColumn<String>(
    'meta_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    episodeId,
    language,
    format,
    path,
    offsetMs,
    isPrimary,
    encoding,
    metaJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subtitle_tracks';
  @override
  VerificationContext validateIntegrity(
    Insertable<SubtitleTrackRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('episode_id')) {
      context.handle(
        _episodeIdMeta,
        episodeId.isAcceptableOrUnknown(data['episode_id']!, _episodeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_episodeIdMeta);
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    } else if (isInserting) {
      context.missing(_formatMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('offset_ms')) {
      context.handle(
        _offsetMsMeta,
        offsetMs.isAcceptableOrUnknown(data['offset_ms']!, _offsetMsMeta),
      );
    }
    if (data.containsKey('is_primary')) {
      context.handle(
        _isPrimaryMeta,
        isPrimary.isAcceptableOrUnknown(data['is_primary']!, _isPrimaryMeta),
      );
    }
    if (data.containsKey('encoding')) {
      context.handle(
        _encodingMeta,
        encoding.isAcceptableOrUnknown(data['encoding']!, _encodingMeta),
      );
    }
    if (data.containsKey('meta_json')) {
      context.handle(
        _metaJsonMeta,
        metaJson.isAcceptableOrUnknown(data['meta_json']!, _metaJsonMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SubtitleTrackRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SubtitleTrackRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      episodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}episode_id'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      offsetMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}offset_ms'],
      )!,
      isPrimary: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_primary'],
      )!,
      encoding: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}encoding'],
      )!,
      metaJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta_json'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SubtitleTracksTable createAlias(String alias) {
    return $SubtitleTracksTable(attachedDatabase, alias);
  }
}

class SubtitleTrackRow extends DataClass
    implements Insertable<SubtitleTrackRow> {
  final String id;
  final String episodeId;
  final String language;
  final String format;
  final String path;
  final int offsetMs;
  final bool isPrimary;
  final String encoding;

  /// JSON metadata for generated tracks (origin, provider, model, language).
  final String? metaJson;
  final int createdAt;
  const SubtitleTrackRow({
    required this.id,
    required this.episodeId,
    required this.language,
    required this.format,
    required this.path,
    required this.offsetMs,
    required this.isPrimary,
    required this.encoding,
    this.metaJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['episode_id'] = Variable<String>(episodeId);
    map['language'] = Variable<String>(language);
    map['format'] = Variable<String>(format);
    map['path'] = Variable<String>(path);
    map['offset_ms'] = Variable<int>(offsetMs);
    map['is_primary'] = Variable<bool>(isPrimary);
    map['encoding'] = Variable<String>(encoding);
    if (!nullToAbsent || metaJson != null) {
      map['meta_json'] = Variable<String>(metaJson);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  SubtitleTracksCompanion toCompanion(bool nullToAbsent) {
    return SubtitleTracksCompanion(
      id: Value(id),
      episodeId: Value(episodeId),
      language: Value(language),
      format: Value(format),
      path: Value(path),
      offsetMs: Value(offsetMs),
      isPrimary: Value(isPrimary),
      encoding: Value(encoding),
      metaJson: metaJson == null && nullToAbsent
          ? const Value.absent()
          : Value(metaJson),
      createdAt: Value(createdAt),
    );
  }

  factory SubtitleTrackRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SubtitleTrackRow(
      id: serializer.fromJson<String>(json['id']),
      episodeId: serializer.fromJson<String>(json['episodeId']),
      language: serializer.fromJson<String>(json['language']),
      format: serializer.fromJson<String>(json['format']),
      path: serializer.fromJson<String>(json['path']),
      offsetMs: serializer.fromJson<int>(json['offsetMs']),
      isPrimary: serializer.fromJson<bool>(json['isPrimary']),
      encoding: serializer.fromJson<String>(json['encoding']),
      metaJson: serializer.fromJson<String?>(json['metaJson']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'episodeId': serializer.toJson<String>(episodeId),
      'language': serializer.toJson<String>(language),
      'format': serializer.toJson<String>(format),
      'path': serializer.toJson<String>(path),
      'offsetMs': serializer.toJson<int>(offsetMs),
      'isPrimary': serializer.toJson<bool>(isPrimary),
      'encoding': serializer.toJson<String>(encoding),
      'metaJson': serializer.toJson<String?>(metaJson),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  SubtitleTrackRow copyWith({
    String? id,
    String? episodeId,
    String? language,
    String? format,
    String? path,
    int? offsetMs,
    bool? isPrimary,
    String? encoding,
    Value<String?> metaJson = const Value.absent(),
    int? createdAt,
  }) => SubtitleTrackRow(
    id: id ?? this.id,
    episodeId: episodeId ?? this.episodeId,
    language: language ?? this.language,
    format: format ?? this.format,
    path: path ?? this.path,
    offsetMs: offsetMs ?? this.offsetMs,
    isPrimary: isPrimary ?? this.isPrimary,
    encoding: encoding ?? this.encoding,
    metaJson: metaJson.present ? metaJson.value : this.metaJson,
    createdAt: createdAt ?? this.createdAt,
  );
  SubtitleTrackRow copyWithCompanion(SubtitleTracksCompanion data) {
    return SubtitleTrackRow(
      id: data.id.present ? data.id.value : this.id,
      episodeId: data.episodeId.present ? data.episodeId.value : this.episodeId,
      language: data.language.present ? data.language.value : this.language,
      format: data.format.present ? data.format.value : this.format,
      path: data.path.present ? data.path.value : this.path,
      offsetMs: data.offsetMs.present ? data.offsetMs.value : this.offsetMs,
      isPrimary: data.isPrimary.present ? data.isPrimary.value : this.isPrimary,
      encoding: data.encoding.present ? data.encoding.value : this.encoding,
      metaJson: data.metaJson.present ? data.metaJson.value : this.metaJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SubtitleTrackRow(')
          ..write('id: $id, ')
          ..write('episodeId: $episodeId, ')
          ..write('language: $language, ')
          ..write('format: $format, ')
          ..write('path: $path, ')
          ..write('offsetMs: $offsetMs, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('encoding: $encoding, ')
          ..write('metaJson: $metaJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    episodeId,
    language,
    format,
    path,
    offsetMs,
    isPrimary,
    encoding,
    metaJson,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SubtitleTrackRow &&
          other.id == this.id &&
          other.episodeId == this.episodeId &&
          other.language == this.language &&
          other.format == this.format &&
          other.path == this.path &&
          other.offsetMs == this.offsetMs &&
          other.isPrimary == this.isPrimary &&
          other.encoding == this.encoding &&
          other.metaJson == this.metaJson &&
          other.createdAt == this.createdAt);
}

class SubtitleTracksCompanion extends UpdateCompanion<SubtitleTrackRow> {
  final Value<String> id;
  final Value<String> episodeId;
  final Value<String> language;
  final Value<String> format;
  final Value<String> path;
  final Value<int> offsetMs;
  final Value<bool> isPrimary;
  final Value<String> encoding;
  final Value<String?> metaJson;
  final Value<int> createdAt;
  final Value<int> rowid;
  const SubtitleTracksCompanion({
    this.id = const Value.absent(),
    this.episodeId = const Value.absent(),
    this.language = const Value.absent(),
    this.format = const Value.absent(),
    this.path = const Value.absent(),
    this.offsetMs = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.encoding = const Value.absent(),
    this.metaJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SubtitleTracksCompanion.insert({
    required String id,
    required String episodeId,
    this.language = const Value.absent(),
    required String format,
    required String path,
    this.offsetMs = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.encoding = const Value.absent(),
    this.metaJson = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       episodeId = Value(episodeId),
       format = Value(format),
       path = Value(path),
       createdAt = Value(createdAt);
  static Insertable<SubtitleTrackRow> custom({
    Expression<String>? id,
    Expression<String>? episodeId,
    Expression<String>? language,
    Expression<String>? format,
    Expression<String>? path,
    Expression<int>? offsetMs,
    Expression<bool>? isPrimary,
    Expression<String>? encoding,
    Expression<String>? metaJson,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (episodeId != null) 'episode_id': episodeId,
      if (language != null) 'language': language,
      if (format != null) 'format': format,
      if (path != null) 'path': path,
      if (offsetMs != null) 'offset_ms': offsetMs,
      if (isPrimary != null) 'is_primary': isPrimary,
      if (encoding != null) 'encoding': encoding,
      if (metaJson != null) 'meta_json': metaJson,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SubtitleTracksCompanion copyWith({
    Value<String>? id,
    Value<String>? episodeId,
    Value<String>? language,
    Value<String>? format,
    Value<String>? path,
    Value<int>? offsetMs,
    Value<bool>? isPrimary,
    Value<String>? encoding,
    Value<String?>? metaJson,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return SubtitleTracksCompanion(
      id: id ?? this.id,
      episodeId: episodeId ?? this.episodeId,
      language: language ?? this.language,
      format: format ?? this.format,
      path: path ?? this.path,
      offsetMs: offsetMs ?? this.offsetMs,
      isPrimary: isPrimary ?? this.isPrimary,
      encoding: encoding ?? this.encoding,
      metaJson: metaJson ?? this.metaJson,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (episodeId.present) {
      map['episode_id'] = Variable<String>(episodeId.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (offsetMs.present) {
      map['offset_ms'] = Variable<int>(offsetMs.value);
    }
    if (isPrimary.present) {
      map['is_primary'] = Variable<bool>(isPrimary.value);
    }
    if (encoding.present) {
      map['encoding'] = Variable<String>(encoding.value);
    }
    if (metaJson.present) {
      map['meta_json'] = Variable<String>(metaJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubtitleTracksCompanion(')
          ..write('id: $id, ')
          ..write('episodeId: $episodeId, ')
          ..write('language: $language, ')
          ..write('format: $format, ')
          ..write('path: $path, ')
          ..write('offsetMs: $offsetMs, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('encoding: $encoding, ')
          ..write('metaJson: $metaJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SubtitleLinesTable extends SubtitleLines
    with TableInfo<$SubtitleLinesTable, SubtitleLineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubtitleLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES subtitle_tracks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _lineIndexMeta = const VerificationMeta(
    'lineIndex',
  );
  @override
  late final GeneratedColumn<int> lineIndex = GeneratedColumn<int>(
    'line_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMsMeta = const VerificationMeta(
    'startMs',
  );
  @override
  late final GeneratedColumn<int> startMs = GeneratedColumn<int>(
    'start_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endMsMeta = const VerificationMeta('endMs');
  @override
  late final GeneratedColumn<int> endMs = GeneratedColumn<int>(
    'end_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lineTextMeta = const VerificationMeta(
    'lineText',
  );
  @override
  late final GeneratedColumn<String> lineText = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rawTextMeta = const VerificationMeta(
    'rawText',
  );
  @override
  late final GeneratedColumn<String> rawText = GeneratedColumn<String>(
    'raw_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _styleMeta = const VerificationMeta('style');
  @override
  late final GeneratedColumn<String> style = GeneratedColumn<String>(
    'style',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isSignMeta = const VerificationMeta('isSign');
  @override
  late final GeneratedColumn<bool> isSign = GeneratedColumn<bool>(
    'is_sign',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_sign" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _translationMeta = const VerificationMeta(
    'translation',
  );
  @override
  late final GeneratedColumn<String> translation = GeneratedColumn<String>(
    'translation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _metaJsonMeta = const VerificationMeta(
    'metaJson',
  );
  @override
  late final GeneratedColumn<String> metaJson = GeneratedColumn<String>(
    'meta_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    trackId,
    lineIndex,
    startMs,
    endMs,
    lineText,
    rawText,
    style,
    isSign,
    translation,
    metaJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subtitle_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<SubtitleLineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('line_index')) {
      context.handle(
        _lineIndexMeta,
        lineIndex.isAcceptableOrUnknown(data['line_index']!, _lineIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_lineIndexMeta);
    }
    if (data.containsKey('start_ms')) {
      context.handle(
        _startMsMeta,
        startMs.isAcceptableOrUnknown(data['start_ms']!, _startMsMeta),
      );
    } else if (isInserting) {
      context.missing(_startMsMeta);
    }
    if (data.containsKey('end_ms')) {
      context.handle(
        _endMsMeta,
        endMs.isAcceptableOrUnknown(data['end_ms']!, _endMsMeta),
      );
    } else if (isInserting) {
      context.missing(_endMsMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _lineTextMeta,
        lineText.isAcceptableOrUnknown(data['text']!, _lineTextMeta),
      );
    } else if (isInserting) {
      context.missing(_lineTextMeta);
    }
    if (data.containsKey('raw_text')) {
      context.handle(
        _rawTextMeta,
        rawText.isAcceptableOrUnknown(data['raw_text']!, _rawTextMeta),
      );
    } else if (isInserting) {
      context.missing(_rawTextMeta);
    }
    if (data.containsKey('style')) {
      context.handle(
        _styleMeta,
        style.isAcceptableOrUnknown(data['style']!, _styleMeta),
      );
    }
    if (data.containsKey('is_sign')) {
      context.handle(
        _isSignMeta,
        isSign.isAcceptableOrUnknown(data['is_sign']!, _isSignMeta),
      );
    }
    if (data.containsKey('translation')) {
      context.handle(
        _translationMeta,
        translation.isAcceptableOrUnknown(
          data['translation']!,
          _translationMeta,
        ),
      );
    }
    if (data.containsKey('meta_json')) {
      context.handle(
        _metaJsonMeta,
        metaJson.isAcceptableOrUnknown(data['meta_json']!, _metaJsonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SubtitleLineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SubtitleLineRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      )!,
      lineIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line_index'],
      )!,
      startMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_ms'],
      )!,
      endMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_ms'],
      )!,
      lineText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      rawText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_text'],
      )!,
      style: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}style'],
      ),
      isSign: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_sign'],
      )!,
      translation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translation'],
      ),
      metaJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta_json'],
      ),
    );
  }

  @override
  $SubtitleLinesTable createAlias(String alias) {
    return $SubtitleLinesTable(attachedDatabase, alias);
  }
}

class SubtitleLineRow extends DataClass implements Insertable<SubtitleLineRow> {
  final int id;
  final String trackId;
  final int lineIndex;
  final int startMs;
  final int endMs;
  final String lineText;
  final String rawText;
  final String? style;
  final bool isSign;
  final String? translation;
  final String? metaJson;
  const SubtitleLineRow({
    required this.id,
    required this.trackId,
    required this.lineIndex,
    required this.startMs,
    required this.endMs,
    required this.lineText,
    required this.rawText,
    this.style,
    required this.isSign,
    this.translation,
    this.metaJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['track_id'] = Variable<String>(trackId);
    map['line_index'] = Variable<int>(lineIndex);
    map['start_ms'] = Variable<int>(startMs);
    map['end_ms'] = Variable<int>(endMs);
    map['text'] = Variable<String>(lineText);
    map['raw_text'] = Variable<String>(rawText);
    if (!nullToAbsent || style != null) {
      map['style'] = Variable<String>(style);
    }
    map['is_sign'] = Variable<bool>(isSign);
    if (!nullToAbsent || translation != null) {
      map['translation'] = Variable<String>(translation);
    }
    if (!nullToAbsent || metaJson != null) {
      map['meta_json'] = Variable<String>(metaJson);
    }
    return map;
  }

  SubtitleLinesCompanion toCompanion(bool nullToAbsent) {
    return SubtitleLinesCompanion(
      id: Value(id),
      trackId: Value(trackId),
      lineIndex: Value(lineIndex),
      startMs: Value(startMs),
      endMs: Value(endMs),
      lineText: Value(lineText),
      rawText: Value(rawText),
      style: style == null && nullToAbsent
          ? const Value.absent()
          : Value(style),
      isSign: Value(isSign),
      translation: translation == null && nullToAbsent
          ? const Value.absent()
          : Value(translation),
      metaJson: metaJson == null && nullToAbsent
          ? const Value.absent()
          : Value(metaJson),
    );
  }

  factory SubtitleLineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SubtitleLineRow(
      id: serializer.fromJson<int>(json['id']),
      trackId: serializer.fromJson<String>(json['trackId']),
      lineIndex: serializer.fromJson<int>(json['lineIndex']),
      startMs: serializer.fromJson<int>(json['startMs']),
      endMs: serializer.fromJson<int>(json['endMs']),
      lineText: serializer.fromJson<String>(json['lineText']),
      rawText: serializer.fromJson<String>(json['rawText']),
      style: serializer.fromJson<String?>(json['style']),
      isSign: serializer.fromJson<bool>(json['isSign']),
      translation: serializer.fromJson<String?>(json['translation']),
      metaJson: serializer.fromJson<String?>(json['metaJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'trackId': serializer.toJson<String>(trackId),
      'lineIndex': serializer.toJson<int>(lineIndex),
      'startMs': serializer.toJson<int>(startMs),
      'endMs': serializer.toJson<int>(endMs),
      'lineText': serializer.toJson<String>(lineText),
      'rawText': serializer.toJson<String>(rawText),
      'style': serializer.toJson<String?>(style),
      'isSign': serializer.toJson<bool>(isSign),
      'translation': serializer.toJson<String?>(translation),
      'metaJson': serializer.toJson<String?>(metaJson),
    };
  }

  SubtitleLineRow copyWith({
    int? id,
    String? trackId,
    int? lineIndex,
    int? startMs,
    int? endMs,
    String? lineText,
    String? rawText,
    Value<String?> style = const Value.absent(),
    bool? isSign,
    Value<String?> translation = const Value.absent(),
    Value<String?> metaJson = const Value.absent(),
  }) => SubtitleLineRow(
    id: id ?? this.id,
    trackId: trackId ?? this.trackId,
    lineIndex: lineIndex ?? this.lineIndex,
    startMs: startMs ?? this.startMs,
    endMs: endMs ?? this.endMs,
    lineText: lineText ?? this.lineText,
    rawText: rawText ?? this.rawText,
    style: style.present ? style.value : this.style,
    isSign: isSign ?? this.isSign,
    translation: translation.present ? translation.value : this.translation,
    metaJson: metaJson.present ? metaJson.value : this.metaJson,
  );
  SubtitleLineRow copyWithCompanion(SubtitleLinesCompanion data) {
    return SubtitleLineRow(
      id: data.id.present ? data.id.value : this.id,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      lineIndex: data.lineIndex.present ? data.lineIndex.value : this.lineIndex,
      startMs: data.startMs.present ? data.startMs.value : this.startMs,
      endMs: data.endMs.present ? data.endMs.value : this.endMs,
      lineText: data.lineText.present ? data.lineText.value : this.lineText,
      rawText: data.rawText.present ? data.rawText.value : this.rawText,
      style: data.style.present ? data.style.value : this.style,
      isSign: data.isSign.present ? data.isSign.value : this.isSign,
      translation: data.translation.present
          ? data.translation.value
          : this.translation,
      metaJson: data.metaJson.present ? data.metaJson.value : this.metaJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SubtitleLineRow(')
          ..write('id: $id, ')
          ..write('trackId: $trackId, ')
          ..write('lineIndex: $lineIndex, ')
          ..write('startMs: $startMs, ')
          ..write('endMs: $endMs, ')
          ..write('lineText: $lineText, ')
          ..write('rawText: $rawText, ')
          ..write('style: $style, ')
          ..write('isSign: $isSign, ')
          ..write('translation: $translation, ')
          ..write('metaJson: $metaJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    trackId,
    lineIndex,
    startMs,
    endMs,
    lineText,
    rawText,
    style,
    isSign,
    translation,
    metaJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SubtitleLineRow &&
          other.id == this.id &&
          other.trackId == this.trackId &&
          other.lineIndex == this.lineIndex &&
          other.startMs == this.startMs &&
          other.endMs == this.endMs &&
          other.lineText == this.lineText &&
          other.rawText == this.rawText &&
          other.style == this.style &&
          other.isSign == this.isSign &&
          other.translation == this.translation &&
          other.metaJson == this.metaJson);
}

class SubtitleLinesCompanion extends UpdateCompanion<SubtitleLineRow> {
  final Value<int> id;
  final Value<String> trackId;
  final Value<int> lineIndex;
  final Value<int> startMs;
  final Value<int> endMs;
  final Value<String> lineText;
  final Value<String> rawText;
  final Value<String?> style;
  final Value<bool> isSign;
  final Value<String?> translation;
  final Value<String?> metaJson;
  const SubtitleLinesCompanion({
    this.id = const Value.absent(),
    this.trackId = const Value.absent(),
    this.lineIndex = const Value.absent(),
    this.startMs = const Value.absent(),
    this.endMs = const Value.absent(),
    this.lineText = const Value.absent(),
    this.rawText = const Value.absent(),
    this.style = const Value.absent(),
    this.isSign = const Value.absent(),
    this.translation = const Value.absent(),
    this.metaJson = const Value.absent(),
  });
  SubtitleLinesCompanion.insert({
    this.id = const Value.absent(),
    required String trackId,
    required int lineIndex,
    required int startMs,
    required int endMs,
    required String lineText,
    required String rawText,
    this.style = const Value.absent(),
    this.isSign = const Value.absent(),
    this.translation = const Value.absent(),
    this.metaJson = const Value.absent(),
  }) : trackId = Value(trackId),
       lineIndex = Value(lineIndex),
       startMs = Value(startMs),
       endMs = Value(endMs),
       lineText = Value(lineText),
       rawText = Value(rawText);
  static Insertable<SubtitleLineRow> custom({
    Expression<int>? id,
    Expression<String>? trackId,
    Expression<int>? lineIndex,
    Expression<int>? startMs,
    Expression<int>? endMs,
    Expression<String>? lineText,
    Expression<String>? rawText,
    Expression<String>? style,
    Expression<bool>? isSign,
    Expression<String>? translation,
    Expression<String>? metaJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (trackId != null) 'track_id': trackId,
      if (lineIndex != null) 'line_index': lineIndex,
      if (startMs != null) 'start_ms': startMs,
      if (endMs != null) 'end_ms': endMs,
      if (lineText != null) 'text': lineText,
      if (rawText != null) 'raw_text': rawText,
      if (style != null) 'style': style,
      if (isSign != null) 'is_sign': isSign,
      if (translation != null) 'translation': translation,
      if (metaJson != null) 'meta_json': metaJson,
    });
  }

  SubtitleLinesCompanion copyWith({
    Value<int>? id,
    Value<String>? trackId,
    Value<int>? lineIndex,
    Value<int>? startMs,
    Value<int>? endMs,
    Value<String>? lineText,
    Value<String>? rawText,
    Value<String?>? style,
    Value<bool>? isSign,
    Value<String?>? translation,
    Value<String?>? metaJson,
  }) {
    return SubtitleLinesCompanion(
      id: id ?? this.id,
      trackId: trackId ?? this.trackId,
      lineIndex: lineIndex ?? this.lineIndex,
      startMs: startMs ?? this.startMs,
      endMs: endMs ?? this.endMs,
      lineText: lineText ?? this.lineText,
      rawText: rawText ?? this.rawText,
      style: style ?? this.style,
      isSign: isSign ?? this.isSign,
      translation: translation ?? this.translation,
      metaJson: metaJson ?? this.metaJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (lineIndex.present) {
      map['line_index'] = Variable<int>(lineIndex.value);
    }
    if (startMs.present) {
      map['start_ms'] = Variable<int>(startMs.value);
    }
    if (endMs.present) {
      map['end_ms'] = Variable<int>(endMs.value);
    }
    if (lineText.present) {
      map['text'] = Variable<String>(lineText.value);
    }
    if (rawText.present) {
      map['raw_text'] = Variable<String>(rawText.value);
    }
    if (style.present) {
      map['style'] = Variable<String>(style.value);
    }
    if (isSign.present) {
      map['is_sign'] = Variable<bool>(isSign.value);
    }
    if (translation.present) {
      map['translation'] = Variable<String>(translation.value);
    }
    if (metaJson.present) {
      map['meta_json'] = Variable<String>(metaJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubtitleLinesCompanion(')
          ..write('id: $id, ')
          ..write('trackId: $trackId, ')
          ..write('lineIndex: $lineIndex, ')
          ..write('startMs: $startMs, ')
          ..write('endMs: $endMs, ')
          ..write('lineText: $lineText, ')
          ..write('rawText: $rawText, ')
          ..write('style: $style, ')
          ..write('isSign: $isSign, ')
          ..write('translation: $translation, ')
          ..write('metaJson: $metaJson')
          ..write(')'))
        .toString();
  }
}

class $DictionarySourcesTable extends DictionarySources
    with TableInfo<$DictionarySourcesTable, DictionarySourceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DictionarySourcesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formatVersionMeta = const VerificationMeta(
    'formatVersion',
  );
  @override
  late final GeneratedColumn<int> formatVersion = GeneratedColumn<int>(
    'format_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<String> revision = GeneratedColumn<String>(
    'revision',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _termCountMeta = const VerificationMeta(
    'termCount',
  );
  @override
  late final GeneratedColumn<int> termCount = GeneratedColumn<int>(
    'term_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _kanjiCountMeta = const VerificationMeta(
    'kanjiCount',
  );
  @override
  late final GeneratedColumn<int> kanjiCount = GeneratedColumn<int>(
    'kanji_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _importedAtMeta = const VerificationMeta(
    'importedAt',
  );
  @override
  late final GeneratedColumn<int> importedAt = GeneratedColumn<int>(
    'imported_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metaJsonMeta = const VerificationMeta(
    'metaJson',
  );
  @override
  late final GeneratedColumn<String> metaJson = GeneratedColumn<String>(
    'meta_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    formatVersion,
    revision,
    priority,
    enabled,
    termCount,
    kanjiCount,
    importedAt,
    metaJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dictionary_sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<DictionarySourceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('format_version')) {
      context.handle(
        _formatVersionMeta,
        formatVersion.isAcceptableOrUnknown(
          data['format_version']!,
          _formatVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_formatVersionMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('term_count')) {
      context.handle(
        _termCountMeta,
        termCount.isAcceptableOrUnknown(data['term_count']!, _termCountMeta),
      );
    }
    if (data.containsKey('kanji_count')) {
      context.handle(
        _kanjiCountMeta,
        kanjiCount.isAcceptableOrUnknown(data['kanji_count']!, _kanjiCountMeta),
      );
    }
    if (data.containsKey('imported_at')) {
      context.handle(
        _importedAtMeta,
        importedAt.isAcceptableOrUnknown(data['imported_at']!, _importedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_importedAtMeta);
    }
    if (data.containsKey('meta_json')) {
      context.handle(
        _metaJsonMeta,
        metaJson.isAcceptableOrUnknown(data['meta_json']!, _metaJsonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DictionarySourceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DictionarySourceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      formatVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}format_version'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revision'],
      ),
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      termCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}term_count'],
      )!,
      kanjiCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kanji_count'],
      )!,
      importedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}imported_at'],
      )!,
      metaJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta_json'],
      ),
    );
  }

  @override
  $DictionarySourcesTable createAlias(String alias) {
    return $DictionarySourcesTable(attachedDatabase, alias);
  }
}

class DictionarySourceRow extends DataClass
    implements Insertable<DictionarySourceRow> {
  final String id;
  final String name;
  final int formatVersion;
  final String? revision;
  final int priority;
  final bool enabled;
  final int termCount;
  final int kanjiCount;
  final int importedAt;
  final String? metaJson;
  const DictionarySourceRow({
    required this.id,
    required this.name,
    required this.formatVersion,
    this.revision,
    required this.priority,
    required this.enabled,
    required this.termCount,
    required this.kanjiCount,
    required this.importedAt,
    this.metaJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['format_version'] = Variable<int>(formatVersion);
    if (!nullToAbsent || revision != null) {
      map['revision'] = Variable<String>(revision);
    }
    map['priority'] = Variable<int>(priority);
    map['enabled'] = Variable<bool>(enabled);
    map['term_count'] = Variable<int>(termCount);
    map['kanji_count'] = Variable<int>(kanjiCount);
    map['imported_at'] = Variable<int>(importedAt);
    if (!nullToAbsent || metaJson != null) {
      map['meta_json'] = Variable<String>(metaJson);
    }
    return map;
  }

  DictionarySourcesCompanion toCompanion(bool nullToAbsent) {
    return DictionarySourcesCompanion(
      id: Value(id),
      name: Value(name),
      formatVersion: Value(formatVersion),
      revision: revision == null && nullToAbsent
          ? const Value.absent()
          : Value(revision),
      priority: Value(priority),
      enabled: Value(enabled),
      termCount: Value(termCount),
      kanjiCount: Value(kanjiCount),
      importedAt: Value(importedAt),
      metaJson: metaJson == null && nullToAbsent
          ? const Value.absent()
          : Value(metaJson),
    );
  }

  factory DictionarySourceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DictionarySourceRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      formatVersion: serializer.fromJson<int>(json['formatVersion']),
      revision: serializer.fromJson<String?>(json['revision']),
      priority: serializer.fromJson<int>(json['priority']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      termCount: serializer.fromJson<int>(json['termCount']),
      kanjiCount: serializer.fromJson<int>(json['kanjiCount']),
      importedAt: serializer.fromJson<int>(json['importedAt']),
      metaJson: serializer.fromJson<String?>(json['metaJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'formatVersion': serializer.toJson<int>(formatVersion),
      'revision': serializer.toJson<String?>(revision),
      'priority': serializer.toJson<int>(priority),
      'enabled': serializer.toJson<bool>(enabled),
      'termCount': serializer.toJson<int>(termCount),
      'kanjiCount': serializer.toJson<int>(kanjiCount),
      'importedAt': serializer.toJson<int>(importedAt),
      'metaJson': serializer.toJson<String?>(metaJson),
    };
  }

  DictionarySourceRow copyWith({
    String? id,
    String? name,
    int? formatVersion,
    Value<String?> revision = const Value.absent(),
    int? priority,
    bool? enabled,
    int? termCount,
    int? kanjiCount,
    int? importedAt,
    Value<String?> metaJson = const Value.absent(),
  }) => DictionarySourceRow(
    id: id ?? this.id,
    name: name ?? this.name,
    formatVersion: formatVersion ?? this.formatVersion,
    revision: revision.present ? revision.value : this.revision,
    priority: priority ?? this.priority,
    enabled: enabled ?? this.enabled,
    termCount: termCount ?? this.termCount,
    kanjiCount: kanjiCount ?? this.kanjiCount,
    importedAt: importedAt ?? this.importedAt,
    metaJson: metaJson.present ? metaJson.value : this.metaJson,
  );
  DictionarySourceRow copyWithCompanion(DictionarySourcesCompanion data) {
    return DictionarySourceRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      formatVersion: data.formatVersion.present
          ? data.formatVersion.value
          : this.formatVersion,
      revision: data.revision.present ? data.revision.value : this.revision,
      priority: data.priority.present ? data.priority.value : this.priority,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      termCount: data.termCount.present ? data.termCount.value : this.termCount,
      kanjiCount: data.kanjiCount.present
          ? data.kanjiCount.value
          : this.kanjiCount,
      importedAt: data.importedAt.present
          ? data.importedAt.value
          : this.importedAt,
      metaJson: data.metaJson.present ? data.metaJson.value : this.metaJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DictionarySourceRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('formatVersion: $formatVersion, ')
          ..write('revision: $revision, ')
          ..write('priority: $priority, ')
          ..write('enabled: $enabled, ')
          ..write('termCount: $termCount, ')
          ..write('kanjiCount: $kanjiCount, ')
          ..write('importedAt: $importedAt, ')
          ..write('metaJson: $metaJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    formatVersion,
    revision,
    priority,
    enabled,
    termCount,
    kanjiCount,
    importedAt,
    metaJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DictionarySourceRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.formatVersion == this.formatVersion &&
          other.revision == this.revision &&
          other.priority == this.priority &&
          other.enabled == this.enabled &&
          other.termCount == this.termCount &&
          other.kanjiCount == this.kanjiCount &&
          other.importedAt == this.importedAt &&
          other.metaJson == this.metaJson);
}

class DictionarySourcesCompanion extends UpdateCompanion<DictionarySourceRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> formatVersion;
  final Value<String?> revision;
  final Value<int> priority;
  final Value<bool> enabled;
  final Value<int> termCount;
  final Value<int> kanjiCount;
  final Value<int> importedAt;
  final Value<String?> metaJson;
  final Value<int> rowid;
  const DictionarySourcesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.formatVersion = const Value.absent(),
    this.revision = const Value.absent(),
    this.priority = const Value.absent(),
    this.enabled = const Value.absent(),
    this.termCount = const Value.absent(),
    this.kanjiCount = const Value.absent(),
    this.importedAt = const Value.absent(),
    this.metaJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DictionarySourcesCompanion.insert({
    required String id,
    required String name,
    required int formatVersion,
    this.revision = const Value.absent(),
    this.priority = const Value.absent(),
    this.enabled = const Value.absent(),
    this.termCount = const Value.absent(),
    this.kanjiCount = const Value.absent(),
    required int importedAt,
    this.metaJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       formatVersion = Value(formatVersion),
       importedAt = Value(importedAt);
  static Insertable<DictionarySourceRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? formatVersion,
    Expression<String>? revision,
    Expression<int>? priority,
    Expression<bool>? enabled,
    Expression<int>? termCount,
    Expression<int>? kanjiCount,
    Expression<int>? importedAt,
    Expression<String>? metaJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (formatVersion != null) 'format_version': formatVersion,
      if (revision != null) 'revision': revision,
      if (priority != null) 'priority': priority,
      if (enabled != null) 'enabled': enabled,
      if (termCount != null) 'term_count': termCount,
      if (kanjiCount != null) 'kanji_count': kanjiCount,
      if (importedAt != null) 'imported_at': importedAt,
      if (metaJson != null) 'meta_json': metaJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DictionarySourcesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? formatVersion,
    Value<String?>? revision,
    Value<int>? priority,
    Value<bool>? enabled,
    Value<int>? termCount,
    Value<int>? kanjiCount,
    Value<int>? importedAt,
    Value<String?>? metaJson,
    Value<int>? rowid,
  }) {
    return DictionarySourcesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      formatVersion: formatVersion ?? this.formatVersion,
      revision: revision ?? this.revision,
      priority: priority ?? this.priority,
      enabled: enabled ?? this.enabled,
      termCount: termCount ?? this.termCount,
      kanjiCount: kanjiCount ?? this.kanjiCount,
      importedAt: importedAt ?? this.importedAt,
      metaJson: metaJson ?? this.metaJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (formatVersion.present) {
      map['format_version'] = Variable<int>(formatVersion.value);
    }
    if (revision.present) {
      map['revision'] = Variable<String>(revision.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (termCount.present) {
      map['term_count'] = Variable<int>(termCount.value);
    }
    if (kanjiCount.present) {
      map['kanji_count'] = Variable<int>(kanjiCount.value);
    }
    if (importedAt.present) {
      map['imported_at'] = Variable<int>(importedAt.value);
    }
    if (metaJson.present) {
      map['meta_json'] = Variable<String>(metaJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DictionarySourcesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('formatVersion: $formatVersion, ')
          ..write('revision: $revision, ')
          ..write('priority: $priority, ')
          ..write('enabled: $enabled, ')
          ..write('termCount: $termCount, ')
          ..write('kanjiCount: $kanjiCount, ')
          ..write('importedAt: $importedAt, ')
          ..write('metaJson: $metaJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DictTermsTable extends DictTerms
    with TableInfo<$DictTermsTable, DictTermRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DictTermsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES dictionary_sources (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _expressionMeta = const VerificationMeta(
    'expression',
  );
  @override
  late final GeneratedColumn<String> expression = GeneratedColumn<String>(
    'expression',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readingMeta = const VerificationMeta(
    'reading',
  );
  @override
  late final GeneratedColumn<String> reading = GeneratedColumn<String>(
    'reading',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _definitionTagsMeta = const VerificationMeta(
    'definitionTags',
  );
  @override
  late final GeneratedColumn<String> definitionTags = GeneratedColumn<String>(
    'definition_tags',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rulesMeta = const VerificationMeta('rules');
  @override
  late final GeneratedColumn<String> rules = GeneratedColumn<String>(
    'rules',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<int> score = GeneratedColumn<int>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _glossaryJsonMeta = const VerificationMeta(
    'glossaryJson',
  );
  @override
  late final GeneratedColumn<String> glossaryJson = GeneratedColumn<String>(
    'glossary_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sequenceMeta = const VerificationMeta(
    'sequence',
  );
  @override
  late final GeneratedColumn<int> sequence = GeneratedColumn<int>(
    'sequence',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _termTagsMeta = const VerificationMeta(
    'termTags',
  );
  @override
  late final GeneratedColumn<String> termTags = GeneratedColumn<String>(
    'term_tags',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _frequencyJsonMeta = const VerificationMeta(
    'frequencyJson',
  );
  @override
  late final GeneratedColumn<String> frequencyJson = GeneratedColumn<String>(
    'frequency_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pitchJsonMeta = const VerificationMeta(
    'pitchJson',
  );
  @override
  late final GeneratedColumn<String> pitchJson = GeneratedColumn<String>(
    'pitch_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceId,
    expression,
    reading,
    definitionTags,
    rules,
    score,
    glossaryJson,
    sequence,
    termTags,
    frequencyJson,
    pitchJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dict_terms';
  @override
  VerificationContext validateIntegrity(
    Insertable<DictTermRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('expression')) {
      context.handle(
        _expressionMeta,
        expression.isAcceptableOrUnknown(data['expression']!, _expressionMeta),
      );
    } else if (isInserting) {
      context.missing(_expressionMeta);
    }
    if (data.containsKey('reading')) {
      context.handle(
        _readingMeta,
        reading.isAcceptableOrUnknown(data['reading']!, _readingMeta),
      );
    }
    if (data.containsKey('definition_tags')) {
      context.handle(
        _definitionTagsMeta,
        definitionTags.isAcceptableOrUnknown(
          data['definition_tags']!,
          _definitionTagsMeta,
        ),
      );
    }
    if (data.containsKey('rules')) {
      context.handle(
        _rulesMeta,
        rules.isAcceptableOrUnknown(data['rules']!, _rulesMeta),
      );
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    }
    if (data.containsKey('glossary_json')) {
      context.handle(
        _glossaryJsonMeta,
        glossaryJson.isAcceptableOrUnknown(
          data['glossary_json']!,
          _glossaryJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_glossaryJsonMeta);
    }
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    }
    if (data.containsKey('term_tags')) {
      context.handle(
        _termTagsMeta,
        termTags.isAcceptableOrUnknown(data['term_tags']!, _termTagsMeta),
      );
    }
    if (data.containsKey('frequency_json')) {
      context.handle(
        _frequencyJsonMeta,
        frequencyJson.isAcceptableOrUnknown(
          data['frequency_json']!,
          _frequencyJsonMeta,
        ),
      );
    }
    if (data.containsKey('pitch_json')) {
      context.handle(
        _pitchJsonMeta,
        pitchJson.isAcceptableOrUnknown(data['pitch_json']!, _pitchJsonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DictTermRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DictTermRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      expression: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expression'],
      )!,
      reading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading'],
      ),
      definitionTags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition_tags'],
      ),
      rules: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rules'],
      ),
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score'],
      )!,
      glossaryJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}glossary_json'],
      )!,
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      ),
      termTags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}term_tags'],
      ),
      frequencyJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}frequency_json'],
      ),
      pitchJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pitch_json'],
      ),
    );
  }

  @override
  $DictTermsTable createAlias(String alias) {
    return $DictTermsTable(attachedDatabase, alias);
  }
}

class DictTermRow extends DataClass implements Insertable<DictTermRow> {
  final int id;
  final String sourceId;
  final String expression;
  final String? reading;
  final String? definitionTags;
  final String? rules;
  final int score;
  final String glossaryJson;
  final int? sequence;
  final String? termTags;
  final String? frequencyJson;
  final String? pitchJson;
  const DictTermRow({
    required this.id,
    required this.sourceId,
    required this.expression,
    this.reading,
    this.definitionTags,
    this.rules,
    required this.score,
    required this.glossaryJson,
    this.sequence,
    this.termTags,
    this.frequencyJson,
    this.pitchJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source_id'] = Variable<String>(sourceId);
    map['expression'] = Variable<String>(expression);
    if (!nullToAbsent || reading != null) {
      map['reading'] = Variable<String>(reading);
    }
    if (!nullToAbsent || definitionTags != null) {
      map['definition_tags'] = Variable<String>(definitionTags);
    }
    if (!nullToAbsent || rules != null) {
      map['rules'] = Variable<String>(rules);
    }
    map['score'] = Variable<int>(score);
    map['glossary_json'] = Variable<String>(glossaryJson);
    if (!nullToAbsent || sequence != null) {
      map['sequence'] = Variable<int>(sequence);
    }
    if (!nullToAbsent || termTags != null) {
      map['term_tags'] = Variable<String>(termTags);
    }
    if (!nullToAbsent || frequencyJson != null) {
      map['frequency_json'] = Variable<String>(frequencyJson);
    }
    if (!nullToAbsent || pitchJson != null) {
      map['pitch_json'] = Variable<String>(pitchJson);
    }
    return map;
  }

  DictTermsCompanion toCompanion(bool nullToAbsent) {
    return DictTermsCompanion(
      id: Value(id),
      sourceId: Value(sourceId),
      expression: Value(expression),
      reading: reading == null && nullToAbsent
          ? const Value.absent()
          : Value(reading),
      definitionTags: definitionTags == null && nullToAbsent
          ? const Value.absent()
          : Value(definitionTags),
      rules: rules == null && nullToAbsent
          ? const Value.absent()
          : Value(rules),
      score: Value(score),
      glossaryJson: Value(glossaryJson),
      sequence: sequence == null && nullToAbsent
          ? const Value.absent()
          : Value(sequence),
      termTags: termTags == null && nullToAbsent
          ? const Value.absent()
          : Value(termTags),
      frequencyJson: frequencyJson == null && nullToAbsent
          ? const Value.absent()
          : Value(frequencyJson),
      pitchJson: pitchJson == null && nullToAbsent
          ? const Value.absent()
          : Value(pitchJson),
    );
  }

  factory DictTermRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DictTermRow(
      id: serializer.fromJson<int>(json['id']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      expression: serializer.fromJson<String>(json['expression']),
      reading: serializer.fromJson<String?>(json['reading']),
      definitionTags: serializer.fromJson<String?>(json['definitionTags']),
      rules: serializer.fromJson<String?>(json['rules']),
      score: serializer.fromJson<int>(json['score']),
      glossaryJson: serializer.fromJson<String>(json['glossaryJson']),
      sequence: serializer.fromJson<int?>(json['sequence']),
      termTags: serializer.fromJson<String?>(json['termTags']),
      frequencyJson: serializer.fromJson<String?>(json['frequencyJson']),
      pitchJson: serializer.fromJson<String?>(json['pitchJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sourceId': serializer.toJson<String>(sourceId),
      'expression': serializer.toJson<String>(expression),
      'reading': serializer.toJson<String?>(reading),
      'definitionTags': serializer.toJson<String?>(definitionTags),
      'rules': serializer.toJson<String?>(rules),
      'score': serializer.toJson<int>(score),
      'glossaryJson': serializer.toJson<String>(glossaryJson),
      'sequence': serializer.toJson<int?>(sequence),
      'termTags': serializer.toJson<String?>(termTags),
      'frequencyJson': serializer.toJson<String?>(frequencyJson),
      'pitchJson': serializer.toJson<String?>(pitchJson),
    };
  }

  DictTermRow copyWith({
    int? id,
    String? sourceId,
    String? expression,
    Value<String?> reading = const Value.absent(),
    Value<String?> definitionTags = const Value.absent(),
    Value<String?> rules = const Value.absent(),
    int? score,
    String? glossaryJson,
    Value<int?> sequence = const Value.absent(),
    Value<String?> termTags = const Value.absent(),
    Value<String?> frequencyJson = const Value.absent(),
    Value<String?> pitchJson = const Value.absent(),
  }) => DictTermRow(
    id: id ?? this.id,
    sourceId: sourceId ?? this.sourceId,
    expression: expression ?? this.expression,
    reading: reading.present ? reading.value : this.reading,
    definitionTags: definitionTags.present
        ? definitionTags.value
        : this.definitionTags,
    rules: rules.present ? rules.value : this.rules,
    score: score ?? this.score,
    glossaryJson: glossaryJson ?? this.glossaryJson,
    sequence: sequence.present ? sequence.value : this.sequence,
    termTags: termTags.present ? termTags.value : this.termTags,
    frequencyJson: frequencyJson.present
        ? frequencyJson.value
        : this.frequencyJson,
    pitchJson: pitchJson.present ? pitchJson.value : this.pitchJson,
  );
  DictTermRow copyWithCompanion(DictTermsCompanion data) {
    return DictTermRow(
      id: data.id.present ? data.id.value : this.id,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      expression: data.expression.present
          ? data.expression.value
          : this.expression,
      reading: data.reading.present ? data.reading.value : this.reading,
      definitionTags: data.definitionTags.present
          ? data.definitionTags.value
          : this.definitionTags,
      rules: data.rules.present ? data.rules.value : this.rules,
      score: data.score.present ? data.score.value : this.score,
      glossaryJson: data.glossaryJson.present
          ? data.glossaryJson.value
          : this.glossaryJson,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      termTags: data.termTags.present ? data.termTags.value : this.termTags,
      frequencyJson: data.frequencyJson.present
          ? data.frequencyJson.value
          : this.frequencyJson,
      pitchJson: data.pitchJson.present ? data.pitchJson.value : this.pitchJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DictTermRow(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('expression: $expression, ')
          ..write('reading: $reading, ')
          ..write('definitionTags: $definitionTags, ')
          ..write('rules: $rules, ')
          ..write('score: $score, ')
          ..write('glossaryJson: $glossaryJson, ')
          ..write('sequence: $sequence, ')
          ..write('termTags: $termTags, ')
          ..write('frequencyJson: $frequencyJson, ')
          ..write('pitchJson: $pitchJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourceId,
    expression,
    reading,
    definitionTags,
    rules,
    score,
    glossaryJson,
    sequence,
    termTags,
    frequencyJson,
    pitchJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DictTermRow &&
          other.id == this.id &&
          other.sourceId == this.sourceId &&
          other.expression == this.expression &&
          other.reading == this.reading &&
          other.definitionTags == this.definitionTags &&
          other.rules == this.rules &&
          other.score == this.score &&
          other.glossaryJson == this.glossaryJson &&
          other.sequence == this.sequence &&
          other.termTags == this.termTags &&
          other.frequencyJson == this.frequencyJson &&
          other.pitchJson == this.pitchJson);
}

class DictTermsCompanion extends UpdateCompanion<DictTermRow> {
  final Value<int> id;
  final Value<String> sourceId;
  final Value<String> expression;
  final Value<String?> reading;
  final Value<String?> definitionTags;
  final Value<String?> rules;
  final Value<int> score;
  final Value<String> glossaryJson;
  final Value<int?> sequence;
  final Value<String?> termTags;
  final Value<String?> frequencyJson;
  final Value<String?> pitchJson;
  const DictTermsCompanion({
    this.id = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.expression = const Value.absent(),
    this.reading = const Value.absent(),
    this.definitionTags = const Value.absent(),
    this.rules = const Value.absent(),
    this.score = const Value.absent(),
    this.glossaryJson = const Value.absent(),
    this.sequence = const Value.absent(),
    this.termTags = const Value.absent(),
    this.frequencyJson = const Value.absent(),
    this.pitchJson = const Value.absent(),
  });
  DictTermsCompanion.insert({
    this.id = const Value.absent(),
    required String sourceId,
    required String expression,
    this.reading = const Value.absent(),
    this.definitionTags = const Value.absent(),
    this.rules = const Value.absent(),
    this.score = const Value.absent(),
    required String glossaryJson,
    this.sequence = const Value.absent(),
    this.termTags = const Value.absent(),
    this.frequencyJson = const Value.absent(),
    this.pitchJson = const Value.absent(),
  }) : sourceId = Value(sourceId),
       expression = Value(expression),
       glossaryJson = Value(glossaryJson);
  static Insertable<DictTermRow> custom({
    Expression<int>? id,
    Expression<String>? sourceId,
    Expression<String>? expression,
    Expression<String>? reading,
    Expression<String>? definitionTags,
    Expression<String>? rules,
    Expression<int>? score,
    Expression<String>? glossaryJson,
    Expression<int>? sequence,
    Expression<String>? termTags,
    Expression<String>? frequencyJson,
    Expression<String>? pitchJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceId != null) 'source_id': sourceId,
      if (expression != null) 'expression': expression,
      if (reading != null) 'reading': reading,
      if (definitionTags != null) 'definition_tags': definitionTags,
      if (rules != null) 'rules': rules,
      if (score != null) 'score': score,
      if (glossaryJson != null) 'glossary_json': glossaryJson,
      if (sequence != null) 'sequence': sequence,
      if (termTags != null) 'term_tags': termTags,
      if (frequencyJson != null) 'frequency_json': frequencyJson,
      if (pitchJson != null) 'pitch_json': pitchJson,
    });
  }

  DictTermsCompanion copyWith({
    Value<int>? id,
    Value<String>? sourceId,
    Value<String>? expression,
    Value<String?>? reading,
    Value<String?>? definitionTags,
    Value<String?>? rules,
    Value<int>? score,
    Value<String>? glossaryJson,
    Value<int?>? sequence,
    Value<String?>? termTags,
    Value<String?>? frequencyJson,
    Value<String?>? pitchJson,
  }) {
    return DictTermsCompanion(
      id: id ?? this.id,
      sourceId: sourceId ?? this.sourceId,
      expression: expression ?? this.expression,
      reading: reading ?? this.reading,
      definitionTags: definitionTags ?? this.definitionTags,
      rules: rules ?? this.rules,
      score: score ?? this.score,
      glossaryJson: glossaryJson ?? this.glossaryJson,
      sequence: sequence ?? this.sequence,
      termTags: termTags ?? this.termTags,
      frequencyJson: frequencyJson ?? this.frequencyJson,
      pitchJson: pitchJson ?? this.pitchJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (expression.present) {
      map['expression'] = Variable<String>(expression.value);
    }
    if (reading.present) {
      map['reading'] = Variable<String>(reading.value);
    }
    if (definitionTags.present) {
      map['definition_tags'] = Variable<String>(definitionTags.value);
    }
    if (rules.present) {
      map['rules'] = Variable<String>(rules.value);
    }
    if (score.present) {
      map['score'] = Variable<int>(score.value);
    }
    if (glossaryJson.present) {
      map['glossary_json'] = Variable<String>(glossaryJson.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (termTags.present) {
      map['term_tags'] = Variable<String>(termTags.value);
    }
    if (frequencyJson.present) {
      map['frequency_json'] = Variable<String>(frequencyJson.value);
    }
    if (pitchJson.present) {
      map['pitch_json'] = Variable<String>(pitchJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DictTermsCompanion(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('expression: $expression, ')
          ..write('reading: $reading, ')
          ..write('definitionTags: $definitionTags, ')
          ..write('rules: $rules, ')
          ..write('score: $score, ')
          ..write('glossaryJson: $glossaryJson, ')
          ..write('sequence: $sequence, ')
          ..write('termTags: $termTags, ')
          ..write('frequencyJson: $frequencyJson, ')
          ..write('pitchJson: $pitchJson')
          ..write(')'))
        .toString();
  }
}

class $DictKanjiTable extends DictKanji
    with TableInfo<$DictKanjiTable, DictKanjiRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DictKanjiTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES dictionary_sources (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _characterMeta = const VerificationMeta(
    'character',
  );
  @override
  late final GeneratedColumn<String> character = GeneratedColumn<String>(
    'character',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _onyomiJsonMeta = const VerificationMeta(
    'onyomiJson',
  );
  @override
  late final GeneratedColumn<String> onyomiJson = GeneratedColumn<String>(
    'onyomi_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kunyomiJsonMeta = const VerificationMeta(
    'kunyomiJson',
  );
  @override
  late final GeneratedColumn<String> kunyomiJson = GeneratedColumn<String>(
    'kunyomi_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
    'tags',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _meaningsJsonMeta = const VerificationMeta(
    'meaningsJson',
  );
  @override
  late final GeneratedColumn<String> meaningsJson = GeneratedColumn<String>(
    'meanings_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statsJsonMeta = const VerificationMeta(
    'statsJson',
  );
  @override
  late final GeneratedColumn<String> statsJson = GeneratedColumn<String>(
    'stats_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceId,
    character,
    onyomiJson,
    kunyomiJson,
    tags,
    meaningsJson,
    statsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dict_kanji';
  @override
  VerificationContext validateIntegrity(
    Insertable<DictKanjiRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('character')) {
      context.handle(
        _characterMeta,
        character.isAcceptableOrUnknown(data['character']!, _characterMeta),
      );
    } else if (isInserting) {
      context.missing(_characterMeta);
    }
    if (data.containsKey('onyomi_json')) {
      context.handle(
        _onyomiJsonMeta,
        onyomiJson.isAcceptableOrUnknown(data['onyomi_json']!, _onyomiJsonMeta),
      );
    }
    if (data.containsKey('kunyomi_json')) {
      context.handle(
        _kunyomiJsonMeta,
        kunyomiJson.isAcceptableOrUnknown(
          data['kunyomi_json']!,
          _kunyomiJsonMeta,
        ),
      );
    }
    if (data.containsKey('tags')) {
      context.handle(
        _tagsMeta,
        tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta),
      );
    }
    if (data.containsKey('meanings_json')) {
      context.handle(
        _meaningsJsonMeta,
        meaningsJson.isAcceptableOrUnknown(
          data['meanings_json']!,
          _meaningsJsonMeta,
        ),
      );
    }
    if (data.containsKey('stats_json')) {
      context.handle(
        _statsJsonMeta,
        statsJson.isAcceptableOrUnknown(data['stats_json']!, _statsJsonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DictKanjiRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DictKanjiRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      character: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}character'],
      )!,
      onyomiJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}onyomi_json'],
      ),
      kunyomiJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kunyomi_json'],
      ),
      tags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags'],
      ),
      meaningsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meanings_json'],
      ),
      statsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stats_json'],
      ),
    );
  }

  @override
  $DictKanjiTable createAlias(String alias) {
    return $DictKanjiTable(attachedDatabase, alias);
  }
}

class DictKanjiRow extends DataClass implements Insertable<DictKanjiRow> {
  final int id;
  final String sourceId;
  final String character;
  final String? onyomiJson;
  final String? kunyomiJson;
  final String? tags;
  final String? meaningsJson;
  final String? statsJson;
  const DictKanjiRow({
    required this.id,
    required this.sourceId,
    required this.character,
    this.onyomiJson,
    this.kunyomiJson,
    this.tags,
    this.meaningsJson,
    this.statsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source_id'] = Variable<String>(sourceId);
    map['character'] = Variable<String>(character);
    if (!nullToAbsent || onyomiJson != null) {
      map['onyomi_json'] = Variable<String>(onyomiJson);
    }
    if (!nullToAbsent || kunyomiJson != null) {
      map['kunyomi_json'] = Variable<String>(kunyomiJson);
    }
    if (!nullToAbsent || tags != null) {
      map['tags'] = Variable<String>(tags);
    }
    if (!nullToAbsent || meaningsJson != null) {
      map['meanings_json'] = Variable<String>(meaningsJson);
    }
    if (!nullToAbsent || statsJson != null) {
      map['stats_json'] = Variable<String>(statsJson);
    }
    return map;
  }

  DictKanjiCompanion toCompanion(bool nullToAbsent) {
    return DictKanjiCompanion(
      id: Value(id),
      sourceId: Value(sourceId),
      character: Value(character),
      onyomiJson: onyomiJson == null && nullToAbsent
          ? const Value.absent()
          : Value(onyomiJson),
      kunyomiJson: kunyomiJson == null && nullToAbsent
          ? const Value.absent()
          : Value(kunyomiJson),
      tags: tags == null && nullToAbsent ? const Value.absent() : Value(tags),
      meaningsJson: meaningsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(meaningsJson),
      statsJson: statsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(statsJson),
    );
  }

  factory DictKanjiRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DictKanjiRow(
      id: serializer.fromJson<int>(json['id']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      character: serializer.fromJson<String>(json['character']),
      onyomiJson: serializer.fromJson<String?>(json['onyomiJson']),
      kunyomiJson: serializer.fromJson<String?>(json['kunyomiJson']),
      tags: serializer.fromJson<String?>(json['tags']),
      meaningsJson: serializer.fromJson<String?>(json['meaningsJson']),
      statsJson: serializer.fromJson<String?>(json['statsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sourceId': serializer.toJson<String>(sourceId),
      'character': serializer.toJson<String>(character),
      'onyomiJson': serializer.toJson<String?>(onyomiJson),
      'kunyomiJson': serializer.toJson<String?>(kunyomiJson),
      'tags': serializer.toJson<String?>(tags),
      'meaningsJson': serializer.toJson<String?>(meaningsJson),
      'statsJson': serializer.toJson<String?>(statsJson),
    };
  }

  DictKanjiRow copyWith({
    int? id,
    String? sourceId,
    String? character,
    Value<String?> onyomiJson = const Value.absent(),
    Value<String?> kunyomiJson = const Value.absent(),
    Value<String?> tags = const Value.absent(),
    Value<String?> meaningsJson = const Value.absent(),
    Value<String?> statsJson = const Value.absent(),
  }) => DictKanjiRow(
    id: id ?? this.id,
    sourceId: sourceId ?? this.sourceId,
    character: character ?? this.character,
    onyomiJson: onyomiJson.present ? onyomiJson.value : this.onyomiJson,
    kunyomiJson: kunyomiJson.present ? kunyomiJson.value : this.kunyomiJson,
    tags: tags.present ? tags.value : this.tags,
    meaningsJson: meaningsJson.present ? meaningsJson.value : this.meaningsJson,
    statsJson: statsJson.present ? statsJson.value : this.statsJson,
  );
  DictKanjiRow copyWithCompanion(DictKanjiCompanion data) {
    return DictKanjiRow(
      id: data.id.present ? data.id.value : this.id,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      character: data.character.present ? data.character.value : this.character,
      onyomiJson: data.onyomiJson.present
          ? data.onyomiJson.value
          : this.onyomiJson,
      kunyomiJson: data.kunyomiJson.present
          ? data.kunyomiJson.value
          : this.kunyomiJson,
      tags: data.tags.present ? data.tags.value : this.tags,
      meaningsJson: data.meaningsJson.present
          ? data.meaningsJson.value
          : this.meaningsJson,
      statsJson: data.statsJson.present ? data.statsJson.value : this.statsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DictKanjiRow(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('character: $character, ')
          ..write('onyomiJson: $onyomiJson, ')
          ..write('kunyomiJson: $kunyomiJson, ')
          ..write('tags: $tags, ')
          ..write('meaningsJson: $meaningsJson, ')
          ..write('statsJson: $statsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourceId,
    character,
    onyomiJson,
    kunyomiJson,
    tags,
    meaningsJson,
    statsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DictKanjiRow &&
          other.id == this.id &&
          other.sourceId == this.sourceId &&
          other.character == this.character &&
          other.onyomiJson == this.onyomiJson &&
          other.kunyomiJson == this.kunyomiJson &&
          other.tags == this.tags &&
          other.meaningsJson == this.meaningsJson &&
          other.statsJson == this.statsJson);
}

class DictKanjiCompanion extends UpdateCompanion<DictKanjiRow> {
  final Value<int> id;
  final Value<String> sourceId;
  final Value<String> character;
  final Value<String?> onyomiJson;
  final Value<String?> kunyomiJson;
  final Value<String?> tags;
  final Value<String?> meaningsJson;
  final Value<String?> statsJson;
  const DictKanjiCompanion({
    this.id = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.character = const Value.absent(),
    this.onyomiJson = const Value.absent(),
    this.kunyomiJson = const Value.absent(),
    this.tags = const Value.absent(),
    this.meaningsJson = const Value.absent(),
    this.statsJson = const Value.absent(),
  });
  DictKanjiCompanion.insert({
    this.id = const Value.absent(),
    required String sourceId,
    required String character,
    this.onyomiJson = const Value.absent(),
    this.kunyomiJson = const Value.absent(),
    this.tags = const Value.absent(),
    this.meaningsJson = const Value.absent(),
    this.statsJson = const Value.absent(),
  }) : sourceId = Value(sourceId),
       character = Value(character);
  static Insertable<DictKanjiRow> custom({
    Expression<int>? id,
    Expression<String>? sourceId,
    Expression<String>? character,
    Expression<String>? onyomiJson,
    Expression<String>? kunyomiJson,
    Expression<String>? tags,
    Expression<String>? meaningsJson,
    Expression<String>? statsJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceId != null) 'source_id': sourceId,
      if (character != null) 'character': character,
      if (onyomiJson != null) 'onyomi_json': onyomiJson,
      if (kunyomiJson != null) 'kunyomi_json': kunyomiJson,
      if (tags != null) 'tags': tags,
      if (meaningsJson != null) 'meanings_json': meaningsJson,
      if (statsJson != null) 'stats_json': statsJson,
    });
  }

  DictKanjiCompanion copyWith({
    Value<int>? id,
    Value<String>? sourceId,
    Value<String>? character,
    Value<String?>? onyomiJson,
    Value<String?>? kunyomiJson,
    Value<String?>? tags,
    Value<String?>? meaningsJson,
    Value<String?>? statsJson,
  }) {
    return DictKanjiCompanion(
      id: id ?? this.id,
      sourceId: sourceId ?? this.sourceId,
      character: character ?? this.character,
      onyomiJson: onyomiJson ?? this.onyomiJson,
      kunyomiJson: kunyomiJson ?? this.kunyomiJson,
      tags: tags ?? this.tags,
      meaningsJson: meaningsJson ?? this.meaningsJson,
      statsJson: statsJson ?? this.statsJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (character.present) {
      map['character'] = Variable<String>(character.value);
    }
    if (onyomiJson.present) {
      map['onyomi_json'] = Variable<String>(onyomiJson.value);
    }
    if (kunyomiJson.present) {
      map['kunyomi_json'] = Variable<String>(kunyomiJson.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (meaningsJson.present) {
      map['meanings_json'] = Variable<String>(meaningsJson.value);
    }
    if (statsJson.present) {
      map['stats_json'] = Variable<String>(statsJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DictKanjiCompanion(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('character: $character, ')
          ..write('onyomiJson: $onyomiJson, ')
          ..write('kunyomiJson: $kunyomiJson, ')
          ..write('tags: $tags, ')
          ..write('meaningsJson: $meaningsJson, ')
          ..write('statsJson: $statsJson')
          ..write(')'))
        .toString();
  }
}

class $KnownWordsTable extends KnownWords
    with TableInfo<$KnownWordsTable, KnownWordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KnownWordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expressionMeta = const VerificationMeta(
    'expression',
  );
  @override
  late final GeneratedColumn<String> expression = GeneratedColumn<String>(
    'expression',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readingMeta = const VerificationMeta(
    'reading',
  );
  @override
  late final GeneratedColumn<String> reading = GeneratedColumn<String>(
    'reading',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    expression,
    reading,
    source,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'known_words';
  @override
  VerificationContext validateIntegrity(
    Insertable<KnownWordRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('expression')) {
      context.handle(
        _expressionMeta,
        expression.isAcceptableOrUnknown(data['expression']!, _expressionMeta),
      );
    } else if (isInserting) {
      context.missing(_expressionMeta);
    }
    if (data.containsKey('reading')) {
      context.handle(
        _readingMeta,
        reading.isAcceptableOrUnknown(data['reading']!, _readingMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KnownWordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KnownWordRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      expression: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expression'],
      )!,
      reading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $KnownWordsTable createAlias(String alias) {
    return $KnownWordsTable(attachedDatabase, alias);
  }
}

class KnownWordRow extends DataClass implements Insertable<KnownWordRow> {
  final String id;
  final String expression;
  final String? reading;
  final String source;
  final int createdAt;
  const KnownWordRow({
    required this.id,
    required this.expression,
    this.reading,
    required this.source,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['expression'] = Variable<String>(expression);
    if (!nullToAbsent || reading != null) {
      map['reading'] = Variable<String>(reading);
    }
    map['source'] = Variable<String>(source);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  KnownWordsCompanion toCompanion(bool nullToAbsent) {
    return KnownWordsCompanion(
      id: Value(id),
      expression: Value(expression),
      reading: reading == null && nullToAbsent
          ? const Value.absent()
          : Value(reading),
      source: Value(source),
      createdAt: Value(createdAt),
    );
  }

  factory KnownWordRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KnownWordRow(
      id: serializer.fromJson<String>(json['id']),
      expression: serializer.fromJson<String>(json['expression']),
      reading: serializer.fromJson<String?>(json['reading']),
      source: serializer.fromJson<String>(json['source']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'expression': serializer.toJson<String>(expression),
      'reading': serializer.toJson<String?>(reading),
      'source': serializer.toJson<String>(source),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  KnownWordRow copyWith({
    String? id,
    String? expression,
    Value<String?> reading = const Value.absent(),
    String? source,
    int? createdAt,
  }) => KnownWordRow(
    id: id ?? this.id,
    expression: expression ?? this.expression,
    reading: reading.present ? reading.value : this.reading,
    source: source ?? this.source,
    createdAt: createdAt ?? this.createdAt,
  );
  KnownWordRow copyWithCompanion(KnownWordsCompanion data) {
    return KnownWordRow(
      id: data.id.present ? data.id.value : this.id,
      expression: data.expression.present
          ? data.expression.value
          : this.expression,
      reading: data.reading.present ? data.reading.value : this.reading,
      source: data.source.present ? data.source.value : this.source,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KnownWordRow(')
          ..write('id: $id, ')
          ..write('expression: $expression, ')
          ..write('reading: $reading, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, expression, reading, source, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KnownWordRow &&
          other.id == this.id &&
          other.expression == this.expression &&
          other.reading == this.reading &&
          other.source == this.source &&
          other.createdAt == this.createdAt);
}

class KnownWordsCompanion extends UpdateCompanion<KnownWordRow> {
  final Value<String> id;
  final Value<String> expression;
  final Value<String?> reading;
  final Value<String> source;
  final Value<int> createdAt;
  final Value<int> rowid;
  const KnownWordsCompanion({
    this.id = const Value.absent(),
    this.expression = const Value.absent(),
    this.reading = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KnownWordsCompanion.insert({
    required String id,
    required String expression,
    this.reading = const Value.absent(),
    this.source = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       expression = Value(expression),
       createdAt = Value(createdAt);
  static Insertable<KnownWordRow> custom({
    Expression<String>? id,
    Expression<String>? expression,
    Expression<String>? reading,
    Expression<String>? source,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (expression != null) 'expression': expression,
      if (reading != null) 'reading': reading,
      if (source != null) 'source': source,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KnownWordsCompanion copyWith({
    Value<String>? id,
    Value<String>? expression,
    Value<String?>? reading,
    Value<String>? source,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return KnownWordsCompanion(
      id: id ?? this.id,
      expression: expression ?? this.expression,
      reading: reading ?? this.reading,
      source: source ?? this.source,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (expression.present) {
      map['expression'] = Variable<String>(expression.value);
    }
    if (reading.present) {
      map['reading'] = Variable<String>(reading.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KnownWordsCompanion(')
          ..write('id: $id, ')
          ..write('expression: $expression, ')
          ..write('reading: $reading, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DeckOptionsTable extends DeckOptions
    with TableInfo<$DeckOptionsTable, DeckOptionsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeckOptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _newPerDayMeta = const VerificationMeta(
    'newPerDay',
  );
  @override
  late final GeneratedColumn<int> newPerDay = GeneratedColumn<int>(
    'new_per_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(20),
  );
  static const VerificationMeta _reviewsPerDayMeta = const VerificationMeta(
    'reviewsPerDay',
  );
  @override
  late final GeneratedColumn<int> reviewsPerDay = GeneratedColumn<int>(
    'reviews_per_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(200),
  );
  static const VerificationMeta _learningStepsMeta = const VerificationMeta(
    'learningSteps',
  );
  @override
  late final GeneratedColumn<String> learningSteps = GeneratedColumn<String>(
    'learning_steps',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('1m,10m'),
  );
  static const VerificationMeta _relearningStepsMeta = const VerificationMeta(
    'relearningSteps',
  );
  @override
  late final GeneratedColumn<String> relearningSteps = GeneratedColumn<String>(
    'relearning_steps',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('10m'),
  );
  static const VerificationMeta _desiredRetentionMeta = const VerificationMeta(
    'desiredRetention',
  );
  @override
  late final GeneratedColumn<double> desiredRetention = GeneratedColumn<double>(
    'desired_retention',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.90),
  );
  static const VerificationMeta _maximumIntervalDaysMeta =
      const VerificationMeta('maximumIntervalDays');
  @override
  late final GeneratedColumn<int> maximumIntervalDays = GeneratedColumn<int>(
    'maximum_interval_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(36500),
  );
  static const VerificationMeta _fsrsParamsJsonMeta = const VerificationMeta(
    'fsrsParamsJson',
  );
  @override
  late final GeneratedColumn<String> fsrsParamsJson = GeneratedColumn<String>(
    'fsrs_params_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _leechThresholdMeta = const VerificationMeta(
    'leechThreshold',
  );
  @override
  late final GeneratedColumn<int> leechThreshold = GeneratedColumn<int>(
    'leech_threshold',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(8),
  );
  static const VerificationMeta _burySiblingsMeta = const VerificationMeta(
    'burySiblings',
  );
  @override
  late final GeneratedColumn<bool> burySiblings = GeneratedColumn<bool>(
    'bury_siblings',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("bury_siblings" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _newOrderMeta = const VerificationMeta(
    'newOrder',
  );
  @override
  late final GeneratedColumn<String> newOrder = GeneratedColumn<String>(
    'new_order',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('source'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    newPerDay,
    reviewsPerDay,
    learningSteps,
    relearningSteps,
    desiredRetention,
    maximumIntervalDays,
    fsrsParamsJson,
    leechThreshold,
    burySiblings,
    newOrder,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deck_options';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeckOptionsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('new_per_day')) {
      context.handle(
        _newPerDayMeta,
        newPerDay.isAcceptableOrUnknown(data['new_per_day']!, _newPerDayMeta),
      );
    }
    if (data.containsKey('reviews_per_day')) {
      context.handle(
        _reviewsPerDayMeta,
        reviewsPerDay.isAcceptableOrUnknown(
          data['reviews_per_day']!,
          _reviewsPerDayMeta,
        ),
      );
    }
    if (data.containsKey('learning_steps')) {
      context.handle(
        _learningStepsMeta,
        learningSteps.isAcceptableOrUnknown(
          data['learning_steps']!,
          _learningStepsMeta,
        ),
      );
    }
    if (data.containsKey('relearning_steps')) {
      context.handle(
        _relearningStepsMeta,
        relearningSteps.isAcceptableOrUnknown(
          data['relearning_steps']!,
          _relearningStepsMeta,
        ),
      );
    }
    if (data.containsKey('desired_retention')) {
      context.handle(
        _desiredRetentionMeta,
        desiredRetention.isAcceptableOrUnknown(
          data['desired_retention']!,
          _desiredRetentionMeta,
        ),
      );
    }
    if (data.containsKey('maximum_interval_days')) {
      context.handle(
        _maximumIntervalDaysMeta,
        maximumIntervalDays.isAcceptableOrUnknown(
          data['maximum_interval_days']!,
          _maximumIntervalDaysMeta,
        ),
      );
    }
    if (data.containsKey('fsrs_params_json')) {
      context.handle(
        _fsrsParamsJsonMeta,
        fsrsParamsJson.isAcceptableOrUnknown(
          data['fsrs_params_json']!,
          _fsrsParamsJsonMeta,
        ),
      );
    }
    if (data.containsKey('leech_threshold')) {
      context.handle(
        _leechThresholdMeta,
        leechThreshold.isAcceptableOrUnknown(
          data['leech_threshold']!,
          _leechThresholdMeta,
        ),
      );
    }
    if (data.containsKey('bury_siblings')) {
      context.handle(
        _burySiblingsMeta,
        burySiblings.isAcceptableOrUnknown(
          data['bury_siblings']!,
          _burySiblingsMeta,
        ),
      );
    }
    if (data.containsKey('new_order')) {
      context.handle(
        _newOrderMeta,
        newOrder.isAcceptableOrUnknown(data['new_order']!, _newOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeckOptionsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeckOptionsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      newPerDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}new_per_day'],
      )!,
      reviewsPerDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reviews_per_day'],
      )!,
      learningSteps: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}learning_steps'],
      )!,
      relearningSteps: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relearning_steps'],
      )!,
      desiredRetention: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}desired_retention'],
      )!,
      maximumIntervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}maximum_interval_days'],
      )!,
      fsrsParamsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fsrs_params_json'],
      ),
      leechThreshold: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}leech_threshold'],
      )!,
      burySiblings: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}bury_siblings'],
      )!,
      newOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}new_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DeckOptionsTable createAlias(String alias) {
    return $DeckOptionsTable(attachedDatabase, alias);
  }
}

class DeckOptionsRow extends DataClass implements Insertable<DeckOptionsRow> {
  final String id;
  final String name;
  final int newPerDay;
  final int reviewsPerDay;
  final String learningSteps;
  final String relearningSteps;
  final double desiredRetention;
  final int maximumIntervalDays;
  final String? fsrsParamsJson;
  final int leechThreshold;
  final bool burySiblings;
  final String newOrder;
  final int createdAt;
  final int updatedAt;
  const DeckOptionsRow({
    required this.id,
    required this.name,
    required this.newPerDay,
    required this.reviewsPerDay,
    required this.learningSteps,
    required this.relearningSteps,
    required this.desiredRetention,
    required this.maximumIntervalDays,
    this.fsrsParamsJson,
    required this.leechThreshold,
    required this.burySiblings,
    required this.newOrder,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['new_per_day'] = Variable<int>(newPerDay);
    map['reviews_per_day'] = Variable<int>(reviewsPerDay);
    map['learning_steps'] = Variable<String>(learningSteps);
    map['relearning_steps'] = Variable<String>(relearningSteps);
    map['desired_retention'] = Variable<double>(desiredRetention);
    map['maximum_interval_days'] = Variable<int>(maximumIntervalDays);
    if (!nullToAbsent || fsrsParamsJson != null) {
      map['fsrs_params_json'] = Variable<String>(fsrsParamsJson);
    }
    map['leech_threshold'] = Variable<int>(leechThreshold);
    map['bury_siblings'] = Variable<bool>(burySiblings);
    map['new_order'] = Variable<String>(newOrder);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  DeckOptionsCompanion toCompanion(bool nullToAbsent) {
    return DeckOptionsCompanion(
      id: Value(id),
      name: Value(name),
      newPerDay: Value(newPerDay),
      reviewsPerDay: Value(reviewsPerDay),
      learningSteps: Value(learningSteps),
      relearningSteps: Value(relearningSteps),
      desiredRetention: Value(desiredRetention),
      maximumIntervalDays: Value(maximumIntervalDays),
      fsrsParamsJson: fsrsParamsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(fsrsParamsJson),
      leechThreshold: Value(leechThreshold),
      burySiblings: Value(burySiblings),
      newOrder: Value(newOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory DeckOptionsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeckOptionsRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      newPerDay: serializer.fromJson<int>(json['newPerDay']),
      reviewsPerDay: serializer.fromJson<int>(json['reviewsPerDay']),
      learningSteps: serializer.fromJson<String>(json['learningSteps']),
      relearningSteps: serializer.fromJson<String>(json['relearningSteps']),
      desiredRetention: serializer.fromJson<double>(json['desiredRetention']),
      maximumIntervalDays: serializer.fromJson<int>(
        json['maximumIntervalDays'],
      ),
      fsrsParamsJson: serializer.fromJson<String?>(json['fsrsParamsJson']),
      leechThreshold: serializer.fromJson<int>(json['leechThreshold']),
      burySiblings: serializer.fromJson<bool>(json['burySiblings']),
      newOrder: serializer.fromJson<String>(json['newOrder']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'newPerDay': serializer.toJson<int>(newPerDay),
      'reviewsPerDay': serializer.toJson<int>(reviewsPerDay),
      'learningSteps': serializer.toJson<String>(learningSteps),
      'relearningSteps': serializer.toJson<String>(relearningSteps),
      'desiredRetention': serializer.toJson<double>(desiredRetention),
      'maximumIntervalDays': serializer.toJson<int>(maximumIntervalDays),
      'fsrsParamsJson': serializer.toJson<String?>(fsrsParamsJson),
      'leechThreshold': serializer.toJson<int>(leechThreshold),
      'burySiblings': serializer.toJson<bool>(burySiblings),
      'newOrder': serializer.toJson<String>(newOrder),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  DeckOptionsRow copyWith({
    String? id,
    String? name,
    int? newPerDay,
    int? reviewsPerDay,
    String? learningSteps,
    String? relearningSteps,
    double? desiredRetention,
    int? maximumIntervalDays,
    Value<String?> fsrsParamsJson = const Value.absent(),
    int? leechThreshold,
    bool? burySiblings,
    String? newOrder,
    int? createdAt,
    int? updatedAt,
  }) => DeckOptionsRow(
    id: id ?? this.id,
    name: name ?? this.name,
    newPerDay: newPerDay ?? this.newPerDay,
    reviewsPerDay: reviewsPerDay ?? this.reviewsPerDay,
    learningSteps: learningSteps ?? this.learningSteps,
    relearningSteps: relearningSteps ?? this.relearningSteps,
    desiredRetention: desiredRetention ?? this.desiredRetention,
    maximumIntervalDays: maximumIntervalDays ?? this.maximumIntervalDays,
    fsrsParamsJson: fsrsParamsJson.present
        ? fsrsParamsJson.value
        : this.fsrsParamsJson,
    leechThreshold: leechThreshold ?? this.leechThreshold,
    burySiblings: burySiblings ?? this.burySiblings,
    newOrder: newOrder ?? this.newOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DeckOptionsRow copyWithCompanion(DeckOptionsCompanion data) {
    return DeckOptionsRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      newPerDay: data.newPerDay.present ? data.newPerDay.value : this.newPerDay,
      reviewsPerDay: data.reviewsPerDay.present
          ? data.reviewsPerDay.value
          : this.reviewsPerDay,
      learningSteps: data.learningSteps.present
          ? data.learningSteps.value
          : this.learningSteps,
      relearningSteps: data.relearningSteps.present
          ? data.relearningSteps.value
          : this.relearningSteps,
      desiredRetention: data.desiredRetention.present
          ? data.desiredRetention.value
          : this.desiredRetention,
      maximumIntervalDays: data.maximumIntervalDays.present
          ? data.maximumIntervalDays.value
          : this.maximumIntervalDays,
      fsrsParamsJson: data.fsrsParamsJson.present
          ? data.fsrsParamsJson.value
          : this.fsrsParamsJson,
      leechThreshold: data.leechThreshold.present
          ? data.leechThreshold.value
          : this.leechThreshold,
      burySiblings: data.burySiblings.present
          ? data.burySiblings.value
          : this.burySiblings,
      newOrder: data.newOrder.present ? data.newOrder.value : this.newOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeckOptionsRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('newPerDay: $newPerDay, ')
          ..write('reviewsPerDay: $reviewsPerDay, ')
          ..write('learningSteps: $learningSteps, ')
          ..write('relearningSteps: $relearningSteps, ')
          ..write('desiredRetention: $desiredRetention, ')
          ..write('maximumIntervalDays: $maximumIntervalDays, ')
          ..write('fsrsParamsJson: $fsrsParamsJson, ')
          ..write('leechThreshold: $leechThreshold, ')
          ..write('burySiblings: $burySiblings, ')
          ..write('newOrder: $newOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    newPerDay,
    reviewsPerDay,
    learningSteps,
    relearningSteps,
    desiredRetention,
    maximumIntervalDays,
    fsrsParamsJson,
    leechThreshold,
    burySiblings,
    newOrder,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeckOptionsRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.newPerDay == this.newPerDay &&
          other.reviewsPerDay == this.reviewsPerDay &&
          other.learningSteps == this.learningSteps &&
          other.relearningSteps == this.relearningSteps &&
          other.desiredRetention == this.desiredRetention &&
          other.maximumIntervalDays == this.maximumIntervalDays &&
          other.fsrsParamsJson == this.fsrsParamsJson &&
          other.leechThreshold == this.leechThreshold &&
          other.burySiblings == this.burySiblings &&
          other.newOrder == this.newOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class DeckOptionsCompanion extends UpdateCompanion<DeckOptionsRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> newPerDay;
  final Value<int> reviewsPerDay;
  final Value<String> learningSteps;
  final Value<String> relearningSteps;
  final Value<double> desiredRetention;
  final Value<int> maximumIntervalDays;
  final Value<String?> fsrsParamsJson;
  final Value<int> leechThreshold;
  final Value<bool> burySiblings;
  final Value<String> newOrder;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const DeckOptionsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.newPerDay = const Value.absent(),
    this.reviewsPerDay = const Value.absent(),
    this.learningSteps = const Value.absent(),
    this.relearningSteps = const Value.absent(),
    this.desiredRetention = const Value.absent(),
    this.maximumIntervalDays = const Value.absent(),
    this.fsrsParamsJson = const Value.absent(),
    this.leechThreshold = const Value.absent(),
    this.burySiblings = const Value.absent(),
    this.newOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeckOptionsCompanion.insert({
    required String id,
    required String name,
    this.newPerDay = const Value.absent(),
    this.reviewsPerDay = const Value.absent(),
    this.learningSteps = const Value.absent(),
    this.relearningSteps = const Value.absent(),
    this.desiredRetention = const Value.absent(),
    this.maximumIntervalDays = const Value.absent(),
    this.fsrsParamsJson = const Value.absent(),
    this.leechThreshold = const Value.absent(),
    this.burySiblings = const Value.absent(),
    this.newOrder = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<DeckOptionsRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? newPerDay,
    Expression<int>? reviewsPerDay,
    Expression<String>? learningSteps,
    Expression<String>? relearningSteps,
    Expression<double>? desiredRetention,
    Expression<int>? maximumIntervalDays,
    Expression<String>? fsrsParamsJson,
    Expression<int>? leechThreshold,
    Expression<bool>? burySiblings,
    Expression<String>? newOrder,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (newPerDay != null) 'new_per_day': newPerDay,
      if (reviewsPerDay != null) 'reviews_per_day': reviewsPerDay,
      if (learningSteps != null) 'learning_steps': learningSteps,
      if (relearningSteps != null) 'relearning_steps': relearningSteps,
      if (desiredRetention != null) 'desired_retention': desiredRetention,
      if (maximumIntervalDays != null)
        'maximum_interval_days': maximumIntervalDays,
      if (fsrsParamsJson != null) 'fsrs_params_json': fsrsParamsJson,
      if (leechThreshold != null) 'leech_threshold': leechThreshold,
      if (burySiblings != null) 'bury_siblings': burySiblings,
      if (newOrder != null) 'new_order': newOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeckOptionsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? newPerDay,
    Value<int>? reviewsPerDay,
    Value<String>? learningSteps,
    Value<String>? relearningSteps,
    Value<double>? desiredRetention,
    Value<int>? maximumIntervalDays,
    Value<String?>? fsrsParamsJson,
    Value<int>? leechThreshold,
    Value<bool>? burySiblings,
    Value<String>? newOrder,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return DeckOptionsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      newPerDay: newPerDay ?? this.newPerDay,
      reviewsPerDay: reviewsPerDay ?? this.reviewsPerDay,
      learningSteps: learningSteps ?? this.learningSteps,
      relearningSteps: relearningSteps ?? this.relearningSteps,
      desiredRetention: desiredRetention ?? this.desiredRetention,
      maximumIntervalDays: maximumIntervalDays ?? this.maximumIntervalDays,
      fsrsParamsJson: fsrsParamsJson ?? this.fsrsParamsJson,
      leechThreshold: leechThreshold ?? this.leechThreshold,
      burySiblings: burySiblings ?? this.burySiblings,
      newOrder: newOrder ?? this.newOrder,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (newPerDay.present) {
      map['new_per_day'] = Variable<int>(newPerDay.value);
    }
    if (reviewsPerDay.present) {
      map['reviews_per_day'] = Variable<int>(reviewsPerDay.value);
    }
    if (learningSteps.present) {
      map['learning_steps'] = Variable<String>(learningSteps.value);
    }
    if (relearningSteps.present) {
      map['relearning_steps'] = Variable<String>(relearningSteps.value);
    }
    if (desiredRetention.present) {
      map['desired_retention'] = Variable<double>(desiredRetention.value);
    }
    if (maximumIntervalDays.present) {
      map['maximum_interval_days'] = Variable<int>(maximumIntervalDays.value);
    }
    if (fsrsParamsJson.present) {
      map['fsrs_params_json'] = Variable<String>(fsrsParamsJson.value);
    }
    if (leechThreshold.present) {
      map['leech_threshold'] = Variable<int>(leechThreshold.value);
    }
    if (burySiblings.present) {
      map['bury_siblings'] = Variable<bool>(burySiblings.value);
    }
    if (newOrder.present) {
      map['new_order'] = Variable<String>(newOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeckOptionsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('newPerDay: $newPerDay, ')
          ..write('reviewsPerDay: $reviewsPerDay, ')
          ..write('learningSteps: $learningSteps, ')
          ..write('relearningSteps: $relearningSteps, ')
          ..write('desiredRetention: $desiredRetention, ')
          ..write('maximumIntervalDays: $maximumIntervalDays, ')
          ..write('fsrsParamsJson: $fsrsParamsJson, ')
          ..write('leechThreshold: $leechThreshold, ')
          ..write('burySiblings: $burySiblings, ')
          ..write('newOrder: $newOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DecksTable extends Decks with TableInfo<$DecksTable, DeckRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DecksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES decks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _optionsIdMeta = const VerificationMeta(
    'optionsId',
  );
  @override
  late final GeneratedColumn<String> optionsId = GeneratedColumn<String>(
    'options_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES deck_options (id)',
    ),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _backgroundPathMeta = const VerificationMeta(
    'backgroundPath',
  );
  @override
  late final GeneratedColumn<String> backgroundPath = GeneratedColumn<String>(
    'background_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    parentId,
    name,
    path,
    optionsId,
    sortOrder,
    backgroundPath,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'decks';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeckRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('options_id')) {
      context.handle(
        _optionsIdMeta,
        optionsId.isAcceptableOrUnknown(data['options_id']!, _optionsIdMeta),
      );
    } else if (isInserting) {
      context.missing(_optionsIdMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('background_path')) {
      context.handle(
        _backgroundPathMeta,
        backgroundPath.isAcceptableOrUnknown(
          data['background_path']!,
          _backgroundPathMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeckRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeckRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      optionsId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}options_id'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      backgroundPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}background_path'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DecksTable createAlias(String alias) {
    return $DecksTable(attachedDatabase, alias);
  }
}

class DeckRow extends DataClass implements Insertable<DeckRow> {
  final String id;
  final String? parentId;
  final String name;
  final String path;
  final String optionsId;
  final int sortOrder;
  final String? backgroundPath;
  final int createdAt;
  final int updatedAt;
  const DeckRow({
    required this.id,
    this.parentId,
    required this.name,
    required this.path,
    required this.optionsId,
    required this.sortOrder,
    this.backgroundPath,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    map['name'] = Variable<String>(name);
    map['path'] = Variable<String>(path);
    map['options_id'] = Variable<String>(optionsId);
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || backgroundPath != null) {
      map['background_path'] = Variable<String>(backgroundPath);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  DecksCompanion toCompanion(bool nullToAbsent) {
    return DecksCompanion(
      id: Value(id),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      name: Value(name),
      path: Value(path),
      optionsId: Value(optionsId),
      sortOrder: Value(sortOrder),
      backgroundPath: backgroundPath == null && nullToAbsent
          ? const Value.absent()
          : Value(backgroundPath),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory DeckRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeckRow(
      id: serializer.fromJson<String>(json['id']),
      parentId: serializer.fromJson<String?>(json['parentId']),
      name: serializer.fromJson<String>(json['name']),
      path: serializer.fromJson<String>(json['path']),
      optionsId: serializer.fromJson<String>(json['optionsId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      backgroundPath: serializer.fromJson<String?>(json['backgroundPath']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'parentId': serializer.toJson<String?>(parentId),
      'name': serializer.toJson<String>(name),
      'path': serializer.toJson<String>(path),
      'optionsId': serializer.toJson<String>(optionsId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'backgroundPath': serializer.toJson<String?>(backgroundPath),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  DeckRow copyWith({
    String? id,
    Value<String?> parentId = const Value.absent(),
    String? name,
    String? path,
    String? optionsId,
    int? sortOrder,
    Value<String?> backgroundPath = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => DeckRow(
    id: id ?? this.id,
    parentId: parentId.present ? parentId.value : this.parentId,
    name: name ?? this.name,
    path: path ?? this.path,
    optionsId: optionsId ?? this.optionsId,
    sortOrder: sortOrder ?? this.sortOrder,
    backgroundPath: backgroundPath.present
        ? backgroundPath.value
        : this.backgroundPath,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DeckRow copyWithCompanion(DecksCompanion data) {
    return DeckRow(
      id: data.id.present ? data.id.value : this.id,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      name: data.name.present ? data.name.value : this.name,
      path: data.path.present ? data.path.value : this.path,
      optionsId: data.optionsId.present ? data.optionsId.value : this.optionsId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      backgroundPath: data.backgroundPath.present
          ? data.backgroundPath.value
          : this.backgroundPath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeckRow(')
          ..write('id: $id, ')
          ..write('parentId: $parentId, ')
          ..write('name: $name, ')
          ..write('path: $path, ')
          ..write('optionsId: $optionsId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('backgroundPath: $backgroundPath, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    parentId,
    name,
    path,
    optionsId,
    sortOrder,
    backgroundPath,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeckRow &&
          other.id == this.id &&
          other.parentId == this.parentId &&
          other.name == this.name &&
          other.path == this.path &&
          other.optionsId == this.optionsId &&
          other.sortOrder == this.sortOrder &&
          other.backgroundPath == this.backgroundPath &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class DecksCompanion extends UpdateCompanion<DeckRow> {
  final Value<String> id;
  final Value<String?> parentId;
  final Value<String> name;
  final Value<String> path;
  final Value<String> optionsId;
  final Value<int> sortOrder;
  final Value<String?> backgroundPath;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const DecksCompanion({
    this.id = const Value.absent(),
    this.parentId = const Value.absent(),
    this.name = const Value.absent(),
    this.path = const Value.absent(),
    this.optionsId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.backgroundPath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DecksCompanion.insert({
    required String id,
    this.parentId = const Value.absent(),
    required String name,
    required String path,
    required String optionsId,
    this.sortOrder = const Value.absent(),
    this.backgroundPath = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       path = Value(path),
       optionsId = Value(optionsId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<DeckRow> custom({
    Expression<String>? id,
    Expression<String>? parentId,
    Expression<String>? name,
    Expression<String>? path,
    Expression<String>? optionsId,
    Expression<int>? sortOrder,
    Expression<String>? backgroundPath,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (parentId != null) 'parent_id': parentId,
      if (name != null) 'name': name,
      if (path != null) 'path': path,
      if (optionsId != null) 'options_id': optionsId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (backgroundPath != null) 'background_path': backgroundPath,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DecksCompanion copyWith({
    Value<String>? id,
    Value<String?>? parentId,
    Value<String>? name,
    Value<String>? path,
    Value<String>? optionsId,
    Value<int>? sortOrder,
    Value<String?>? backgroundPath,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return DecksCompanion(
      id: id ?? this.id,
      parentId: parentId ?? this.parentId,
      name: name ?? this.name,
      path: path ?? this.path,
      optionsId: optionsId ?? this.optionsId,
      sortOrder: sortOrder ?? this.sortOrder,
      backgroundPath: backgroundPath ?? this.backgroundPath,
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
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (optionsId.present) {
      map['options_id'] = Variable<String>(optionsId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (backgroundPath.present) {
      map['background_path'] = Variable<String>(backgroundPath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DecksCompanion(')
          ..write('id: $id, ')
          ..write('parentId: $parentId, ')
          ..write('name: $name, ')
          ..write('path: $path, ')
          ..write('optionsId: $optionsId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('backgroundPath: $backgroundPath, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TagsTable extends Tags with TableInfo<$TagsTable, TagRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<TagRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TagRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TagRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TagsTable createAlias(String alias) {
    return $TagsTable(attachedDatabase, alias);
  }
}

class TagRow extends DataClass implements Insertable<TagRow> {
  final String id;
  final String name;
  final int createdAt;
  const TagRow({required this.id, required this.name, required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  TagsCompanion toCompanion(bool nullToAbsent) {
    return TagsCompanion(
      id: Value(id),
      name: Value(name),
      createdAt: Value(createdAt),
    );
  }

  factory TagRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TagRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  TagRow copyWith({String? id, String? name, int? createdAt}) => TagRow(
    id: id ?? this.id,
    name: name ?? this.name,
    createdAt: createdAt ?? this.createdAt,
  );
  TagRow copyWithCompanion(TagsCompanion data) {
    return TagRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TagRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TagRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.createdAt == this.createdAt);
}

class TagsCompanion extends UpdateCompanion<TagRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> createdAt;
  final Value<int> rowid;
  const TagsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TagsCompanion.insert({
    required String id,
    required String name,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<TagRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TagsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return TagsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotesTable extends Notes with TableInfo<$NotesTable, NoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deckIdMeta = const VerificationMeta('deckId');
  @override
  late final GeneratedColumn<String> deckId = GeneratedColumn<String>(
    'deck_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES decks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _expressionMeta = const VerificationMeta(
    'expression',
  );
  @override
  late final GeneratedColumn<String> expression = GeneratedColumn<String>(
    'expression',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readingMeta = const VerificationMeta(
    'reading',
  );
  @override
  late final GeneratedColumn<String> reading = GeneratedColumn<String>(
    'reading',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sentenceMeta = const VerificationMeta(
    'sentence',
  );
  @override
  late final GeneratedColumn<String> sentence = GeneratedColumn<String>(
    'sentence',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sentenceFuriganaJsonMeta =
      const VerificationMeta('sentenceFuriganaJson');
  @override
  late final GeneratedColumn<String> sentenceFuriganaJson =
      GeneratedColumn<String>(
        'sentence_furigana_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _translationMeta = const VerificationMeta(
    'translation',
  );
  @override
  late final GeneratedColumn<String> translation = GeneratedColumn<String>(
    'translation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _definitionJsonMeta = const VerificationMeta(
    'definitionJson',
  );
  @override
  late final GeneratedColumn<String> definitionJson = GeneratedColumn<String>(
    'definition_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cardConfigJsonMeta = const VerificationMeta(
    'cardConfigJson',
  );
  @override
  late final GeneratedColumn<String> cardConfigJson = GeneratedColumn<String>(
    'card_config_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _sourceShowIdMeta = const VerificationMeta(
    'sourceShowId',
  );
  @override
  late final GeneratedColumn<String> sourceShowId = GeneratedColumn<String>(
    'source_show_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES library_shows (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _sourceEpisodeIdMeta = const VerificationMeta(
    'sourceEpisodeId',
  );
  @override
  late final GeneratedColumn<String> sourceEpisodeId = GeneratedColumn<String>(
    'source_episode_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES library_episodes (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _sourceTimestampMsMeta = const VerificationMeta(
    'sourceTimestampMs',
  );
  @override
  late final GeneratedColumn<int> sourceTimestampMs = GeneratedColumn<int>(
    'source_timestamp_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceTitleMeta = const VerificationMeta(
    'sourceTitle',
  );
  @override
  late final GeneratedColumn<String> sourceTitle = GeneratedColumn<String>(
    'source_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceEpisodeLabelMeta =
      const VerificationMeta('sourceEpisodeLabel');
  @override
  late final GeneratedColumn<String> sourceEpisodeLabel =
      GeneratedColumn<String>(
        'source_episode_label',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _guidMeta = const VerificationMeta('guid');
  @override
  late final GeneratedColumn<String> guid = GeneratedColumn<String>(
    'guid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deckId,
    expression,
    reading,
    sentence,
    sentenceFuriganaJson,
    translation,
    definitionJson,
    notes,
    cardConfigJson,
    sourceShowId,
    sourceEpisodeId,
    sourceTimestampMs,
    sourceTitle,
    sourceEpisodeLabel,
    guid,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deck_id')) {
      context.handle(
        _deckIdMeta,
        deckId.isAcceptableOrUnknown(data['deck_id']!, _deckIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deckIdMeta);
    }
    if (data.containsKey('expression')) {
      context.handle(
        _expressionMeta,
        expression.isAcceptableOrUnknown(data['expression']!, _expressionMeta),
      );
    } else if (isInserting) {
      context.missing(_expressionMeta);
    }
    if (data.containsKey('reading')) {
      context.handle(
        _readingMeta,
        reading.isAcceptableOrUnknown(data['reading']!, _readingMeta),
      );
    }
    if (data.containsKey('sentence')) {
      context.handle(
        _sentenceMeta,
        sentence.isAcceptableOrUnknown(data['sentence']!, _sentenceMeta),
      );
    } else if (isInserting) {
      context.missing(_sentenceMeta);
    }
    if (data.containsKey('sentence_furigana_json')) {
      context.handle(
        _sentenceFuriganaJsonMeta,
        sentenceFuriganaJson.isAcceptableOrUnknown(
          data['sentence_furigana_json']!,
          _sentenceFuriganaJsonMeta,
        ),
      );
    }
    if (data.containsKey('translation')) {
      context.handle(
        _translationMeta,
        translation.isAcceptableOrUnknown(
          data['translation']!,
          _translationMeta,
        ),
      );
    }
    if (data.containsKey('definition_json')) {
      context.handle(
        _definitionJsonMeta,
        definitionJson.isAcceptableOrUnknown(
          data['definition_json']!,
          _definitionJsonMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('card_config_json')) {
      context.handle(
        _cardConfigJsonMeta,
        cardConfigJson.isAcceptableOrUnknown(
          data['card_config_json']!,
          _cardConfigJsonMeta,
        ),
      );
    }
    if (data.containsKey('source_show_id')) {
      context.handle(
        _sourceShowIdMeta,
        sourceShowId.isAcceptableOrUnknown(
          data['source_show_id']!,
          _sourceShowIdMeta,
        ),
      );
    }
    if (data.containsKey('source_episode_id')) {
      context.handle(
        _sourceEpisodeIdMeta,
        sourceEpisodeId.isAcceptableOrUnknown(
          data['source_episode_id']!,
          _sourceEpisodeIdMeta,
        ),
      );
    }
    if (data.containsKey('source_timestamp_ms')) {
      context.handle(
        _sourceTimestampMsMeta,
        sourceTimestampMs.isAcceptableOrUnknown(
          data['source_timestamp_ms']!,
          _sourceTimestampMsMeta,
        ),
      );
    }
    if (data.containsKey('source_title')) {
      context.handle(
        _sourceTitleMeta,
        sourceTitle.isAcceptableOrUnknown(
          data['source_title']!,
          _sourceTitleMeta,
        ),
      );
    }
    if (data.containsKey('source_episode_label')) {
      context.handle(
        _sourceEpisodeLabelMeta,
        sourceEpisodeLabel.isAcceptableOrUnknown(
          data['source_episode_label']!,
          _sourceEpisodeLabelMeta,
        ),
      );
    }
    if (data.containsKey('guid')) {
      context.handle(
        _guidMeta,
        guid.isAcceptableOrUnknown(data['guid']!, _guidMeta),
      );
    } else if (isInserting) {
      context.missing(_guidMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deckId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deck_id'],
      )!,
      expression: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expression'],
      )!,
      reading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading'],
      ),
      sentence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sentence'],
      )!,
      sentenceFuriganaJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sentence_furigana_json'],
      ),
      translation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translation'],
      ),
      definitionJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition_json'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      cardConfigJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_config_json'],
      )!,
      sourceShowId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_show_id'],
      ),
      sourceEpisodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_episode_id'],
      ),
      sourceTimestampMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_timestamp_ms'],
      ),
      sourceTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_title'],
      ),
      sourceEpisodeLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_episode_label'],
      ),
      guid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}guid'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $NotesTable createAlias(String alias) {
    return $NotesTable(attachedDatabase, alias);
  }
}

class NoteRow extends DataClass implements Insertable<NoteRow> {
  final String id;
  final String deckId;
  final String expression;
  final String? reading;
  final String sentence;
  final String? sentenceFuriganaJson;
  final String? translation;
  final String? definitionJson;
  final String? notes;
  final String cardConfigJson;
  final String? sourceShowId;
  final String? sourceEpisodeId;
  final int? sourceTimestampMs;
  final String? sourceTitle;
  final String? sourceEpisodeLabel;
  final String guid;
  final int createdAt;
  final int updatedAt;
  const NoteRow({
    required this.id,
    required this.deckId,
    required this.expression,
    this.reading,
    required this.sentence,
    this.sentenceFuriganaJson,
    this.translation,
    this.definitionJson,
    this.notes,
    required this.cardConfigJson,
    this.sourceShowId,
    this.sourceEpisodeId,
    this.sourceTimestampMs,
    this.sourceTitle,
    this.sourceEpisodeLabel,
    required this.guid,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deck_id'] = Variable<String>(deckId);
    map['expression'] = Variable<String>(expression);
    if (!nullToAbsent || reading != null) {
      map['reading'] = Variable<String>(reading);
    }
    map['sentence'] = Variable<String>(sentence);
    if (!nullToAbsent || sentenceFuriganaJson != null) {
      map['sentence_furigana_json'] = Variable<String>(sentenceFuriganaJson);
    }
    if (!nullToAbsent || translation != null) {
      map['translation'] = Variable<String>(translation);
    }
    if (!nullToAbsent || definitionJson != null) {
      map['definition_json'] = Variable<String>(definitionJson);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['card_config_json'] = Variable<String>(cardConfigJson);
    if (!nullToAbsent || sourceShowId != null) {
      map['source_show_id'] = Variable<String>(sourceShowId);
    }
    if (!nullToAbsent || sourceEpisodeId != null) {
      map['source_episode_id'] = Variable<String>(sourceEpisodeId);
    }
    if (!nullToAbsent || sourceTimestampMs != null) {
      map['source_timestamp_ms'] = Variable<int>(sourceTimestampMs);
    }
    if (!nullToAbsent || sourceTitle != null) {
      map['source_title'] = Variable<String>(sourceTitle);
    }
    if (!nullToAbsent || sourceEpisodeLabel != null) {
      map['source_episode_label'] = Variable<String>(sourceEpisodeLabel);
    }
    map['guid'] = Variable<String>(guid);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  NotesCompanion toCompanion(bool nullToAbsent) {
    return NotesCompanion(
      id: Value(id),
      deckId: Value(deckId),
      expression: Value(expression),
      reading: reading == null && nullToAbsent
          ? const Value.absent()
          : Value(reading),
      sentence: Value(sentence),
      sentenceFuriganaJson: sentenceFuriganaJson == null && nullToAbsent
          ? const Value.absent()
          : Value(sentenceFuriganaJson),
      translation: translation == null && nullToAbsent
          ? const Value.absent()
          : Value(translation),
      definitionJson: definitionJson == null && nullToAbsent
          ? const Value.absent()
          : Value(definitionJson),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      cardConfigJson: Value(cardConfigJson),
      sourceShowId: sourceShowId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceShowId),
      sourceEpisodeId: sourceEpisodeId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceEpisodeId),
      sourceTimestampMs: sourceTimestampMs == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceTimestampMs),
      sourceTitle: sourceTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceTitle),
      sourceEpisodeLabel: sourceEpisodeLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceEpisodeLabel),
      guid: Value(guid),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory NoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteRow(
      id: serializer.fromJson<String>(json['id']),
      deckId: serializer.fromJson<String>(json['deckId']),
      expression: serializer.fromJson<String>(json['expression']),
      reading: serializer.fromJson<String?>(json['reading']),
      sentence: serializer.fromJson<String>(json['sentence']),
      sentenceFuriganaJson: serializer.fromJson<String?>(
        json['sentenceFuriganaJson'],
      ),
      translation: serializer.fromJson<String?>(json['translation']),
      definitionJson: serializer.fromJson<String?>(json['definitionJson']),
      notes: serializer.fromJson<String?>(json['notes']),
      cardConfigJson: serializer.fromJson<String>(json['cardConfigJson']),
      sourceShowId: serializer.fromJson<String?>(json['sourceShowId']),
      sourceEpisodeId: serializer.fromJson<String?>(json['sourceEpisodeId']),
      sourceTimestampMs: serializer.fromJson<int?>(json['sourceTimestampMs']),
      sourceTitle: serializer.fromJson<String?>(json['sourceTitle']),
      sourceEpisodeLabel: serializer.fromJson<String?>(
        json['sourceEpisodeLabel'],
      ),
      guid: serializer.fromJson<String>(json['guid']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deckId': serializer.toJson<String>(deckId),
      'expression': serializer.toJson<String>(expression),
      'reading': serializer.toJson<String?>(reading),
      'sentence': serializer.toJson<String>(sentence),
      'sentenceFuriganaJson': serializer.toJson<String?>(sentenceFuriganaJson),
      'translation': serializer.toJson<String?>(translation),
      'definitionJson': serializer.toJson<String?>(definitionJson),
      'notes': serializer.toJson<String?>(notes),
      'cardConfigJson': serializer.toJson<String>(cardConfigJson),
      'sourceShowId': serializer.toJson<String?>(sourceShowId),
      'sourceEpisodeId': serializer.toJson<String?>(sourceEpisodeId),
      'sourceTimestampMs': serializer.toJson<int?>(sourceTimestampMs),
      'sourceTitle': serializer.toJson<String?>(sourceTitle),
      'sourceEpisodeLabel': serializer.toJson<String?>(sourceEpisodeLabel),
      'guid': serializer.toJson<String>(guid),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  NoteRow copyWith({
    String? id,
    String? deckId,
    String? expression,
    Value<String?> reading = const Value.absent(),
    String? sentence,
    Value<String?> sentenceFuriganaJson = const Value.absent(),
    Value<String?> translation = const Value.absent(),
    Value<String?> definitionJson = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    String? cardConfigJson,
    Value<String?> sourceShowId = const Value.absent(),
    Value<String?> sourceEpisodeId = const Value.absent(),
    Value<int?> sourceTimestampMs = const Value.absent(),
    Value<String?> sourceTitle = const Value.absent(),
    Value<String?> sourceEpisodeLabel = const Value.absent(),
    String? guid,
    int? createdAt,
    int? updatedAt,
  }) => NoteRow(
    id: id ?? this.id,
    deckId: deckId ?? this.deckId,
    expression: expression ?? this.expression,
    reading: reading.present ? reading.value : this.reading,
    sentence: sentence ?? this.sentence,
    sentenceFuriganaJson: sentenceFuriganaJson.present
        ? sentenceFuriganaJson.value
        : this.sentenceFuriganaJson,
    translation: translation.present ? translation.value : this.translation,
    definitionJson: definitionJson.present
        ? definitionJson.value
        : this.definitionJson,
    notes: notes.present ? notes.value : this.notes,
    cardConfigJson: cardConfigJson ?? this.cardConfigJson,
    sourceShowId: sourceShowId.present ? sourceShowId.value : this.sourceShowId,
    sourceEpisodeId: sourceEpisodeId.present
        ? sourceEpisodeId.value
        : this.sourceEpisodeId,
    sourceTimestampMs: sourceTimestampMs.present
        ? sourceTimestampMs.value
        : this.sourceTimestampMs,
    sourceTitle: sourceTitle.present ? sourceTitle.value : this.sourceTitle,
    sourceEpisodeLabel: sourceEpisodeLabel.present
        ? sourceEpisodeLabel.value
        : this.sourceEpisodeLabel,
    guid: guid ?? this.guid,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  NoteRow copyWithCompanion(NotesCompanion data) {
    return NoteRow(
      id: data.id.present ? data.id.value : this.id,
      deckId: data.deckId.present ? data.deckId.value : this.deckId,
      expression: data.expression.present
          ? data.expression.value
          : this.expression,
      reading: data.reading.present ? data.reading.value : this.reading,
      sentence: data.sentence.present ? data.sentence.value : this.sentence,
      sentenceFuriganaJson: data.sentenceFuriganaJson.present
          ? data.sentenceFuriganaJson.value
          : this.sentenceFuriganaJson,
      translation: data.translation.present
          ? data.translation.value
          : this.translation,
      definitionJson: data.definitionJson.present
          ? data.definitionJson.value
          : this.definitionJson,
      notes: data.notes.present ? data.notes.value : this.notes,
      cardConfigJson: data.cardConfigJson.present
          ? data.cardConfigJson.value
          : this.cardConfigJson,
      sourceShowId: data.sourceShowId.present
          ? data.sourceShowId.value
          : this.sourceShowId,
      sourceEpisodeId: data.sourceEpisodeId.present
          ? data.sourceEpisodeId.value
          : this.sourceEpisodeId,
      sourceTimestampMs: data.sourceTimestampMs.present
          ? data.sourceTimestampMs.value
          : this.sourceTimestampMs,
      sourceTitle: data.sourceTitle.present
          ? data.sourceTitle.value
          : this.sourceTitle,
      sourceEpisodeLabel: data.sourceEpisodeLabel.present
          ? data.sourceEpisodeLabel.value
          : this.sourceEpisodeLabel,
      guid: data.guid.present ? data.guid.value : this.guid,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteRow(')
          ..write('id: $id, ')
          ..write('deckId: $deckId, ')
          ..write('expression: $expression, ')
          ..write('reading: $reading, ')
          ..write('sentence: $sentence, ')
          ..write('sentenceFuriganaJson: $sentenceFuriganaJson, ')
          ..write('translation: $translation, ')
          ..write('definitionJson: $definitionJson, ')
          ..write('notes: $notes, ')
          ..write('cardConfigJson: $cardConfigJson, ')
          ..write('sourceShowId: $sourceShowId, ')
          ..write('sourceEpisodeId: $sourceEpisodeId, ')
          ..write('sourceTimestampMs: $sourceTimestampMs, ')
          ..write('sourceTitle: $sourceTitle, ')
          ..write('sourceEpisodeLabel: $sourceEpisodeLabel, ')
          ..write('guid: $guid, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deckId,
    expression,
    reading,
    sentence,
    sentenceFuriganaJson,
    translation,
    definitionJson,
    notes,
    cardConfigJson,
    sourceShowId,
    sourceEpisodeId,
    sourceTimestampMs,
    sourceTitle,
    sourceEpisodeLabel,
    guid,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteRow &&
          other.id == this.id &&
          other.deckId == this.deckId &&
          other.expression == this.expression &&
          other.reading == this.reading &&
          other.sentence == this.sentence &&
          other.sentenceFuriganaJson == this.sentenceFuriganaJson &&
          other.translation == this.translation &&
          other.definitionJson == this.definitionJson &&
          other.notes == this.notes &&
          other.cardConfigJson == this.cardConfigJson &&
          other.sourceShowId == this.sourceShowId &&
          other.sourceEpisodeId == this.sourceEpisodeId &&
          other.sourceTimestampMs == this.sourceTimestampMs &&
          other.sourceTitle == this.sourceTitle &&
          other.sourceEpisodeLabel == this.sourceEpisodeLabel &&
          other.guid == this.guid &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class NotesCompanion extends UpdateCompanion<NoteRow> {
  final Value<String> id;
  final Value<String> deckId;
  final Value<String> expression;
  final Value<String?> reading;
  final Value<String> sentence;
  final Value<String?> sentenceFuriganaJson;
  final Value<String?> translation;
  final Value<String?> definitionJson;
  final Value<String?> notes;
  final Value<String> cardConfigJson;
  final Value<String?> sourceShowId;
  final Value<String?> sourceEpisodeId;
  final Value<int?> sourceTimestampMs;
  final Value<String?> sourceTitle;
  final Value<String?> sourceEpisodeLabel;
  final Value<String> guid;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const NotesCompanion({
    this.id = const Value.absent(),
    this.deckId = const Value.absent(),
    this.expression = const Value.absent(),
    this.reading = const Value.absent(),
    this.sentence = const Value.absent(),
    this.sentenceFuriganaJson = const Value.absent(),
    this.translation = const Value.absent(),
    this.definitionJson = const Value.absent(),
    this.notes = const Value.absent(),
    this.cardConfigJson = const Value.absent(),
    this.sourceShowId = const Value.absent(),
    this.sourceEpisodeId = const Value.absent(),
    this.sourceTimestampMs = const Value.absent(),
    this.sourceTitle = const Value.absent(),
    this.sourceEpisodeLabel = const Value.absent(),
    this.guid = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotesCompanion.insert({
    required String id,
    required String deckId,
    required String expression,
    this.reading = const Value.absent(),
    required String sentence,
    this.sentenceFuriganaJson = const Value.absent(),
    this.translation = const Value.absent(),
    this.definitionJson = const Value.absent(),
    this.notes = const Value.absent(),
    this.cardConfigJson = const Value.absent(),
    this.sourceShowId = const Value.absent(),
    this.sourceEpisodeId = const Value.absent(),
    this.sourceTimestampMs = const Value.absent(),
    this.sourceTitle = const Value.absent(),
    this.sourceEpisodeLabel = const Value.absent(),
    required String guid,
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       deckId = Value(deckId),
       expression = Value(expression),
       sentence = Value(sentence),
       guid = Value(guid),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<NoteRow> custom({
    Expression<String>? id,
    Expression<String>? deckId,
    Expression<String>? expression,
    Expression<String>? reading,
    Expression<String>? sentence,
    Expression<String>? sentenceFuriganaJson,
    Expression<String>? translation,
    Expression<String>? definitionJson,
    Expression<String>? notes,
    Expression<String>? cardConfigJson,
    Expression<String>? sourceShowId,
    Expression<String>? sourceEpisodeId,
    Expression<int>? sourceTimestampMs,
    Expression<String>? sourceTitle,
    Expression<String>? sourceEpisodeLabel,
    Expression<String>? guid,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deckId != null) 'deck_id': deckId,
      if (expression != null) 'expression': expression,
      if (reading != null) 'reading': reading,
      if (sentence != null) 'sentence': sentence,
      if (sentenceFuriganaJson != null)
        'sentence_furigana_json': sentenceFuriganaJson,
      if (translation != null) 'translation': translation,
      if (definitionJson != null) 'definition_json': definitionJson,
      if (notes != null) 'notes': notes,
      if (cardConfigJson != null) 'card_config_json': cardConfigJson,
      if (sourceShowId != null) 'source_show_id': sourceShowId,
      if (sourceEpisodeId != null) 'source_episode_id': sourceEpisodeId,
      if (sourceTimestampMs != null) 'source_timestamp_ms': sourceTimestampMs,
      if (sourceTitle != null) 'source_title': sourceTitle,
      if (sourceEpisodeLabel != null)
        'source_episode_label': sourceEpisodeLabel,
      if (guid != null) 'guid': guid,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotesCompanion copyWith({
    Value<String>? id,
    Value<String>? deckId,
    Value<String>? expression,
    Value<String?>? reading,
    Value<String>? sentence,
    Value<String?>? sentenceFuriganaJson,
    Value<String?>? translation,
    Value<String?>? definitionJson,
    Value<String?>? notes,
    Value<String>? cardConfigJson,
    Value<String?>? sourceShowId,
    Value<String?>? sourceEpisodeId,
    Value<int?>? sourceTimestampMs,
    Value<String?>? sourceTitle,
    Value<String?>? sourceEpisodeLabel,
    Value<String>? guid,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return NotesCompanion(
      id: id ?? this.id,
      deckId: deckId ?? this.deckId,
      expression: expression ?? this.expression,
      reading: reading ?? this.reading,
      sentence: sentence ?? this.sentence,
      sentenceFuriganaJson: sentenceFuriganaJson ?? this.sentenceFuriganaJson,
      translation: translation ?? this.translation,
      definitionJson: definitionJson ?? this.definitionJson,
      notes: notes ?? this.notes,
      cardConfigJson: cardConfigJson ?? this.cardConfigJson,
      sourceShowId: sourceShowId ?? this.sourceShowId,
      sourceEpisodeId: sourceEpisodeId ?? this.sourceEpisodeId,
      sourceTimestampMs: sourceTimestampMs ?? this.sourceTimestampMs,
      sourceTitle: sourceTitle ?? this.sourceTitle,
      sourceEpisodeLabel: sourceEpisodeLabel ?? this.sourceEpisodeLabel,
      guid: guid ?? this.guid,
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
    if (deckId.present) {
      map['deck_id'] = Variable<String>(deckId.value);
    }
    if (expression.present) {
      map['expression'] = Variable<String>(expression.value);
    }
    if (reading.present) {
      map['reading'] = Variable<String>(reading.value);
    }
    if (sentence.present) {
      map['sentence'] = Variable<String>(sentence.value);
    }
    if (sentenceFuriganaJson.present) {
      map['sentence_furigana_json'] = Variable<String>(
        sentenceFuriganaJson.value,
      );
    }
    if (translation.present) {
      map['translation'] = Variable<String>(translation.value);
    }
    if (definitionJson.present) {
      map['definition_json'] = Variable<String>(definitionJson.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (cardConfigJson.present) {
      map['card_config_json'] = Variable<String>(cardConfigJson.value);
    }
    if (sourceShowId.present) {
      map['source_show_id'] = Variable<String>(sourceShowId.value);
    }
    if (sourceEpisodeId.present) {
      map['source_episode_id'] = Variable<String>(sourceEpisodeId.value);
    }
    if (sourceTimestampMs.present) {
      map['source_timestamp_ms'] = Variable<int>(sourceTimestampMs.value);
    }
    if (sourceTitle.present) {
      map['source_title'] = Variable<String>(sourceTitle.value);
    }
    if (sourceEpisodeLabel.present) {
      map['source_episode_label'] = Variable<String>(sourceEpisodeLabel.value);
    }
    if (guid.present) {
      map['guid'] = Variable<String>(guid.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotesCompanion(')
          ..write('id: $id, ')
          ..write('deckId: $deckId, ')
          ..write('expression: $expression, ')
          ..write('reading: $reading, ')
          ..write('sentence: $sentence, ')
          ..write('sentenceFuriganaJson: $sentenceFuriganaJson, ')
          ..write('translation: $translation, ')
          ..write('definitionJson: $definitionJson, ')
          ..write('notes: $notes, ')
          ..write('cardConfigJson: $cardConfigJson, ')
          ..write('sourceShowId: $sourceShowId, ')
          ..write('sourceEpisodeId: $sourceEpisodeId, ')
          ..write('sourceTimestampMs: $sourceTimestampMs, ')
          ..write('sourceTitle: $sourceTitle, ')
          ..write('sourceEpisodeLabel: $sourceEpisodeLabel, ')
          ..write('guid: $guid, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NoteTagsTable extends NoteTags
    with TableInfo<$NoteTagsTable, NoteTagRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES notes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<String> tagId = GeneratedColumn<String>(
    'tag_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tags (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [noteId, tagId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteTagRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {noteId, tagId};
  @override
  NoteTagRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteTagRow(
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag_id'],
      )!,
    );
  }

  @override
  $NoteTagsTable createAlias(String alias) {
    return $NoteTagsTable(attachedDatabase, alias);
  }
}

class NoteTagRow extends DataClass implements Insertable<NoteTagRow> {
  final String noteId;
  final String tagId;
  const NoteTagRow({required this.noteId, required this.tagId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['note_id'] = Variable<String>(noteId);
    map['tag_id'] = Variable<String>(tagId);
    return map;
  }

  NoteTagsCompanion toCompanion(bool nullToAbsent) {
    return NoteTagsCompanion(noteId: Value(noteId), tagId: Value(tagId));
  }

  factory NoteTagRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteTagRow(
      noteId: serializer.fromJson<String>(json['noteId']),
      tagId: serializer.fromJson<String>(json['tagId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'noteId': serializer.toJson<String>(noteId),
      'tagId': serializer.toJson<String>(tagId),
    };
  }

  NoteTagRow copyWith({String? noteId, String? tagId}) =>
      NoteTagRow(noteId: noteId ?? this.noteId, tagId: tagId ?? this.tagId);
  NoteTagRow copyWithCompanion(NoteTagsCompanion data) {
    return NoteTagRow(
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteTagRow(')
          ..write('noteId: $noteId, ')
          ..write('tagId: $tagId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(noteId, tagId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteTagRow &&
          other.noteId == this.noteId &&
          other.tagId == this.tagId);
}

class NoteTagsCompanion extends UpdateCompanion<NoteTagRow> {
  final Value<String> noteId;
  final Value<String> tagId;
  final Value<int> rowid;
  const NoteTagsCompanion({
    this.noteId = const Value.absent(),
    this.tagId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoteTagsCompanion.insert({
    required String noteId,
    required String tagId,
    this.rowid = const Value.absent(),
  }) : noteId = Value(noteId),
       tagId = Value(tagId);
  static Insertable<NoteTagRow> custom({
    Expression<String>? noteId,
    Expression<String>? tagId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (noteId != null) 'note_id': noteId,
      if (tagId != null) 'tag_id': tagId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoteTagsCompanion copyWith({
    Value<String>? noteId,
    Value<String>? tagId,
    Value<int>? rowid,
  }) {
    return NoteTagsCompanion(
      noteId: noteId ?? this.noteId,
      tagId: tagId ?? this.tagId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<String>(tagId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteTagsCompanion(')
          ..write('noteId: $noteId, ')
          ..write('tagId: $tagId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CardsTable extends Cards with TableInfo<$CardsTable, CardRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES notes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _cardTypeMeta = const VerificationMeta(
    'cardType',
  );
  @override
  late final GeneratedColumn<String> cardType = GeneratedColumn<String>(
    'card_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('new'),
  );
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<int> dueAt = GeneratedColumn<int>(
    'due_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stabilityMeta = const VerificationMeta(
    'stability',
  );
  @override
  late final GeneratedColumn<double> stability = GeneratedColumn<double>(
    'stability',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<double> difficulty = GeneratedColumn<double>(
    'difficulty',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _elapsedDaysMeta = const VerificationMeta(
    'elapsedDays',
  );
  @override
  late final GeneratedColumn<int> elapsedDays = GeneratedColumn<int>(
    'elapsed_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _scheduledDaysMeta = const VerificationMeta(
    'scheduledDays',
  );
  @override
  late final GeneratedColumn<int> scheduledDays = GeneratedColumn<int>(
    'scheduled_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _stepIndexMeta = const VerificationMeta(
    'stepIndex',
  );
  @override
  late final GeneratedColumn<int> stepIndex = GeneratedColumn<int>(
    'step_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lapsesMeta = const VerificationMeta('lapses');
  @override
  late final GeneratedColumn<int> lapses = GeneratedColumn<int>(
    'lapses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastReviewAtMeta = const VerificationMeta(
    'lastReviewAt',
  );
  @override
  late final GeneratedColumn<int> lastReviewAt = GeneratedColumn<int>(
    'last_review_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _suspendedMeta = const VerificationMeta(
    'suspended',
  );
  @override
  late final GeneratedColumn<bool> suspended = GeneratedColumn<bool>(
    'suspended',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("suspended" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _buriedUntilMeta = const VerificationMeta(
    'buriedUntil',
  );
  @override
  late final GeneratedColumn<int> buriedUntil = GeneratedColumn<int>(
    'buried_until',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    noteId,
    cardType,
    state,
    dueAt,
    stability,
    difficulty,
    elapsedDays,
    scheduledDays,
    stepIndex,
    reps,
    lapses,
    lastReviewAt,
    suspended,
    buriedUntil,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('card_type')) {
      context.handle(
        _cardTypeMeta,
        cardType.isAcceptableOrUnknown(data['card_type']!, _cardTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_cardTypeMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    }
    if (data.containsKey('stability')) {
      context.handle(
        _stabilityMeta,
        stability.isAcceptableOrUnknown(data['stability']!, _stabilityMeta),
      );
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    }
    if (data.containsKey('elapsed_days')) {
      context.handle(
        _elapsedDaysMeta,
        elapsedDays.isAcceptableOrUnknown(
          data['elapsed_days']!,
          _elapsedDaysMeta,
        ),
      );
    }
    if (data.containsKey('scheduled_days')) {
      context.handle(
        _scheduledDaysMeta,
        scheduledDays.isAcceptableOrUnknown(
          data['scheduled_days']!,
          _scheduledDaysMeta,
        ),
      );
    }
    if (data.containsKey('step_index')) {
      context.handle(
        _stepIndexMeta,
        stepIndex.isAcceptableOrUnknown(data['step_index']!, _stepIndexMeta),
      );
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('lapses')) {
      context.handle(
        _lapsesMeta,
        lapses.isAcceptableOrUnknown(data['lapses']!, _lapsesMeta),
      );
    }
    if (data.containsKey('last_review_at')) {
      context.handle(
        _lastReviewAtMeta,
        lastReviewAt.isAcceptableOrUnknown(
          data['last_review_at']!,
          _lastReviewAtMeta,
        ),
      );
    }
    if (data.containsKey('suspended')) {
      context.handle(
        _suspendedMeta,
        suspended.isAcceptableOrUnknown(data['suspended']!, _suspendedMeta),
      );
    }
    if (data.containsKey('buried_until')) {
      context.handle(
        _buriedUntilMeta,
        buriedUntil.isAcceptableOrUnknown(
          data['buried_until']!,
          _buriedUntilMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {noteId, cardType},
  ];
  @override
  CardRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
      cardType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_type'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_at'],
      ),
      stability: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stability'],
      ),
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}difficulty'],
      ),
      elapsedDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elapsed_days'],
      )!,
      scheduledDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}scheduled_days'],
      )!,
      stepIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step_index'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
      lapses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lapses'],
      )!,
      lastReviewAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_review_at'],
      ),
      suspended: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}suspended'],
      )!,
      buriedUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}buried_until'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CardsTable createAlias(String alias) {
    return $CardsTable(attachedDatabase, alias);
  }
}

class CardRow extends DataClass implements Insertable<CardRow> {
  final String id;
  final String noteId;
  final String cardType;
  final String state;
  final int? dueAt;
  final double? stability;
  final double? difficulty;
  final int elapsedDays;
  final int scheduledDays;
  final int stepIndex;
  final int reps;
  final int lapses;
  final int? lastReviewAt;
  final bool suspended;
  final int? buriedUntil;
  final int createdAt;
  final int updatedAt;
  const CardRow({
    required this.id,
    required this.noteId,
    required this.cardType,
    required this.state,
    this.dueAt,
    this.stability,
    this.difficulty,
    required this.elapsedDays,
    required this.scheduledDays,
    required this.stepIndex,
    required this.reps,
    required this.lapses,
    this.lastReviewAt,
    required this.suspended,
    this.buriedUntil,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['note_id'] = Variable<String>(noteId);
    map['card_type'] = Variable<String>(cardType);
    map['state'] = Variable<String>(state);
    if (!nullToAbsent || dueAt != null) {
      map['due_at'] = Variable<int>(dueAt);
    }
    if (!nullToAbsent || stability != null) {
      map['stability'] = Variable<double>(stability);
    }
    if (!nullToAbsent || difficulty != null) {
      map['difficulty'] = Variable<double>(difficulty);
    }
    map['elapsed_days'] = Variable<int>(elapsedDays);
    map['scheduled_days'] = Variable<int>(scheduledDays);
    map['step_index'] = Variable<int>(stepIndex);
    map['reps'] = Variable<int>(reps);
    map['lapses'] = Variable<int>(lapses);
    if (!nullToAbsent || lastReviewAt != null) {
      map['last_review_at'] = Variable<int>(lastReviewAt);
    }
    map['suspended'] = Variable<bool>(suspended);
    if (!nullToAbsent || buriedUntil != null) {
      map['buried_until'] = Variable<int>(buriedUntil);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  CardsCompanion toCompanion(bool nullToAbsent) {
    return CardsCompanion(
      id: Value(id),
      noteId: Value(noteId),
      cardType: Value(cardType),
      state: Value(state),
      dueAt: dueAt == null && nullToAbsent
          ? const Value.absent()
          : Value(dueAt),
      stability: stability == null && nullToAbsent
          ? const Value.absent()
          : Value(stability),
      difficulty: difficulty == null && nullToAbsent
          ? const Value.absent()
          : Value(difficulty),
      elapsedDays: Value(elapsedDays),
      scheduledDays: Value(scheduledDays),
      stepIndex: Value(stepIndex),
      reps: Value(reps),
      lapses: Value(lapses),
      lastReviewAt: lastReviewAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewAt),
      suspended: Value(suspended),
      buriedUntil: buriedUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(buriedUntil),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CardRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardRow(
      id: serializer.fromJson<String>(json['id']),
      noteId: serializer.fromJson<String>(json['noteId']),
      cardType: serializer.fromJson<String>(json['cardType']),
      state: serializer.fromJson<String>(json['state']),
      dueAt: serializer.fromJson<int?>(json['dueAt']),
      stability: serializer.fromJson<double?>(json['stability']),
      difficulty: serializer.fromJson<double?>(json['difficulty']),
      elapsedDays: serializer.fromJson<int>(json['elapsedDays']),
      scheduledDays: serializer.fromJson<int>(json['scheduledDays']),
      stepIndex: serializer.fromJson<int>(json['stepIndex']),
      reps: serializer.fromJson<int>(json['reps']),
      lapses: serializer.fromJson<int>(json['lapses']),
      lastReviewAt: serializer.fromJson<int?>(json['lastReviewAt']),
      suspended: serializer.fromJson<bool>(json['suspended']),
      buriedUntil: serializer.fromJson<int?>(json['buriedUntil']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'noteId': serializer.toJson<String>(noteId),
      'cardType': serializer.toJson<String>(cardType),
      'state': serializer.toJson<String>(state),
      'dueAt': serializer.toJson<int?>(dueAt),
      'stability': serializer.toJson<double?>(stability),
      'difficulty': serializer.toJson<double?>(difficulty),
      'elapsedDays': serializer.toJson<int>(elapsedDays),
      'scheduledDays': serializer.toJson<int>(scheduledDays),
      'stepIndex': serializer.toJson<int>(stepIndex),
      'reps': serializer.toJson<int>(reps),
      'lapses': serializer.toJson<int>(lapses),
      'lastReviewAt': serializer.toJson<int?>(lastReviewAt),
      'suspended': serializer.toJson<bool>(suspended),
      'buriedUntil': serializer.toJson<int?>(buriedUntil),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  CardRow copyWith({
    String? id,
    String? noteId,
    String? cardType,
    String? state,
    Value<int?> dueAt = const Value.absent(),
    Value<double?> stability = const Value.absent(),
    Value<double?> difficulty = const Value.absent(),
    int? elapsedDays,
    int? scheduledDays,
    int? stepIndex,
    int? reps,
    int? lapses,
    Value<int?> lastReviewAt = const Value.absent(),
    bool? suspended,
    Value<int?> buriedUntil = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => CardRow(
    id: id ?? this.id,
    noteId: noteId ?? this.noteId,
    cardType: cardType ?? this.cardType,
    state: state ?? this.state,
    dueAt: dueAt.present ? dueAt.value : this.dueAt,
    stability: stability.present ? stability.value : this.stability,
    difficulty: difficulty.present ? difficulty.value : this.difficulty,
    elapsedDays: elapsedDays ?? this.elapsedDays,
    scheduledDays: scheduledDays ?? this.scheduledDays,
    stepIndex: stepIndex ?? this.stepIndex,
    reps: reps ?? this.reps,
    lapses: lapses ?? this.lapses,
    lastReviewAt: lastReviewAt.present ? lastReviewAt.value : this.lastReviewAt,
    suspended: suspended ?? this.suspended,
    buriedUntil: buriedUntil.present ? buriedUntil.value : this.buriedUntil,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CardRow copyWithCompanion(CardsCompanion data) {
    return CardRow(
      id: data.id.present ? data.id.value : this.id,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      cardType: data.cardType.present ? data.cardType.value : this.cardType,
      state: data.state.present ? data.state.value : this.state,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      stability: data.stability.present ? data.stability.value : this.stability,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      elapsedDays: data.elapsedDays.present
          ? data.elapsedDays.value
          : this.elapsedDays,
      scheduledDays: data.scheduledDays.present
          ? data.scheduledDays.value
          : this.scheduledDays,
      stepIndex: data.stepIndex.present ? data.stepIndex.value : this.stepIndex,
      reps: data.reps.present ? data.reps.value : this.reps,
      lapses: data.lapses.present ? data.lapses.value : this.lapses,
      lastReviewAt: data.lastReviewAt.present
          ? data.lastReviewAt.value
          : this.lastReviewAt,
      suspended: data.suspended.present ? data.suspended.value : this.suspended,
      buriedUntil: data.buriedUntil.present
          ? data.buriedUntil.value
          : this.buriedUntil,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardRow(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('cardType: $cardType, ')
          ..write('state: $state, ')
          ..write('dueAt: $dueAt, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('elapsedDays: $elapsedDays, ')
          ..write('scheduledDays: $scheduledDays, ')
          ..write('stepIndex: $stepIndex, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses, ')
          ..write('lastReviewAt: $lastReviewAt, ')
          ..write('suspended: $suspended, ')
          ..write('buriedUntil: $buriedUntil, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    noteId,
    cardType,
    state,
    dueAt,
    stability,
    difficulty,
    elapsedDays,
    scheduledDays,
    stepIndex,
    reps,
    lapses,
    lastReviewAt,
    suspended,
    buriedUntil,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardRow &&
          other.id == this.id &&
          other.noteId == this.noteId &&
          other.cardType == this.cardType &&
          other.state == this.state &&
          other.dueAt == this.dueAt &&
          other.stability == this.stability &&
          other.difficulty == this.difficulty &&
          other.elapsedDays == this.elapsedDays &&
          other.scheduledDays == this.scheduledDays &&
          other.stepIndex == this.stepIndex &&
          other.reps == this.reps &&
          other.lapses == this.lapses &&
          other.lastReviewAt == this.lastReviewAt &&
          other.suspended == this.suspended &&
          other.buriedUntil == this.buriedUntil &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CardsCompanion extends UpdateCompanion<CardRow> {
  final Value<String> id;
  final Value<String> noteId;
  final Value<String> cardType;
  final Value<String> state;
  final Value<int?> dueAt;
  final Value<double?> stability;
  final Value<double?> difficulty;
  final Value<int> elapsedDays;
  final Value<int> scheduledDays;
  final Value<int> stepIndex;
  final Value<int> reps;
  final Value<int> lapses;
  final Value<int?> lastReviewAt;
  final Value<bool> suspended;
  final Value<int?> buriedUntil;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const CardsCompanion({
    this.id = const Value.absent(),
    this.noteId = const Value.absent(),
    this.cardType = const Value.absent(),
    this.state = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.elapsedDays = const Value.absent(),
    this.scheduledDays = const Value.absent(),
    this.stepIndex = const Value.absent(),
    this.reps = const Value.absent(),
    this.lapses = const Value.absent(),
    this.lastReviewAt = const Value.absent(),
    this.suspended = const Value.absent(),
    this.buriedUntil = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardsCompanion.insert({
    required String id,
    required String noteId,
    required String cardType,
    this.state = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.elapsedDays = const Value.absent(),
    this.scheduledDays = const Value.absent(),
    this.stepIndex = const Value.absent(),
    this.reps = const Value.absent(),
    this.lapses = const Value.absent(),
    this.lastReviewAt = const Value.absent(),
    this.suspended = const Value.absent(),
    this.buriedUntil = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       noteId = Value(noteId),
       cardType = Value(cardType),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CardRow> custom({
    Expression<String>? id,
    Expression<String>? noteId,
    Expression<String>? cardType,
    Expression<String>? state,
    Expression<int>? dueAt,
    Expression<double>? stability,
    Expression<double>? difficulty,
    Expression<int>? elapsedDays,
    Expression<int>? scheduledDays,
    Expression<int>? stepIndex,
    Expression<int>? reps,
    Expression<int>? lapses,
    Expression<int>? lastReviewAt,
    Expression<bool>? suspended,
    Expression<int>? buriedUntil,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (noteId != null) 'note_id': noteId,
      if (cardType != null) 'card_type': cardType,
      if (state != null) 'state': state,
      if (dueAt != null) 'due_at': dueAt,
      if (stability != null) 'stability': stability,
      if (difficulty != null) 'difficulty': difficulty,
      if (elapsedDays != null) 'elapsed_days': elapsedDays,
      if (scheduledDays != null) 'scheduled_days': scheduledDays,
      if (stepIndex != null) 'step_index': stepIndex,
      if (reps != null) 'reps': reps,
      if (lapses != null) 'lapses': lapses,
      if (lastReviewAt != null) 'last_review_at': lastReviewAt,
      if (suspended != null) 'suspended': suspended,
      if (buriedUntil != null) 'buried_until': buriedUntil,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardsCompanion copyWith({
    Value<String>? id,
    Value<String>? noteId,
    Value<String>? cardType,
    Value<String>? state,
    Value<int?>? dueAt,
    Value<double?>? stability,
    Value<double?>? difficulty,
    Value<int>? elapsedDays,
    Value<int>? scheduledDays,
    Value<int>? stepIndex,
    Value<int>? reps,
    Value<int>? lapses,
    Value<int?>? lastReviewAt,
    Value<bool>? suspended,
    Value<int?>? buriedUntil,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return CardsCompanion(
      id: id ?? this.id,
      noteId: noteId ?? this.noteId,
      cardType: cardType ?? this.cardType,
      state: state ?? this.state,
      dueAt: dueAt ?? this.dueAt,
      stability: stability ?? this.stability,
      difficulty: difficulty ?? this.difficulty,
      elapsedDays: elapsedDays ?? this.elapsedDays,
      scheduledDays: scheduledDays ?? this.scheduledDays,
      stepIndex: stepIndex ?? this.stepIndex,
      reps: reps ?? this.reps,
      lapses: lapses ?? this.lapses,
      lastReviewAt: lastReviewAt ?? this.lastReviewAt,
      suspended: suspended ?? this.suspended,
      buriedUntil: buriedUntil ?? this.buriedUntil,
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
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (cardType.present) {
      map['card_type'] = Variable<String>(cardType.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<int>(dueAt.value);
    }
    if (stability.present) {
      map['stability'] = Variable<double>(stability.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<double>(difficulty.value);
    }
    if (elapsedDays.present) {
      map['elapsed_days'] = Variable<int>(elapsedDays.value);
    }
    if (scheduledDays.present) {
      map['scheduled_days'] = Variable<int>(scheduledDays.value);
    }
    if (stepIndex.present) {
      map['step_index'] = Variable<int>(stepIndex.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (lapses.present) {
      map['lapses'] = Variable<int>(lapses.value);
    }
    if (lastReviewAt.present) {
      map['last_review_at'] = Variable<int>(lastReviewAt.value);
    }
    if (suspended.present) {
      map['suspended'] = Variable<bool>(suspended.value);
    }
    if (buriedUntil.present) {
      map['buried_until'] = Variable<int>(buriedUntil.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardsCompanion(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('cardType: $cardType, ')
          ..write('state: $state, ')
          ..write('dueAt: $dueAt, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('elapsedDays: $elapsedDays, ')
          ..write('scheduledDays: $scheduledDays, ')
          ..write('stepIndex: $stepIndex, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses, ')
          ..write('lastReviewAt: $lastReviewAt, ')
          ..write('suspended: $suspended, ')
          ..write('buriedUntil: $buriedUntil, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReviewsTable extends Reviews with TableInfo<$ReviewsTable, ReviewRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<String> cardId = GeneratedColumn<String>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cards (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<int> rating = GeneratedColumn<int>(
    'rating',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateBeforeMeta = const VerificationMeta(
    'stateBefore',
  );
  @override
  late final GeneratedColumn<String> stateBefore = GeneratedColumn<String>(
    'state_before',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateAfterMeta = const VerificationMeta(
    'stateAfter',
  );
  @override
  late final GeneratedColumn<String> stateAfter = GeneratedColumn<String>(
    'state_after',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueBeforeMeta = const VerificationMeta(
    'dueBefore',
  );
  @override
  late final GeneratedColumn<int> dueBefore = GeneratedColumn<int>(
    'due_before',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueAfterMeta = const VerificationMeta(
    'dueAfter',
  );
  @override
  late final GeneratedColumn<int> dueAfter = GeneratedColumn<int>(
    'due_after',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reviewedAtMeta = const VerificationMeta(
    'reviewedAt',
  );
  @override
  late final GeneratedColumn<int> reviewedAt = GeneratedColumn<int>(
    'reviewed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scheduledDaysMeta = const VerificationMeta(
    'scheduledDays',
  );
  @override
  late final GeneratedColumn<int> scheduledDays = GeneratedColumn<int>(
    'scheduled_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _elapsedDaysMeta = const VerificationMeta(
    'elapsedDays',
  );
  @override
  late final GeneratedColumn<int> elapsedDays = GeneratedColumn<int>(
    'elapsed_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _stabilityMeta = const VerificationMeta(
    'stability',
  );
  @override
  late final GeneratedColumn<double> stability = GeneratedColumn<double>(
    'stability',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<double> difficulty = GeneratedColumn<double>(
    'difficulty',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fsrsJsonMeta = const VerificationMeta(
    'fsrsJson',
  );
  @override
  late final GeneratedColumn<String> fsrsJson = GeneratedColumn<String>(
    'fsrs_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cardId,
    rating,
    stateBefore,
    stateAfter,
    dueBefore,
    dueAfter,
    reviewedAt,
    durationMs,
    scheduledDays,
    elapsedDays,
    stability,
    difficulty,
    fsrsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reviews';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    } else if (isInserting) {
      context.missing(_ratingMeta);
    }
    if (data.containsKey('state_before')) {
      context.handle(
        _stateBeforeMeta,
        stateBefore.isAcceptableOrUnknown(
          data['state_before']!,
          _stateBeforeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_stateBeforeMeta);
    }
    if (data.containsKey('state_after')) {
      context.handle(
        _stateAfterMeta,
        stateAfter.isAcceptableOrUnknown(data['state_after']!, _stateAfterMeta),
      );
    } else if (isInserting) {
      context.missing(_stateAfterMeta);
    }
    if (data.containsKey('due_before')) {
      context.handle(
        _dueBeforeMeta,
        dueBefore.isAcceptableOrUnknown(data['due_before']!, _dueBeforeMeta),
      );
    }
    if (data.containsKey('due_after')) {
      context.handle(
        _dueAfterMeta,
        dueAfter.isAcceptableOrUnknown(data['due_after']!, _dueAfterMeta),
      );
    } else if (isInserting) {
      context.missing(_dueAfterMeta);
    }
    if (data.containsKey('reviewed_at')) {
      context.handle(
        _reviewedAtMeta,
        reviewedAt.isAcceptableOrUnknown(data['reviewed_at']!, _reviewedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_reviewedAtMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('scheduled_days')) {
      context.handle(
        _scheduledDaysMeta,
        scheduledDays.isAcceptableOrUnknown(
          data['scheduled_days']!,
          _scheduledDaysMeta,
        ),
      );
    }
    if (data.containsKey('elapsed_days')) {
      context.handle(
        _elapsedDaysMeta,
        elapsedDays.isAcceptableOrUnknown(
          data['elapsed_days']!,
          _elapsedDaysMeta,
        ),
      );
    }
    if (data.containsKey('stability')) {
      context.handle(
        _stabilityMeta,
        stability.isAcceptableOrUnknown(data['stability']!, _stabilityMeta),
      );
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    }
    if (data.containsKey('fsrs_json')) {
      context.handle(
        _fsrsJsonMeta,
        fsrsJson.isAcceptableOrUnknown(data['fsrs_json']!, _fsrsJsonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReviewRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_id'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating'],
      )!,
      stateBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state_before'],
      )!,
      stateAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state_after'],
      )!,
      dueBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_before'],
      ),
      dueAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_after'],
      )!,
      reviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reviewed_at'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      scheduledDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}scheduled_days'],
      )!,
      elapsedDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elapsed_days'],
      )!,
      stability: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stability'],
      ),
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}difficulty'],
      ),
      fsrsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fsrs_json'],
      ),
    );
  }

  @override
  $ReviewsTable createAlias(String alias) {
    return $ReviewsTable(attachedDatabase, alias);
  }
}

class ReviewRow extends DataClass implements Insertable<ReviewRow> {
  final String id;
  final String cardId;
  final int rating;
  final String stateBefore;
  final String stateAfter;
  final int? dueBefore;
  final int dueAfter;
  final int reviewedAt;
  final int? durationMs;
  final int scheduledDays;
  final int elapsedDays;
  final double? stability;
  final double? difficulty;
  final String? fsrsJson;
  const ReviewRow({
    required this.id,
    required this.cardId,
    required this.rating,
    required this.stateBefore,
    required this.stateAfter,
    this.dueBefore,
    required this.dueAfter,
    required this.reviewedAt,
    this.durationMs,
    required this.scheduledDays,
    required this.elapsedDays,
    this.stability,
    this.difficulty,
    this.fsrsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['card_id'] = Variable<String>(cardId);
    map['rating'] = Variable<int>(rating);
    map['state_before'] = Variable<String>(stateBefore);
    map['state_after'] = Variable<String>(stateAfter);
    if (!nullToAbsent || dueBefore != null) {
      map['due_before'] = Variable<int>(dueBefore);
    }
    map['due_after'] = Variable<int>(dueAfter);
    map['reviewed_at'] = Variable<int>(reviewedAt);
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    map['scheduled_days'] = Variable<int>(scheduledDays);
    map['elapsed_days'] = Variable<int>(elapsedDays);
    if (!nullToAbsent || stability != null) {
      map['stability'] = Variable<double>(stability);
    }
    if (!nullToAbsent || difficulty != null) {
      map['difficulty'] = Variable<double>(difficulty);
    }
    if (!nullToAbsent || fsrsJson != null) {
      map['fsrs_json'] = Variable<String>(fsrsJson);
    }
    return map;
  }

  ReviewsCompanion toCompanion(bool nullToAbsent) {
    return ReviewsCompanion(
      id: Value(id),
      cardId: Value(cardId),
      rating: Value(rating),
      stateBefore: Value(stateBefore),
      stateAfter: Value(stateAfter),
      dueBefore: dueBefore == null && nullToAbsent
          ? const Value.absent()
          : Value(dueBefore),
      dueAfter: Value(dueAfter),
      reviewedAt: Value(reviewedAt),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      scheduledDays: Value(scheduledDays),
      elapsedDays: Value(elapsedDays),
      stability: stability == null && nullToAbsent
          ? const Value.absent()
          : Value(stability),
      difficulty: difficulty == null && nullToAbsent
          ? const Value.absent()
          : Value(difficulty),
      fsrsJson: fsrsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(fsrsJson),
    );
  }

  factory ReviewRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewRow(
      id: serializer.fromJson<String>(json['id']),
      cardId: serializer.fromJson<String>(json['cardId']),
      rating: serializer.fromJson<int>(json['rating']),
      stateBefore: serializer.fromJson<String>(json['stateBefore']),
      stateAfter: serializer.fromJson<String>(json['stateAfter']),
      dueBefore: serializer.fromJson<int?>(json['dueBefore']),
      dueAfter: serializer.fromJson<int>(json['dueAfter']),
      reviewedAt: serializer.fromJson<int>(json['reviewedAt']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      scheduledDays: serializer.fromJson<int>(json['scheduledDays']),
      elapsedDays: serializer.fromJson<int>(json['elapsedDays']),
      stability: serializer.fromJson<double?>(json['stability']),
      difficulty: serializer.fromJson<double?>(json['difficulty']),
      fsrsJson: serializer.fromJson<String?>(json['fsrsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'cardId': serializer.toJson<String>(cardId),
      'rating': serializer.toJson<int>(rating),
      'stateBefore': serializer.toJson<String>(stateBefore),
      'stateAfter': serializer.toJson<String>(stateAfter),
      'dueBefore': serializer.toJson<int?>(dueBefore),
      'dueAfter': serializer.toJson<int>(dueAfter),
      'reviewedAt': serializer.toJson<int>(reviewedAt),
      'durationMs': serializer.toJson<int?>(durationMs),
      'scheduledDays': serializer.toJson<int>(scheduledDays),
      'elapsedDays': serializer.toJson<int>(elapsedDays),
      'stability': serializer.toJson<double?>(stability),
      'difficulty': serializer.toJson<double?>(difficulty),
      'fsrsJson': serializer.toJson<String?>(fsrsJson),
    };
  }

  ReviewRow copyWith({
    String? id,
    String? cardId,
    int? rating,
    String? stateBefore,
    String? stateAfter,
    Value<int?> dueBefore = const Value.absent(),
    int? dueAfter,
    int? reviewedAt,
    Value<int?> durationMs = const Value.absent(),
    int? scheduledDays,
    int? elapsedDays,
    Value<double?> stability = const Value.absent(),
    Value<double?> difficulty = const Value.absent(),
    Value<String?> fsrsJson = const Value.absent(),
  }) => ReviewRow(
    id: id ?? this.id,
    cardId: cardId ?? this.cardId,
    rating: rating ?? this.rating,
    stateBefore: stateBefore ?? this.stateBefore,
    stateAfter: stateAfter ?? this.stateAfter,
    dueBefore: dueBefore.present ? dueBefore.value : this.dueBefore,
    dueAfter: dueAfter ?? this.dueAfter,
    reviewedAt: reviewedAt ?? this.reviewedAt,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    scheduledDays: scheduledDays ?? this.scheduledDays,
    elapsedDays: elapsedDays ?? this.elapsedDays,
    stability: stability.present ? stability.value : this.stability,
    difficulty: difficulty.present ? difficulty.value : this.difficulty,
    fsrsJson: fsrsJson.present ? fsrsJson.value : this.fsrsJson,
  );
  ReviewRow copyWithCompanion(ReviewsCompanion data) {
    return ReviewRow(
      id: data.id.present ? data.id.value : this.id,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      rating: data.rating.present ? data.rating.value : this.rating,
      stateBefore: data.stateBefore.present
          ? data.stateBefore.value
          : this.stateBefore,
      stateAfter: data.stateAfter.present
          ? data.stateAfter.value
          : this.stateAfter,
      dueBefore: data.dueBefore.present ? data.dueBefore.value : this.dueBefore,
      dueAfter: data.dueAfter.present ? data.dueAfter.value : this.dueAfter,
      reviewedAt: data.reviewedAt.present
          ? data.reviewedAt.value
          : this.reviewedAt,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      scheduledDays: data.scheduledDays.present
          ? data.scheduledDays.value
          : this.scheduledDays,
      elapsedDays: data.elapsedDays.present
          ? data.elapsedDays.value
          : this.elapsedDays,
      stability: data.stability.present ? data.stability.value : this.stability,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      fsrsJson: data.fsrsJson.present ? data.fsrsJson.value : this.fsrsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewRow(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('rating: $rating, ')
          ..write('stateBefore: $stateBefore, ')
          ..write('stateAfter: $stateAfter, ')
          ..write('dueBefore: $dueBefore, ')
          ..write('dueAfter: $dueAfter, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('durationMs: $durationMs, ')
          ..write('scheduledDays: $scheduledDays, ')
          ..write('elapsedDays: $elapsedDays, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('fsrsJson: $fsrsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    cardId,
    rating,
    stateBefore,
    stateAfter,
    dueBefore,
    dueAfter,
    reviewedAt,
    durationMs,
    scheduledDays,
    elapsedDays,
    stability,
    difficulty,
    fsrsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewRow &&
          other.id == this.id &&
          other.cardId == this.cardId &&
          other.rating == this.rating &&
          other.stateBefore == this.stateBefore &&
          other.stateAfter == this.stateAfter &&
          other.dueBefore == this.dueBefore &&
          other.dueAfter == this.dueAfter &&
          other.reviewedAt == this.reviewedAt &&
          other.durationMs == this.durationMs &&
          other.scheduledDays == this.scheduledDays &&
          other.elapsedDays == this.elapsedDays &&
          other.stability == this.stability &&
          other.difficulty == this.difficulty &&
          other.fsrsJson == this.fsrsJson);
}

class ReviewsCompanion extends UpdateCompanion<ReviewRow> {
  final Value<String> id;
  final Value<String> cardId;
  final Value<int> rating;
  final Value<String> stateBefore;
  final Value<String> stateAfter;
  final Value<int?> dueBefore;
  final Value<int> dueAfter;
  final Value<int> reviewedAt;
  final Value<int?> durationMs;
  final Value<int> scheduledDays;
  final Value<int> elapsedDays;
  final Value<double?> stability;
  final Value<double?> difficulty;
  final Value<String?> fsrsJson;
  final Value<int> rowid;
  const ReviewsCompanion({
    this.id = const Value.absent(),
    this.cardId = const Value.absent(),
    this.rating = const Value.absent(),
    this.stateBefore = const Value.absent(),
    this.stateAfter = const Value.absent(),
    this.dueBefore = const Value.absent(),
    this.dueAfter = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.scheduledDays = const Value.absent(),
    this.elapsedDays = const Value.absent(),
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.fsrsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReviewsCompanion.insert({
    required String id,
    required String cardId,
    required int rating,
    required String stateBefore,
    required String stateAfter,
    this.dueBefore = const Value.absent(),
    required int dueAfter,
    required int reviewedAt,
    this.durationMs = const Value.absent(),
    this.scheduledDays = const Value.absent(),
    this.elapsedDays = const Value.absent(),
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.fsrsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       cardId = Value(cardId),
       rating = Value(rating),
       stateBefore = Value(stateBefore),
       stateAfter = Value(stateAfter),
       dueAfter = Value(dueAfter),
       reviewedAt = Value(reviewedAt);
  static Insertable<ReviewRow> custom({
    Expression<String>? id,
    Expression<String>? cardId,
    Expression<int>? rating,
    Expression<String>? stateBefore,
    Expression<String>? stateAfter,
    Expression<int>? dueBefore,
    Expression<int>? dueAfter,
    Expression<int>? reviewedAt,
    Expression<int>? durationMs,
    Expression<int>? scheduledDays,
    Expression<int>? elapsedDays,
    Expression<double>? stability,
    Expression<double>? difficulty,
    Expression<String>? fsrsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardId != null) 'card_id': cardId,
      if (rating != null) 'rating': rating,
      if (stateBefore != null) 'state_before': stateBefore,
      if (stateAfter != null) 'state_after': stateAfter,
      if (dueBefore != null) 'due_before': dueBefore,
      if (dueAfter != null) 'due_after': dueAfter,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
      if (durationMs != null) 'duration_ms': durationMs,
      if (scheduledDays != null) 'scheduled_days': scheduledDays,
      if (elapsedDays != null) 'elapsed_days': elapsedDays,
      if (stability != null) 'stability': stability,
      if (difficulty != null) 'difficulty': difficulty,
      if (fsrsJson != null) 'fsrs_json': fsrsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReviewsCompanion copyWith({
    Value<String>? id,
    Value<String>? cardId,
    Value<int>? rating,
    Value<String>? stateBefore,
    Value<String>? stateAfter,
    Value<int?>? dueBefore,
    Value<int>? dueAfter,
    Value<int>? reviewedAt,
    Value<int?>? durationMs,
    Value<int>? scheduledDays,
    Value<int>? elapsedDays,
    Value<double?>? stability,
    Value<double?>? difficulty,
    Value<String?>? fsrsJson,
    Value<int>? rowid,
  }) {
    return ReviewsCompanion(
      id: id ?? this.id,
      cardId: cardId ?? this.cardId,
      rating: rating ?? this.rating,
      stateBefore: stateBefore ?? this.stateBefore,
      stateAfter: stateAfter ?? this.stateAfter,
      dueBefore: dueBefore ?? this.dueBefore,
      dueAfter: dueAfter ?? this.dueAfter,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      durationMs: durationMs ?? this.durationMs,
      scheduledDays: scheduledDays ?? this.scheduledDays,
      elapsedDays: elapsedDays ?? this.elapsedDays,
      stability: stability ?? this.stability,
      difficulty: difficulty ?? this.difficulty,
      fsrsJson: fsrsJson ?? this.fsrsJson,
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
    if (rating.present) {
      map['rating'] = Variable<int>(rating.value);
    }
    if (stateBefore.present) {
      map['state_before'] = Variable<String>(stateBefore.value);
    }
    if (stateAfter.present) {
      map['state_after'] = Variable<String>(stateAfter.value);
    }
    if (dueBefore.present) {
      map['due_before'] = Variable<int>(dueBefore.value);
    }
    if (dueAfter.present) {
      map['due_after'] = Variable<int>(dueAfter.value);
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<int>(reviewedAt.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (scheduledDays.present) {
      map['scheduled_days'] = Variable<int>(scheduledDays.value);
    }
    if (elapsedDays.present) {
      map['elapsed_days'] = Variable<int>(elapsedDays.value);
    }
    if (stability.present) {
      map['stability'] = Variable<double>(stability.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<double>(difficulty.value);
    }
    if (fsrsJson.present) {
      map['fsrs_json'] = Variable<String>(fsrsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewsCompanion(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('rating: $rating, ')
          ..write('stateBefore: $stateBefore, ')
          ..write('stateAfter: $stateAfter, ')
          ..write('dueBefore: $dueBefore, ')
          ..write('dueAfter: $dueAfter, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('durationMs: $durationMs, ')
          ..write('scheduledDays: $scheduledDays, ')
          ..write('elapsedDays: $elapsedDays, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('fsrsJson: $fsrsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MediaAssetsTable extends MediaAssets
    with TableInfo<$MediaAssetsTable, MediaAssetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MediaAssetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeMeta = const VerificationMeta('mime');
  @override
  late final GeneratedColumn<String> mime = GeneratedColumn<String>(
    'mime',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _relativePathMeta = const VerificationMeta(
    'relativePath',
  );
  @override
  late final GeneratedColumn<String> relativePath = GeneratedColumn<String>(
    'relative_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<int> bytes = GeneratedColumn<int>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refCountMeta = const VerificationMeta(
    'refCount',
  );
  @override
  late final GeneratedColumn<int> refCount = GeneratedColumn<int>(
    'ref_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sha256,
    kind,
    mime,
    relativePath,
    bytes,
    width,
    height,
    durationMs,
    refCount,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_assets';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaAssetRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('mime')) {
      context.handle(
        _mimeMeta,
        mime.isAcceptableOrUnknown(data['mime']!, _mimeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeMeta);
    }
    if (data.containsKey('relative_path')) {
      context.handle(
        _relativePathMeta,
        relativePath.isAcceptableOrUnknown(
          data['relative_path']!,
          _relativePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_relativePathMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('ref_count')) {
      context.handle(
        _refCountMeta,
        refCount.isAcceptableOrUnknown(data['ref_count']!, _refCountMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MediaAssetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaAssetRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      mime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime'],
      )!,
      relativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relative_path'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bytes'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      ),
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      refCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ref_count'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MediaAssetsTable createAlias(String alias) {
    return $MediaAssetsTable(attachedDatabase, alias);
  }
}

class MediaAssetRow extends DataClass implements Insertable<MediaAssetRow> {
  final String id;
  final String sha256;
  final String kind;
  final String mime;
  final String relativePath;
  final int bytes;
  final int? width;
  final int? height;
  final int? durationMs;
  final int refCount;
  final int createdAt;
  const MediaAssetRow({
    required this.id,
    required this.sha256,
    required this.kind,
    required this.mime,
    required this.relativePath,
    required this.bytes,
    this.width,
    this.height,
    this.durationMs,
    required this.refCount,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sha256'] = Variable<String>(sha256);
    map['kind'] = Variable<String>(kind);
    map['mime'] = Variable<String>(mime);
    map['relative_path'] = Variable<String>(relativePath);
    map['bytes'] = Variable<int>(bytes);
    if (!nullToAbsent || width != null) {
      map['width'] = Variable<int>(width);
    }
    if (!nullToAbsent || height != null) {
      map['height'] = Variable<int>(height);
    }
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    map['ref_count'] = Variable<int>(refCount);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  MediaAssetsCompanion toCompanion(bool nullToAbsent) {
    return MediaAssetsCompanion(
      id: Value(id),
      sha256: Value(sha256),
      kind: Value(kind),
      mime: Value(mime),
      relativePath: Value(relativePath),
      bytes: Value(bytes),
      width: width == null && nullToAbsent
          ? const Value.absent()
          : Value(width),
      height: height == null && nullToAbsent
          ? const Value.absent()
          : Value(height),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      refCount: Value(refCount),
      createdAt: Value(createdAt),
    );
  }

  factory MediaAssetRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaAssetRow(
      id: serializer.fromJson<String>(json['id']),
      sha256: serializer.fromJson<String>(json['sha256']),
      kind: serializer.fromJson<String>(json['kind']),
      mime: serializer.fromJson<String>(json['mime']),
      relativePath: serializer.fromJson<String>(json['relativePath']),
      bytes: serializer.fromJson<int>(json['bytes']),
      width: serializer.fromJson<int?>(json['width']),
      height: serializer.fromJson<int?>(json['height']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      refCount: serializer.fromJson<int>(json['refCount']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sha256': serializer.toJson<String>(sha256),
      'kind': serializer.toJson<String>(kind),
      'mime': serializer.toJson<String>(mime),
      'relativePath': serializer.toJson<String>(relativePath),
      'bytes': serializer.toJson<int>(bytes),
      'width': serializer.toJson<int?>(width),
      'height': serializer.toJson<int?>(height),
      'durationMs': serializer.toJson<int?>(durationMs),
      'refCount': serializer.toJson<int>(refCount),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  MediaAssetRow copyWith({
    String? id,
    String? sha256,
    String? kind,
    String? mime,
    String? relativePath,
    int? bytes,
    Value<int?> width = const Value.absent(),
    Value<int?> height = const Value.absent(),
    Value<int?> durationMs = const Value.absent(),
    int? refCount,
    int? createdAt,
  }) => MediaAssetRow(
    id: id ?? this.id,
    sha256: sha256 ?? this.sha256,
    kind: kind ?? this.kind,
    mime: mime ?? this.mime,
    relativePath: relativePath ?? this.relativePath,
    bytes: bytes ?? this.bytes,
    width: width.present ? width.value : this.width,
    height: height.present ? height.value : this.height,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    refCount: refCount ?? this.refCount,
    createdAt: createdAt ?? this.createdAt,
  );
  MediaAssetRow copyWithCompanion(MediaAssetsCompanion data) {
    return MediaAssetRow(
      id: data.id.present ? data.id.value : this.id,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      kind: data.kind.present ? data.kind.value : this.kind,
      mime: data.mime.present ? data.mime.value : this.mime,
      relativePath: data.relativePath.present
          ? data.relativePath.value
          : this.relativePath,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      refCount: data.refCount.present ? data.refCount.value : this.refCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaAssetRow(')
          ..write('id: $id, ')
          ..write('sha256: $sha256, ')
          ..write('kind: $kind, ')
          ..write('mime: $mime, ')
          ..write('relativePath: $relativePath, ')
          ..write('bytes: $bytes, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('durationMs: $durationMs, ')
          ..write('refCount: $refCount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sha256,
    kind,
    mime,
    relativePath,
    bytes,
    width,
    height,
    durationMs,
    refCount,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaAssetRow &&
          other.id == this.id &&
          other.sha256 == this.sha256 &&
          other.kind == this.kind &&
          other.mime == this.mime &&
          other.relativePath == this.relativePath &&
          other.bytes == this.bytes &&
          other.width == this.width &&
          other.height == this.height &&
          other.durationMs == this.durationMs &&
          other.refCount == this.refCount &&
          other.createdAt == this.createdAt);
}

class MediaAssetsCompanion extends UpdateCompanion<MediaAssetRow> {
  final Value<String> id;
  final Value<String> sha256;
  final Value<String> kind;
  final Value<String> mime;
  final Value<String> relativePath;
  final Value<int> bytes;
  final Value<int?> width;
  final Value<int?> height;
  final Value<int?> durationMs;
  final Value<int> refCount;
  final Value<int> createdAt;
  final Value<int> rowid;
  const MediaAssetsCompanion({
    this.id = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.kind = const Value.absent(),
    this.mime = const Value.absent(),
    this.relativePath = const Value.absent(),
    this.bytes = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.refCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MediaAssetsCompanion.insert({
    required String id,
    required String sha256,
    required String kind,
    required String mime,
    required String relativePath,
    required int bytes,
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.refCount = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sha256 = Value(sha256),
       kind = Value(kind),
       mime = Value(mime),
       relativePath = Value(relativePath),
       bytes = Value(bytes),
       createdAt = Value(createdAt);
  static Insertable<MediaAssetRow> custom({
    Expression<String>? id,
    Expression<String>? sha256,
    Expression<String>? kind,
    Expression<String>? mime,
    Expression<String>? relativePath,
    Expression<int>? bytes,
    Expression<int>? width,
    Expression<int>? height,
    Expression<int>? durationMs,
    Expression<int>? refCount,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sha256 != null) 'sha256': sha256,
      if (kind != null) 'kind': kind,
      if (mime != null) 'mime': mime,
      if (relativePath != null) 'relative_path': relativePath,
      if (bytes != null) 'bytes': bytes,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (durationMs != null) 'duration_ms': durationMs,
      if (refCount != null) 'ref_count': refCount,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MediaAssetsCompanion copyWith({
    Value<String>? id,
    Value<String>? sha256,
    Value<String>? kind,
    Value<String>? mime,
    Value<String>? relativePath,
    Value<int>? bytes,
    Value<int?>? width,
    Value<int?>? height,
    Value<int?>? durationMs,
    Value<int>? refCount,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return MediaAssetsCompanion(
      id: id ?? this.id,
      sha256: sha256 ?? this.sha256,
      kind: kind ?? this.kind,
      mime: mime ?? this.mime,
      relativePath: relativePath ?? this.relativePath,
      bytes: bytes ?? this.bytes,
      width: width ?? this.width,
      height: height ?? this.height,
      durationMs: durationMs ?? this.durationMs,
      refCount: refCount ?? this.refCount,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (mime.present) {
      map['mime'] = Variable<String>(mime.value);
    }
    if (relativePath.present) {
      map['relative_path'] = Variable<String>(relativePath.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<int>(bytes.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (refCount.present) {
      map['ref_count'] = Variable<int>(refCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaAssetsCompanion(')
          ..write('id: $id, ')
          ..write('sha256: $sha256, ')
          ..write('kind: $kind, ')
          ..write('mime: $mime, ')
          ..write('relativePath: $relativePath, ')
          ..write('bytes: $bytes, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('durationMs: $durationMs, ')
          ..write('refCount: $refCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NoteMediaTable extends NoteMedia
    with TableInfo<$NoteMediaTable, NoteMediaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteMediaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES notes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<String> mediaId = GeneratedColumn<String>(
    'media_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES media_assets (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [noteId, mediaId, role, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_media';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteMediaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {noteId, role};
  @override
  NoteMediaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteMediaRow(
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $NoteMediaTable createAlias(String alias) {
    return $NoteMediaTable(attachedDatabase, alias);
  }
}

class NoteMediaRow extends DataClass implements Insertable<NoteMediaRow> {
  final String noteId;
  final String mediaId;
  final String role;
  final int createdAt;
  const NoteMediaRow({
    required this.noteId,
    required this.mediaId,
    required this.role,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['note_id'] = Variable<String>(noteId);
    map['media_id'] = Variable<String>(mediaId);
    map['role'] = Variable<String>(role);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  NoteMediaCompanion toCompanion(bool nullToAbsent) {
    return NoteMediaCompanion(
      noteId: Value(noteId),
      mediaId: Value(mediaId),
      role: Value(role),
      createdAt: Value(createdAt),
    );
  }

  factory NoteMediaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteMediaRow(
      noteId: serializer.fromJson<String>(json['noteId']),
      mediaId: serializer.fromJson<String>(json['mediaId']),
      role: serializer.fromJson<String>(json['role']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'noteId': serializer.toJson<String>(noteId),
      'mediaId': serializer.toJson<String>(mediaId),
      'role': serializer.toJson<String>(role),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  NoteMediaRow copyWith({
    String? noteId,
    String? mediaId,
    String? role,
    int? createdAt,
  }) => NoteMediaRow(
    noteId: noteId ?? this.noteId,
    mediaId: mediaId ?? this.mediaId,
    role: role ?? this.role,
    createdAt: createdAt ?? this.createdAt,
  );
  NoteMediaRow copyWithCompanion(NoteMediaCompanion data) {
    return NoteMediaRow(
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      role: data.role.present ? data.role.value : this.role,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteMediaRow(')
          ..write('noteId: $noteId, ')
          ..write('mediaId: $mediaId, ')
          ..write('role: $role, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(noteId, mediaId, role, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteMediaRow &&
          other.noteId == this.noteId &&
          other.mediaId == this.mediaId &&
          other.role == this.role &&
          other.createdAt == this.createdAt);
}

class NoteMediaCompanion extends UpdateCompanion<NoteMediaRow> {
  final Value<String> noteId;
  final Value<String> mediaId;
  final Value<String> role;
  final Value<int> createdAt;
  final Value<int> rowid;
  const NoteMediaCompanion({
    this.noteId = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.role = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoteMediaCompanion.insert({
    required String noteId,
    required String mediaId,
    required String role,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : noteId = Value(noteId),
       mediaId = Value(mediaId),
       role = Value(role),
       createdAt = Value(createdAt);
  static Insertable<NoteMediaRow> custom({
    Expression<String>? noteId,
    Expression<String>? mediaId,
    Expression<String>? role,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (noteId != null) 'note_id': noteId,
      if (mediaId != null) 'media_id': mediaId,
      if (role != null) 'role': role,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoteMediaCompanion copyWith({
    Value<String>? noteId,
    Value<String>? mediaId,
    Value<String>? role,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return NoteMediaCompanion(
      noteId: noteId ?? this.noteId,
      mediaId: mediaId ?? this.mediaId,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (mediaId.present) {
      map['media_id'] = Variable<String>(mediaId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteMediaCompanion(')
          ..write('noteId: $noteId, ')
          ..write('mediaId: $mediaId, ')
          ..write('role: $role, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MediaJobsTable extends MediaJobs
    with TableInfo<$MediaJobsTable, MediaJobRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MediaJobsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES notes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
    'error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  @override
  late final GeneratedColumn<int> finishedAt = GeneratedColumn<int>(
    'finished_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    noteId,
    kind,
    status,
    progress,
    attempts,
    error,
    payloadJson,
    createdAt,
    startedAt,
    finishedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_jobs';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaJobRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('error')) {
      context.handle(
        _errorMeta,
        error.isAcceptableOrUnknown(data['error']!, _errorMeta),
      );
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MediaJobRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaJobRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progress'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      error: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error'],
      ),
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at'],
      ),
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}finished_at'],
      ),
    );
  }

  @override
  $MediaJobsTable createAlias(String alias) {
    return $MediaJobsTable(attachedDatabase, alias);
  }
}

class MediaJobRow extends DataClass implements Insertable<MediaJobRow> {
  final String id;
  final String? noteId;
  final String kind;
  final String status;
  final double progress;
  final int attempts;
  final String? error;
  final String payloadJson;
  final int createdAt;
  final int? startedAt;
  final int? finishedAt;
  const MediaJobRow({
    required this.id,
    this.noteId,
    required this.kind,
    required this.status,
    required this.progress,
    required this.attempts,
    this.error,
    required this.payloadJson,
    required this.createdAt,
    this.startedAt,
    this.finishedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || noteId != null) {
      map['note_id'] = Variable<String>(noteId);
    }
    map['kind'] = Variable<String>(kind);
    map['status'] = Variable<String>(status);
    map['progress'] = Variable<double>(progress);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    map['payload_json'] = Variable<String>(payloadJson);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || startedAt != null) {
      map['started_at'] = Variable<int>(startedAt);
    }
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<int>(finishedAt);
    }
    return map;
  }

  MediaJobsCompanion toCompanion(bool nullToAbsent) {
    return MediaJobsCompanion(
      id: Value(id),
      noteId: noteId == null && nullToAbsent
          ? const Value.absent()
          : Value(noteId),
      kind: Value(kind),
      status: Value(status),
      progress: Value(progress),
      attempts: Value(attempts),
      error: error == null && nullToAbsent
          ? const Value.absent()
          : Value(error),
      payloadJson: Value(payloadJson),
      createdAt: Value(createdAt),
      startedAt: startedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAt),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
    );
  }

  factory MediaJobRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaJobRow(
      id: serializer.fromJson<String>(json['id']),
      noteId: serializer.fromJson<String?>(json['noteId']),
      kind: serializer.fromJson<String>(json['kind']),
      status: serializer.fromJson<String>(json['status']),
      progress: serializer.fromJson<double>(json['progress']),
      attempts: serializer.fromJson<int>(json['attempts']),
      error: serializer.fromJson<String?>(json['error']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      startedAt: serializer.fromJson<int?>(json['startedAt']),
      finishedAt: serializer.fromJson<int?>(json['finishedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'noteId': serializer.toJson<String?>(noteId),
      'kind': serializer.toJson<String>(kind),
      'status': serializer.toJson<String>(status),
      'progress': serializer.toJson<double>(progress),
      'attempts': serializer.toJson<int>(attempts),
      'error': serializer.toJson<String?>(error),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'createdAt': serializer.toJson<int>(createdAt),
      'startedAt': serializer.toJson<int?>(startedAt),
      'finishedAt': serializer.toJson<int?>(finishedAt),
    };
  }

  MediaJobRow copyWith({
    String? id,
    Value<String?> noteId = const Value.absent(),
    String? kind,
    String? status,
    double? progress,
    int? attempts,
    Value<String?> error = const Value.absent(),
    String? payloadJson,
    int? createdAt,
    Value<int?> startedAt = const Value.absent(),
    Value<int?> finishedAt = const Value.absent(),
  }) => MediaJobRow(
    id: id ?? this.id,
    noteId: noteId.present ? noteId.value : this.noteId,
    kind: kind ?? this.kind,
    status: status ?? this.status,
    progress: progress ?? this.progress,
    attempts: attempts ?? this.attempts,
    error: error.present ? error.value : this.error,
    payloadJson: payloadJson ?? this.payloadJson,
    createdAt: createdAt ?? this.createdAt,
    startedAt: startedAt.present ? startedAt.value : this.startedAt,
    finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
  );
  MediaJobRow copyWithCompanion(MediaJobsCompanion data) {
    return MediaJobRow(
      id: data.id.present ? data.id.value : this.id,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      kind: data.kind.present ? data.kind.value : this.kind,
      status: data.status.present ? data.status.value : this.status,
      progress: data.progress.present ? data.progress.value : this.progress,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      error: data.error.present ? data.error.value : this.error,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaJobRow(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('kind: $kind, ')
          ..write('status: $status, ')
          ..write('progress: $progress, ')
          ..write('attempts: $attempts, ')
          ..write('error: $error, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    noteId,
    kind,
    status,
    progress,
    attempts,
    error,
    payloadJson,
    createdAt,
    startedAt,
    finishedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaJobRow &&
          other.id == this.id &&
          other.noteId == this.noteId &&
          other.kind == this.kind &&
          other.status == this.status &&
          other.progress == this.progress &&
          other.attempts == this.attempts &&
          other.error == this.error &&
          other.payloadJson == this.payloadJson &&
          other.createdAt == this.createdAt &&
          other.startedAt == this.startedAt &&
          other.finishedAt == this.finishedAt);
}

class MediaJobsCompanion extends UpdateCompanion<MediaJobRow> {
  final Value<String> id;
  final Value<String?> noteId;
  final Value<String> kind;
  final Value<String> status;
  final Value<double> progress;
  final Value<int> attempts;
  final Value<String?> error;
  final Value<String> payloadJson;
  final Value<int> createdAt;
  final Value<int?> startedAt;
  final Value<int?> finishedAt;
  final Value<int> rowid;
  const MediaJobsCompanion({
    this.id = const Value.absent(),
    this.noteId = const Value.absent(),
    this.kind = const Value.absent(),
    this.status = const Value.absent(),
    this.progress = const Value.absent(),
    this.attempts = const Value.absent(),
    this.error = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MediaJobsCompanion.insert({
    required String id,
    this.noteId = const Value.absent(),
    required String kind,
    this.status = const Value.absent(),
    this.progress = const Value.absent(),
    this.attempts = const Value.absent(),
    this.error = const Value.absent(),
    required String payloadJson,
    required int createdAt,
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       payloadJson = Value(payloadJson),
       createdAt = Value(createdAt);
  static Insertable<MediaJobRow> custom({
    Expression<String>? id,
    Expression<String>? noteId,
    Expression<String>? kind,
    Expression<String>? status,
    Expression<double>? progress,
    Expression<int>? attempts,
    Expression<String>? error,
    Expression<String>? payloadJson,
    Expression<int>? createdAt,
    Expression<int>? startedAt,
    Expression<int>? finishedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (noteId != null) 'note_id': noteId,
      if (kind != null) 'kind': kind,
      if (status != null) 'status': status,
      if (progress != null) 'progress': progress,
      if (attempts != null) 'attempts': attempts,
      if (error != null) 'error': error,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (createdAt != null) 'created_at': createdAt,
      if (startedAt != null) 'started_at': startedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MediaJobsCompanion copyWith({
    Value<String>? id,
    Value<String?>? noteId,
    Value<String>? kind,
    Value<String>? status,
    Value<double>? progress,
    Value<int>? attempts,
    Value<String?>? error,
    Value<String>? payloadJson,
    Value<int>? createdAt,
    Value<int?>? startedAt,
    Value<int?>? finishedAt,
    Value<int>? rowid,
  }) {
    return MediaJobsCompanion(
      id: id ?? this.id,
      noteId: noteId ?? this.noteId,
      kind: kind ?? this.kind,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      attempts: attempts ?? this.attempts,
      error: error ?? this.error,
      payloadJson: payloadJson ?? this.payloadJson,
      createdAt: createdAt ?? this.createdAt,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<int>(finishedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaJobsCompanion(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('kind: $kind, ')
          ..write('status: $status, ')
          ..write('progress: $progress, ')
          ..write('attempts: $attempts, ')
          ..write('error: $error, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedFiltersTable extends SavedFilters
    with TableInfo<$SavedFiltersTable, SavedFilterRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedFiltersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _queryJsonMeta = const VerificationMeta(
    'queryJson',
  );
  @override
  late final GeneratedColumn<String> queryJson = GeneratedColumn<String>(
    'query_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    queryJson,
    sortOrder,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_filters';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedFilterRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('query_json')) {
      context.handle(
        _queryJsonMeta,
        queryJson.isAcceptableOrUnknown(data['query_json']!, _queryJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_queryJsonMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedFilterRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedFilterRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      queryJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}query_json'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SavedFiltersTable createAlias(String alias) {
    return $SavedFiltersTable(attachedDatabase, alias);
  }
}

class SavedFilterRow extends DataClass implements Insertable<SavedFilterRow> {
  final String id;
  final String name;
  final String queryJson;
  final int sortOrder;
  final int createdAt;
  const SavedFilterRow({
    required this.id,
    required this.name,
    required this.queryJson,
    required this.sortOrder,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['query_json'] = Variable<String>(queryJson);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  SavedFiltersCompanion toCompanion(bool nullToAbsent) {
    return SavedFiltersCompanion(
      id: Value(id),
      name: Value(name),
      queryJson: Value(queryJson),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
    );
  }

  factory SavedFilterRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedFilterRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      queryJson: serializer.fromJson<String>(json['queryJson']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'queryJson': serializer.toJson<String>(queryJson),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  SavedFilterRow copyWith({
    String? id,
    String? name,
    String? queryJson,
    int? sortOrder,
    int? createdAt,
  }) => SavedFilterRow(
    id: id ?? this.id,
    name: name ?? this.name,
    queryJson: queryJson ?? this.queryJson,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
  );
  SavedFilterRow copyWithCompanion(SavedFiltersCompanion data) {
    return SavedFilterRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      queryJson: data.queryJson.present ? data.queryJson.value : this.queryJson,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedFilterRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('queryJson: $queryJson, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, queryJson, sortOrder, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedFilterRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.queryJson == this.queryJson &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt);
}

class SavedFiltersCompanion extends UpdateCompanion<SavedFilterRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> queryJson;
  final Value<int> sortOrder;
  final Value<int> createdAt;
  final Value<int> rowid;
  const SavedFiltersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.queryJson = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedFiltersCompanion.insert({
    required String id,
    required String name,
    required String queryJson,
    this.sortOrder = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       queryJson = Value(queryJson),
       createdAt = Value(createdAt);
  static Insertable<SavedFilterRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? queryJson,
    Expression<int>? sortOrder,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (queryJson != null) 'query_json': queryJson,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedFiltersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? queryJson,
    Value<int>? sortOrder,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return SavedFiltersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      queryJson: queryJson ?? this.queryJson,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (queryJson.present) {
      map['query_json'] = Variable<String>(queryJson.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedFiltersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('queryJson: $queryJson, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AiProfilesTable extends AiProfiles
    with TableInfo<$AiProfilesTable, AiProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AiProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _providerMeta = const VerificationMeta(
    'provider',
  );
  @override
  late final GeneratedColumn<String> provider = GeneratedColumn<String>(
    'provider',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseUrlMeta = const VerificationMeta(
    'baseUrl',
  );
  @override
  late final GeneratedColumn<String> baseUrl = GeneratedColumn<String>(
    'base_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keyRefMeta = const VerificationMeta('keyRef');
  @override
  late final GeneratedColumn<String> keyRef = GeneratedColumn<String>(
    'key_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paramsJsonMeta = const VerificationMeta(
    'paramsJson',
  );
  @override
  late final GeneratedColumn<String> paramsJson = GeneratedColumn<String>(
    'params_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    provider,
    baseUrl,
    model,
    keyRef,
    paramsJson,
    enabled,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ai_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<AiProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('provider')) {
      context.handle(
        _providerMeta,
        provider.isAcceptableOrUnknown(data['provider']!, _providerMeta),
      );
    } else if (isInserting) {
      context.missing(_providerMeta);
    }
    if (data.containsKey('base_url')) {
      context.handle(
        _baseUrlMeta,
        baseUrl.isAcceptableOrUnknown(data['base_url']!, _baseUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_baseUrlMeta);
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    } else if (isInserting) {
      context.missing(_modelMeta);
    }
    if (data.containsKey('key_ref')) {
      context.handle(
        _keyRefMeta,
        keyRef.isAcceptableOrUnknown(data['key_ref']!, _keyRefMeta),
      );
    }
    if (data.containsKey('params_json')) {
      context.handle(
        _paramsJsonMeta,
        paramsJson.isAcceptableOrUnknown(data['params_json']!, _paramsJsonMeta),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AiProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AiProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      provider: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider'],
      )!,
      baseUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_url'],
      )!,
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      )!,
      keyRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key_ref'],
      ),
      paramsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}params_json'],
      ),
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AiProfilesTable createAlias(String alias) {
    return $AiProfilesTable(attachedDatabase, alias);
  }
}

class AiProfileRow extends DataClass implements Insertable<AiProfileRow> {
  final String id;
  final String name;
  final String provider;
  final String baseUrl;
  final String model;
  final String? keyRef;
  final String? paramsJson;
  final bool enabled;
  final int createdAt;
  final int updatedAt;
  const AiProfileRow({
    required this.id,
    required this.name,
    required this.provider,
    required this.baseUrl,
    required this.model,
    this.keyRef,
    this.paramsJson,
    required this.enabled,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['provider'] = Variable<String>(provider);
    map['base_url'] = Variable<String>(baseUrl);
    map['model'] = Variable<String>(model);
    if (!nullToAbsent || keyRef != null) {
      map['key_ref'] = Variable<String>(keyRef);
    }
    if (!nullToAbsent || paramsJson != null) {
      map['params_json'] = Variable<String>(paramsJson);
    }
    map['enabled'] = Variable<bool>(enabled);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AiProfilesCompanion toCompanion(bool nullToAbsent) {
    return AiProfilesCompanion(
      id: Value(id),
      name: Value(name),
      provider: Value(provider),
      baseUrl: Value(baseUrl),
      model: Value(model),
      keyRef: keyRef == null && nullToAbsent
          ? const Value.absent()
          : Value(keyRef),
      paramsJson: paramsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(paramsJson),
      enabled: Value(enabled),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AiProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AiProfileRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      provider: serializer.fromJson<String>(json['provider']),
      baseUrl: serializer.fromJson<String>(json['baseUrl']),
      model: serializer.fromJson<String>(json['model']),
      keyRef: serializer.fromJson<String?>(json['keyRef']),
      paramsJson: serializer.fromJson<String?>(json['paramsJson']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'provider': serializer.toJson<String>(provider),
      'baseUrl': serializer.toJson<String>(baseUrl),
      'model': serializer.toJson<String>(model),
      'keyRef': serializer.toJson<String?>(keyRef),
      'paramsJson': serializer.toJson<String?>(paramsJson),
      'enabled': serializer.toJson<bool>(enabled),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  AiProfileRow copyWith({
    String? id,
    String? name,
    String? provider,
    String? baseUrl,
    String? model,
    Value<String?> keyRef = const Value.absent(),
    Value<String?> paramsJson = const Value.absent(),
    bool? enabled,
    int? createdAt,
    int? updatedAt,
  }) => AiProfileRow(
    id: id ?? this.id,
    name: name ?? this.name,
    provider: provider ?? this.provider,
    baseUrl: baseUrl ?? this.baseUrl,
    model: model ?? this.model,
    keyRef: keyRef.present ? keyRef.value : this.keyRef,
    paramsJson: paramsJson.present ? paramsJson.value : this.paramsJson,
    enabled: enabled ?? this.enabled,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AiProfileRow copyWithCompanion(AiProfilesCompanion data) {
    return AiProfileRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      provider: data.provider.present ? data.provider.value : this.provider,
      baseUrl: data.baseUrl.present ? data.baseUrl.value : this.baseUrl,
      model: data.model.present ? data.model.value : this.model,
      keyRef: data.keyRef.present ? data.keyRef.value : this.keyRef,
      paramsJson: data.paramsJson.present
          ? data.paramsJson.value
          : this.paramsJson,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AiProfileRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('provider: $provider, ')
          ..write('baseUrl: $baseUrl, ')
          ..write('model: $model, ')
          ..write('keyRef: $keyRef, ')
          ..write('paramsJson: $paramsJson, ')
          ..write('enabled: $enabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    provider,
    baseUrl,
    model,
    keyRef,
    paramsJson,
    enabled,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AiProfileRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.provider == this.provider &&
          other.baseUrl == this.baseUrl &&
          other.model == this.model &&
          other.keyRef == this.keyRef &&
          other.paramsJson == this.paramsJson &&
          other.enabled == this.enabled &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AiProfilesCompanion extends UpdateCompanion<AiProfileRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> provider;
  final Value<String> baseUrl;
  final Value<String> model;
  final Value<String?> keyRef;
  final Value<String?> paramsJson;
  final Value<bool> enabled;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const AiProfilesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.provider = const Value.absent(),
    this.baseUrl = const Value.absent(),
    this.model = const Value.absent(),
    this.keyRef = const Value.absent(),
    this.paramsJson = const Value.absent(),
    this.enabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AiProfilesCompanion.insert({
    required String id,
    required String name,
    required String provider,
    required String baseUrl,
    required String model,
    this.keyRef = const Value.absent(),
    this.paramsJson = const Value.absent(),
    this.enabled = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       provider = Value(provider),
       baseUrl = Value(baseUrl),
       model = Value(model),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AiProfileRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? provider,
    Expression<String>? baseUrl,
    Expression<String>? model,
    Expression<String>? keyRef,
    Expression<String>? paramsJson,
    Expression<bool>? enabled,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (provider != null) 'provider': provider,
      if (baseUrl != null) 'base_url': baseUrl,
      if (model != null) 'model': model,
      if (keyRef != null) 'key_ref': keyRef,
      if (paramsJson != null) 'params_json': paramsJson,
      if (enabled != null) 'enabled': enabled,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AiProfilesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? provider,
    Value<String>? baseUrl,
    Value<String>? model,
    Value<String?>? keyRef,
    Value<String?>? paramsJson,
    Value<bool>? enabled,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return AiProfilesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      provider: provider ?? this.provider,
      baseUrl: baseUrl ?? this.baseUrl,
      model: model ?? this.model,
      keyRef: keyRef ?? this.keyRef,
      paramsJson: paramsJson ?? this.paramsJson,
      enabled: enabled ?? this.enabled,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (provider.present) {
      map['provider'] = Variable<String>(provider.value);
    }
    if (baseUrl.present) {
      map['base_url'] = Variable<String>(baseUrl.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (keyRef.present) {
      map['key_ref'] = Variable<String>(keyRef.value);
    }
    if (paramsJson.present) {
      map['params_json'] = Variable<String>(paramsJson.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AiProfilesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('provider: $provider, ')
          ..write('baseUrl: $baseUrl, ')
          ..write('model: $model, ')
          ..write('keyRef: $keyRef, ')
          ..write('paramsJson: $paramsJson, ')
          ..write('enabled: $enabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AiThreadsTable extends AiThreads
    with TableInfo<$AiThreadsTable, AiThreadRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AiThreadsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _episodeIdMeta = const VerificationMeta(
    'episodeId',
  );
  @override
  late final GeneratedColumn<String> episodeId = GeneratedColumn<String>(
    'episode_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES library_episodes (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _lineIdMeta = const VerificationMeta('lineId');
  @override
  late final GeneratedColumn<int> lineId = GeneratedColumn<int>(
    'line_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES subtitle_lines (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    episodeId,
    lineId,
    action,
    title,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ai_threads';
  @override
  VerificationContext validateIntegrity(
    Insertable<AiThreadRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('episode_id')) {
      context.handle(
        _episodeIdMeta,
        episodeId.isAcceptableOrUnknown(data['episode_id']!, _episodeIdMeta),
      );
    }
    if (data.containsKey('line_id')) {
      context.handle(
        _lineIdMeta,
        lineId.isAcceptableOrUnknown(data['line_id']!, _lineIdMeta),
      );
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AiThreadRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AiThreadRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      episodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}episode_id'],
      ),
      lineId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line_id'],
      ),
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AiThreadsTable createAlias(String alias) {
    return $AiThreadsTable(attachedDatabase, alias);
  }
}

class AiThreadRow extends DataClass implements Insertable<AiThreadRow> {
  final String id;
  final String? episodeId;
  final int? lineId;
  final String? action;
  final String? title;
  final int createdAt;
  final int updatedAt;
  const AiThreadRow({
    required this.id,
    this.episodeId,
    this.lineId,
    this.action,
    this.title,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || episodeId != null) {
      map['episode_id'] = Variable<String>(episodeId);
    }
    if (!nullToAbsent || lineId != null) {
      map['line_id'] = Variable<int>(lineId);
    }
    if (!nullToAbsent || action != null) {
      map['action'] = Variable<String>(action);
    }
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AiThreadsCompanion toCompanion(bool nullToAbsent) {
    return AiThreadsCompanion(
      id: Value(id),
      episodeId: episodeId == null && nullToAbsent
          ? const Value.absent()
          : Value(episodeId),
      lineId: lineId == null && nullToAbsent
          ? const Value.absent()
          : Value(lineId),
      action: action == null && nullToAbsent
          ? const Value.absent()
          : Value(action),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AiThreadRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AiThreadRow(
      id: serializer.fromJson<String>(json['id']),
      episodeId: serializer.fromJson<String?>(json['episodeId']),
      lineId: serializer.fromJson<int?>(json['lineId']),
      action: serializer.fromJson<String?>(json['action']),
      title: serializer.fromJson<String?>(json['title']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'episodeId': serializer.toJson<String?>(episodeId),
      'lineId': serializer.toJson<int?>(lineId),
      'action': serializer.toJson<String?>(action),
      'title': serializer.toJson<String?>(title),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  AiThreadRow copyWith({
    String? id,
    Value<String?> episodeId = const Value.absent(),
    Value<int?> lineId = const Value.absent(),
    Value<String?> action = const Value.absent(),
    Value<String?> title = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => AiThreadRow(
    id: id ?? this.id,
    episodeId: episodeId.present ? episodeId.value : this.episodeId,
    lineId: lineId.present ? lineId.value : this.lineId,
    action: action.present ? action.value : this.action,
    title: title.present ? title.value : this.title,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AiThreadRow copyWithCompanion(AiThreadsCompanion data) {
    return AiThreadRow(
      id: data.id.present ? data.id.value : this.id,
      episodeId: data.episodeId.present ? data.episodeId.value : this.episodeId,
      lineId: data.lineId.present ? data.lineId.value : this.lineId,
      action: data.action.present ? data.action.value : this.action,
      title: data.title.present ? data.title.value : this.title,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AiThreadRow(')
          ..write('id: $id, ')
          ..write('episodeId: $episodeId, ')
          ..write('lineId: $lineId, ')
          ..write('action: $action, ')
          ..write('title: $title, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, episodeId, lineId, action, title, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AiThreadRow &&
          other.id == this.id &&
          other.episodeId == this.episodeId &&
          other.lineId == this.lineId &&
          other.action == this.action &&
          other.title == this.title &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AiThreadsCompanion extends UpdateCompanion<AiThreadRow> {
  final Value<String> id;
  final Value<String?> episodeId;
  final Value<int?> lineId;
  final Value<String?> action;
  final Value<String?> title;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const AiThreadsCompanion({
    this.id = const Value.absent(),
    this.episodeId = const Value.absent(),
    this.lineId = const Value.absent(),
    this.action = const Value.absent(),
    this.title = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AiThreadsCompanion.insert({
    required String id,
    this.episodeId = const Value.absent(),
    this.lineId = const Value.absent(),
    this.action = const Value.absent(),
    this.title = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AiThreadRow> custom({
    Expression<String>? id,
    Expression<String>? episodeId,
    Expression<int>? lineId,
    Expression<String>? action,
    Expression<String>? title,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (episodeId != null) 'episode_id': episodeId,
      if (lineId != null) 'line_id': lineId,
      if (action != null) 'action': action,
      if (title != null) 'title': title,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AiThreadsCompanion copyWith({
    Value<String>? id,
    Value<String?>? episodeId,
    Value<int?>? lineId,
    Value<String?>? action,
    Value<String?>? title,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return AiThreadsCompanion(
      id: id ?? this.id,
      episodeId: episodeId ?? this.episodeId,
      lineId: lineId ?? this.lineId,
      action: action ?? this.action,
      title: title ?? this.title,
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
    if (episodeId.present) {
      map['episode_id'] = Variable<String>(episodeId.value);
    }
    if (lineId.present) {
      map['line_id'] = Variable<int>(lineId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AiThreadsCompanion(')
          ..write('id: $id, ')
          ..write('episodeId: $episodeId, ')
          ..write('lineId: $lineId, ')
          ..write('action: $action, ')
          ..write('title: $title, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AiMessagesTable extends AiMessages
    with TableInfo<$AiMessagesTable, AiMessageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AiMessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _threadIdMeta = const VerificationMeta(
    'threadId',
  );
  @override
  late final GeneratedColumn<String> threadId = GeneratedColumn<String>(
    'thread_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ai_threads (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _usageJsonMeta = const VerificationMeta(
    'usageJson',
  );
  @override
  late final GeneratedColumn<String> usageJson = GeneratedColumn<String>(
    'usage_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    threadId,
    role,
    content,
    model,
    usageJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ai_messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<AiMessageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('thread_id')) {
      context.handle(
        _threadIdMeta,
        threadId.isAcceptableOrUnknown(data['thread_id']!, _threadIdMeta),
      );
    } else if (isInserting) {
      context.missing(_threadIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    }
    if (data.containsKey('usage_json')) {
      context.handle(
        _usageJsonMeta,
        usageJson.isAcceptableOrUnknown(data['usage_json']!, _usageJsonMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AiMessageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AiMessageRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      threadId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thread_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      ),
      usageJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usage_json'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AiMessagesTable createAlias(String alias) {
    return $AiMessagesTable(attachedDatabase, alias);
  }
}

class AiMessageRow extends DataClass implements Insertable<AiMessageRow> {
  final String id;
  final String threadId;
  final String role;
  final String content;
  final String? model;
  final String? usageJson;
  final int createdAt;
  const AiMessageRow({
    required this.id,
    required this.threadId,
    required this.role,
    required this.content,
    this.model,
    this.usageJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['thread_id'] = Variable<String>(threadId);
    map['role'] = Variable<String>(role);
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || model != null) {
      map['model'] = Variable<String>(model);
    }
    if (!nullToAbsent || usageJson != null) {
      map['usage_json'] = Variable<String>(usageJson);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  AiMessagesCompanion toCompanion(bool nullToAbsent) {
    return AiMessagesCompanion(
      id: Value(id),
      threadId: Value(threadId),
      role: Value(role),
      content: Value(content),
      model: model == null && nullToAbsent
          ? const Value.absent()
          : Value(model),
      usageJson: usageJson == null && nullToAbsent
          ? const Value.absent()
          : Value(usageJson),
      createdAt: Value(createdAt),
    );
  }

  factory AiMessageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AiMessageRow(
      id: serializer.fromJson<String>(json['id']),
      threadId: serializer.fromJson<String>(json['threadId']),
      role: serializer.fromJson<String>(json['role']),
      content: serializer.fromJson<String>(json['content']),
      model: serializer.fromJson<String?>(json['model']),
      usageJson: serializer.fromJson<String?>(json['usageJson']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'threadId': serializer.toJson<String>(threadId),
      'role': serializer.toJson<String>(role),
      'content': serializer.toJson<String>(content),
      'model': serializer.toJson<String?>(model),
      'usageJson': serializer.toJson<String?>(usageJson),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  AiMessageRow copyWith({
    String? id,
    String? threadId,
    String? role,
    String? content,
    Value<String?> model = const Value.absent(),
    Value<String?> usageJson = const Value.absent(),
    int? createdAt,
  }) => AiMessageRow(
    id: id ?? this.id,
    threadId: threadId ?? this.threadId,
    role: role ?? this.role,
    content: content ?? this.content,
    model: model.present ? model.value : this.model,
    usageJson: usageJson.present ? usageJson.value : this.usageJson,
    createdAt: createdAt ?? this.createdAt,
  );
  AiMessageRow copyWithCompanion(AiMessagesCompanion data) {
    return AiMessageRow(
      id: data.id.present ? data.id.value : this.id,
      threadId: data.threadId.present ? data.threadId.value : this.threadId,
      role: data.role.present ? data.role.value : this.role,
      content: data.content.present ? data.content.value : this.content,
      model: data.model.present ? data.model.value : this.model,
      usageJson: data.usageJson.present ? data.usageJson.value : this.usageJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AiMessageRow(')
          ..write('id: $id, ')
          ..write('threadId: $threadId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('model: $model, ')
          ..write('usageJson: $usageJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, threadId, role, content, model, usageJson, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AiMessageRow &&
          other.id == this.id &&
          other.threadId == this.threadId &&
          other.role == this.role &&
          other.content == this.content &&
          other.model == this.model &&
          other.usageJson == this.usageJson &&
          other.createdAt == this.createdAt);
}

class AiMessagesCompanion extends UpdateCompanion<AiMessageRow> {
  final Value<String> id;
  final Value<String> threadId;
  final Value<String> role;
  final Value<String> content;
  final Value<String?> model;
  final Value<String?> usageJson;
  final Value<int> createdAt;
  final Value<int> rowid;
  const AiMessagesCompanion({
    this.id = const Value.absent(),
    this.threadId = const Value.absent(),
    this.role = const Value.absent(),
    this.content = const Value.absent(),
    this.model = const Value.absent(),
    this.usageJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AiMessagesCompanion.insert({
    required String id,
    required String threadId,
    required String role,
    required String content,
    this.model = const Value.absent(),
    this.usageJson = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       threadId = Value(threadId),
       role = Value(role),
       content = Value(content),
       createdAt = Value(createdAt);
  static Insertable<AiMessageRow> custom({
    Expression<String>? id,
    Expression<String>? threadId,
    Expression<String>? role,
    Expression<String>? content,
    Expression<String>? model,
    Expression<String>? usageJson,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (threadId != null) 'thread_id': threadId,
      if (role != null) 'role': role,
      if (content != null) 'content': content,
      if (model != null) 'model': model,
      if (usageJson != null) 'usage_json': usageJson,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AiMessagesCompanion copyWith({
    Value<String>? id,
    Value<String>? threadId,
    Value<String>? role,
    Value<String>? content,
    Value<String?>? model,
    Value<String?>? usageJson,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return AiMessagesCompanion(
      id: id ?? this.id,
      threadId: threadId ?? this.threadId,
      role: role ?? this.role,
      content: content ?? this.content,
      model: model ?? this.model,
      usageJson: usageJson ?? this.usageJson,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (threadId.present) {
      map['thread_id'] = Variable<String>(threadId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (usageJson.present) {
      map['usage_json'] = Variable<String>(usageJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AiMessagesCompanion(')
          ..write('id: $id, ')
          ..write('threadId: $threadId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('model: $model, ')
          ..write('usageJson: $usageJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AiCacheTable extends AiCache with TableInfo<$AiCacheTable, AiCacheRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AiCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cacheKeyMeta = const VerificationMeta(
    'cacheKey',
  );
  @override
  late final GeneratedColumn<String> cacheKey = GeneratedColumn<String>(
    'cache_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _responseMeta = const VerificationMeta(
    'response',
  );
  @override
  late final GeneratedColumn<String> response = GeneratedColumn<String>(
    'response',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<int> expiresAt = GeneratedColumn<int>(
    'expires_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    cacheKey,
    response,
    createdAt,
    expiresAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ai_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<AiCacheRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cache_key')) {
      context.handle(
        _cacheKeyMeta,
        cacheKey.isAcceptableOrUnknown(data['cache_key']!, _cacheKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_cacheKeyMeta);
    }
    if (data.containsKey('response')) {
      context.handle(
        _responseMeta,
        response.isAcceptableOrUnknown(data['response']!, _responseMeta),
      );
    } else if (isInserting) {
      context.missing(_responseMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cacheKey};
  @override
  AiCacheRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AiCacheRow(
      cacheKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cache_key'],
      )!,
      response: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}response'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expires_at'],
      ),
    );
  }

  @override
  $AiCacheTable createAlias(String alias) {
    return $AiCacheTable(attachedDatabase, alias);
  }
}

class AiCacheRow extends DataClass implements Insertable<AiCacheRow> {
  final String cacheKey;
  final String response;
  final int createdAt;
  final int? expiresAt;
  const AiCacheRow({
    required this.cacheKey,
    required this.response,
    required this.createdAt,
    this.expiresAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cache_key'] = Variable<String>(cacheKey);
    map['response'] = Variable<String>(response);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || expiresAt != null) {
      map['expires_at'] = Variable<int>(expiresAt);
    }
    return map;
  }

  AiCacheCompanion toCompanion(bool nullToAbsent) {
    return AiCacheCompanion(
      cacheKey: Value(cacheKey),
      response: Value(response),
      createdAt: Value(createdAt),
      expiresAt: expiresAt == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresAt),
    );
  }

  factory AiCacheRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AiCacheRow(
      cacheKey: serializer.fromJson<String>(json['cacheKey']),
      response: serializer.fromJson<String>(json['response']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      expiresAt: serializer.fromJson<int?>(json['expiresAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cacheKey': serializer.toJson<String>(cacheKey),
      'response': serializer.toJson<String>(response),
      'createdAt': serializer.toJson<int>(createdAt),
      'expiresAt': serializer.toJson<int?>(expiresAt),
    };
  }

  AiCacheRow copyWith({
    String? cacheKey,
    String? response,
    int? createdAt,
    Value<int?> expiresAt = const Value.absent(),
  }) => AiCacheRow(
    cacheKey: cacheKey ?? this.cacheKey,
    response: response ?? this.response,
    createdAt: createdAt ?? this.createdAt,
    expiresAt: expiresAt.present ? expiresAt.value : this.expiresAt,
  );
  AiCacheRow copyWithCompanion(AiCacheCompanion data) {
    return AiCacheRow(
      cacheKey: data.cacheKey.present ? data.cacheKey.value : this.cacheKey,
      response: data.response.present ? data.response.value : this.response,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AiCacheRow(')
          ..write('cacheKey: $cacheKey, ')
          ..write('response: $response, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(cacheKey, response, createdAt, expiresAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AiCacheRow &&
          other.cacheKey == this.cacheKey &&
          other.response == this.response &&
          other.createdAt == this.createdAt &&
          other.expiresAt == this.expiresAt);
}

class AiCacheCompanion extends UpdateCompanion<AiCacheRow> {
  final Value<String> cacheKey;
  final Value<String> response;
  final Value<int> createdAt;
  final Value<int?> expiresAt;
  final Value<int> rowid;
  const AiCacheCompanion({
    this.cacheKey = const Value.absent(),
    this.response = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AiCacheCompanion.insert({
    required String cacheKey,
    required String response,
    required int createdAt,
    this.expiresAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : cacheKey = Value(cacheKey),
       response = Value(response),
       createdAt = Value(createdAt);
  static Insertable<AiCacheRow> custom({
    Expression<String>? cacheKey,
    Expression<String>? response,
    Expression<int>? createdAt,
    Expression<int>? expiresAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cacheKey != null) 'cache_key': cacheKey,
      if (response != null) 'response': response,
      if (createdAt != null) 'created_at': createdAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AiCacheCompanion copyWith({
    Value<String>? cacheKey,
    Value<String>? response,
    Value<int>? createdAt,
    Value<int?>? expiresAt,
    Value<int>? rowid,
  }) {
    return AiCacheCompanion(
      cacheKey: cacheKey ?? this.cacheKey,
      response: response ?? this.response,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cacheKey.present) {
      map['cache_key'] = Variable<String>(cacheKey.value);
    }
    if (response.present) {
      map['response'] = Variable<String>(response.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<int>(expiresAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AiCacheCompanion(')
          ..write('cacheKey: $cacheKey, ')
          ..write('response: $response, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WordNotesTable extends WordNotes
    with TableInfo<$WordNotesTable, WordNoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expressionMeta = const VerificationMeta(
    'expression',
  );
  @override
  late final GeneratedColumn<String> expression = GeneratedColumn<String>(
    'expression',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readingMeta = const VerificationMeta(
    'reading',
  );
  @override
  late final GeneratedColumn<String> reading = GeneratedColumn<String>(
    'reading',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dictionarySourceMeta = const VerificationMeta(
    'dictionarySource',
  );
  @override
  late final GeneratedColumn<String> dictionarySource = GeneratedColumn<String>(
    'dictionary_source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  static const VerificationMeta _aiActionMeta = const VerificationMeta(
    'aiAction',
  );
  @override
  late final GeneratedColumn<String> aiAction = GeneratedColumn<String>(
    'ai_action',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiProfileIdMeta = const VerificationMeta(
    'aiProfileId',
  );
  @override
  late final GeneratedColumn<String> aiProfileId = GeneratedColumn<String>(
    'ai_profile_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiContextMeta = const VerificationMeta(
    'aiContext',
  );
  @override
  late final GeneratedColumn<String> aiContext = GeneratedColumn<String>(
    'ai_context',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    expression,
    reading,
    dictionarySource,
    title,
    body,
    origin,
    aiAction,
    aiProfileId,
    aiContext,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'word_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<WordNoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('expression')) {
      context.handle(
        _expressionMeta,
        expression.isAcceptableOrUnknown(data['expression']!, _expressionMeta),
      );
    } else if (isInserting) {
      context.missing(_expressionMeta);
    }
    if (data.containsKey('reading')) {
      context.handle(
        _readingMeta,
        reading.isAcceptableOrUnknown(data['reading']!, _readingMeta),
      );
    }
    if (data.containsKey('dictionary_source')) {
      context.handle(
        _dictionarySourceMeta,
        dictionarySource.isAcceptableOrUnknown(
          data['dictionary_source']!,
          _dictionarySourceMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('ai_action')) {
      context.handle(
        _aiActionMeta,
        aiAction.isAcceptableOrUnknown(data['ai_action']!, _aiActionMeta),
      );
    }
    if (data.containsKey('ai_profile_id')) {
      context.handle(
        _aiProfileIdMeta,
        aiProfileId.isAcceptableOrUnknown(
          data['ai_profile_id']!,
          _aiProfileIdMeta,
        ),
      );
    }
    if (data.containsKey('ai_context')) {
      context.handle(
        _aiContextMeta,
        aiContext.isAcceptableOrUnknown(data['ai_context']!, _aiContextMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WordNoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordNoteRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      expression: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expression'],
      )!,
      reading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading'],
      ),
      dictionarySource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dictionary_source'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      )!,
      aiAction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_action'],
      ),
      aiProfileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_profile_id'],
      ),
      aiContext: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_context'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WordNotesTable createAlias(String alias) {
    return $WordNotesTable(attachedDatabase, alias);
  }
}

class WordNoteRow extends DataClass implements Insertable<WordNoteRow> {
  final String id;
  final String expression;
  final String? reading;
  final String? dictionarySource;
  final String? title;
  final String body;
  final String origin;
  final String? aiAction;
  final String? aiProfileId;
  final String? aiContext;
  final int createdAt;
  final int updatedAt;
  const WordNoteRow({
    required this.id,
    required this.expression,
    this.reading,
    this.dictionarySource,
    this.title,
    required this.body,
    required this.origin,
    this.aiAction,
    this.aiProfileId,
    this.aiContext,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['expression'] = Variable<String>(expression);
    if (!nullToAbsent || reading != null) {
      map['reading'] = Variable<String>(reading);
    }
    if (!nullToAbsent || dictionarySource != null) {
      map['dictionary_source'] = Variable<String>(dictionarySource);
    }
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    map['body'] = Variable<String>(body);
    map['origin'] = Variable<String>(origin);
    if (!nullToAbsent || aiAction != null) {
      map['ai_action'] = Variable<String>(aiAction);
    }
    if (!nullToAbsent || aiProfileId != null) {
      map['ai_profile_id'] = Variable<String>(aiProfileId);
    }
    if (!nullToAbsent || aiContext != null) {
      map['ai_context'] = Variable<String>(aiContext);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  WordNotesCompanion toCompanion(bool nullToAbsent) {
    return WordNotesCompanion(
      id: Value(id),
      expression: Value(expression),
      reading: reading == null && nullToAbsent
          ? const Value.absent()
          : Value(reading),
      dictionarySource: dictionarySource == null && nullToAbsent
          ? const Value.absent()
          : Value(dictionarySource),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      body: Value(body),
      origin: Value(origin),
      aiAction: aiAction == null && nullToAbsent
          ? const Value.absent()
          : Value(aiAction),
      aiProfileId: aiProfileId == null && nullToAbsent
          ? const Value.absent()
          : Value(aiProfileId),
      aiContext: aiContext == null && nullToAbsent
          ? const Value.absent()
          : Value(aiContext),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory WordNoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordNoteRow(
      id: serializer.fromJson<String>(json['id']),
      expression: serializer.fromJson<String>(json['expression']),
      reading: serializer.fromJson<String?>(json['reading']),
      dictionarySource: serializer.fromJson<String?>(json['dictionarySource']),
      title: serializer.fromJson<String?>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      origin: serializer.fromJson<String>(json['origin']),
      aiAction: serializer.fromJson<String?>(json['aiAction']),
      aiProfileId: serializer.fromJson<String?>(json['aiProfileId']),
      aiContext: serializer.fromJson<String?>(json['aiContext']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'expression': serializer.toJson<String>(expression),
      'reading': serializer.toJson<String?>(reading),
      'dictionarySource': serializer.toJson<String?>(dictionarySource),
      'title': serializer.toJson<String?>(title),
      'body': serializer.toJson<String>(body),
      'origin': serializer.toJson<String>(origin),
      'aiAction': serializer.toJson<String?>(aiAction),
      'aiProfileId': serializer.toJson<String?>(aiProfileId),
      'aiContext': serializer.toJson<String?>(aiContext),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  WordNoteRow copyWith({
    String? id,
    String? expression,
    Value<String?> reading = const Value.absent(),
    Value<String?> dictionarySource = const Value.absent(),
    Value<String?> title = const Value.absent(),
    String? body,
    String? origin,
    Value<String?> aiAction = const Value.absent(),
    Value<String?> aiProfileId = const Value.absent(),
    Value<String?> aiContext = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => WordNoteRow(
    id: id ?? this.id,
    expression: expression ?? this.expression,
    reading: reading.present ? reading.value : this.reading,
    dictionarySource: dictionarySource.present
        ? dictionarySource.value
        : this.dictionarySource,
    title: title.present ? title.value : this.title,
    body: body ?? this.body,
    origin: origin ?? this.origin,
    aiAction: aiAction.present ? aiAction.value : this.aiAction,
    aiProfileId: aiProfileId.present ? aiProfileId.value : this.aiProfileId,
    aiContext: aiContext.present ? aiContext.value : this.aiContext,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WordNoteRow copyWithCompanion(WordNotesCompanion data) {
    return WordNoteRow(
      id: data.id.present ? data.id.value : this.id,
      expression: data.expression.present
          ? data.expression.value
          : this.expression,
      reading: data.reading.present ? data.reading.value : this.reading,
      dictionarySource: data.dictionarySource.present
          ? data.dictionarySource.value
          : this.dictionarySource,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      origin: data.origin.present ? data.origin.value : this.origin,
      aiAction: data.aiAction.present ? data.aiAction.value : this.aiAction,
      aiProfileId: data.aiProfileId.present
          ? data.aiProfileId.value
          : this.aiProfileId,
      aiContext: data.aiContext.present ? data.aiContext.value : this.aiContext,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordNoteRow(')
          ..write('id: $id, ')
          ..write('expression: $expression, ')
          ..write('reading: $reading, ')
          ..write('dictionarySource: $dictionarySource, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('origin: $origin, ')
          ..write('aiAction: $aiAction, ')
          ..write('aiProfileId: $aiProfileId, ')
          ..write('aiContext: $aiContext, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    expression,
    reading,
    dictionarySource,
    title,
    body,
    origin,
    aiAction,
    aiProfileId,
    aiContext,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordNoteRow &&
          other.id == this.id &&
          other.expression == this.expression &&
          other.reading == this.reading &&
          other.dictionarySource == this.dictionarySource &&
          other.title == this.title &&
          other.body == this.body &&
          other.origin == this.origin &&
          other.aiAction == this.aiAction &&
          other.aiProfileId == this.aiProfileId &&
          other.aiContext == this.aiContext &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class WordNotesCompanion extends UpdateCompanion<WordNoteRow> {
  final Value<String> id;
  final Value<String> expression;
  final Value<String?> reading;
  final Value<String?> dictionarySource;
  final Value<String?> title;
  final Value<String> body;
  final Value<String> origin;
  final Value<String?> aiAction;
  final Value<String?> aiProfileId;
  final Value<String?> aiContext;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const WordNotesCompanion({
    this.id = const Value.absent(),
    this.expression = const Value.absent(),
    this.reading = const Value.absent(),
    this.dictionarySource = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.origin = const Value.absent(),
    this.aiAction = const Value.absent(),
    this.aiProfileId = const Value.absent(),
    this.aiContext = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordNotesCompanion.insert({
    required String id,
    required String expression,
    this.reading = const Value.absent(),
    this.dictionarySource = const Value.absent(),
    this.title = const Value.absent(),
    required String body,
    this.origin = const Value.absent(),
    this.aiAction = const Value.absent(),
    this.aiProfileId = const Value.absent(),
    this.aiContext = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       expression = Value(expression),
       body = Value(body),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<WordNoteRow> custom({
    Expression<String>? id,
    Expression<String>? expression,
    Expression<String>? reading,
    Expression<String>? dictionarySource,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? origin,
    Expression<String>? aiAction,
    Expression<String>? aiProfileId,
    Expression<String>? aiContext,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (expression != null) 'expression': expression,
      if (reading != null) 'reading': reading,
      if (dictionarySource != null) 'dictionary_source': dictionarySource,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (origin != null) 'origin': origin,
      if (aiAction != null) 'ai_action': aiAction,
      if (aiProfileId != null) 'ai_profile_id': aiProfileId,
      if (aiContext != null) 'ai_context': aiContext,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WordNotesCompanion copyWith({
    Value<String>? id,
    Value<String>? expression,
    Value<String?>? reading,
    Value<String?>? dictionarySource,
    Value<String?>? title,
    Value<String>? body,
    Value<String>? origin,
    Value<String?>? aiAction,
    Value<String?>? aiProfileId,
    Value<String?>? aiContext,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return WordNotesCompanion(
      id: id ?? this.id,
      expression: expression ?? this.expression,
      reading: reading ?? this.reading,
      dictionarySource: dictionarySource ?? this.dictionarySource,
      title: title ?? this.title,
      body: body ?? this.body,
      origin: origin ?? this.origin,
      aiAction: aiAction ?? this.aiAction,
      aiProfileId: aiProfileId ?? this.aiProfileId,
      aiContext: aiContext ?? this.aiContext,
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
    if (expression.present) {
      map['expression'] = Variable<String>(expression.value);
    }
    if (reading.present) {
      map['reading'] = Variable<String>(reading.value);
    }
    if (dictionarySource.present) {
      map['dictionary_source'] = Variable<String>(dictionarySource.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (aiAction.present) {
      map['ai_action'] = Variable<String>(aiAction.value);
    }
    if (aiProfileId.present) {
      map['ai_profile_id'] = Variable<String>(aiProfileId.value);
    }
    if (aiContext.present) {
      map['ai_context'] = Variable<String>(aiContext.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordNotesCompanion(')
          ..write('id: $id, ')
          ..write('expression: $expression, ')
          ..write('reading: $reading, ')
          ..write('dictionarySource: $dictionarySource, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('origin: $origin, ')
          ..write('aiAction: $aiAction, ')
          ..write('aiProfileId: $aiProfileId, ')
          ..write('aiContext: $aiContext, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AchievementsTable extends Achievements
    with TableInfo<$AchievementsTable, AchievementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AchievementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _titleKeyMeta = const VerificationMeta(
    'titleKey',
  );
  @override
  late final GeneratedColumn<String> titleKey = GeneratedColumn<String>(
    'title_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionKeyMeta = const VerificationMeta(
    'descriptionKey',
  );
  @override
  late final GeneratedColumn<String> descriptionKey = GeneratedColumn<String>(
    'description_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<int> target = GeneratedColumn<int>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coinRewardMeta = const VerificationMeta(
    'coinReward',
  );
  @override
  late final GeneratedColumn<int> coinReward = GeneratedColumn<int>(
    'coin_reward',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    key,
    titleKey,
    descriptionKey,
    category,
    target,
    icon,
    coinReward,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'achievements';
  @override
  VerificationContext validateIntegrity(
    Insertable<AchievementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('title_key')) {
      context.handle(
        _titleKeyMeta,
        titleKey.isAcceptableOrUnknown(data['title_key']!, _titleKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_titleKeyMeta);
    }
    if (data.containsKey('description_key')) {
      context.handle(
        _descriptionKeyMeta,
        descriptionKey.isAcceptableOrUnknown(
          data['description_key']!,
          _descriptionKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionKeyMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('coin_reward')) {
      context.handle(
        _coinRewardMeta,
        coinReward.isAcceptableOrUnknown(data['coin_reward']!, _coinRewardMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AchievementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AchievementRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      titleKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_key'],
      )!,
      descriptionKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description_key'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      ),
      coinReward: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}coin_reward'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $AchievementsTable createAlias(String alias) {
    return $AchievementsTable(attachedDatabase, alias);
  }
}

class AchievementRow extends DataClass implements Insertable<AchievementRow> {
  final String id;
  final String key;
  final String titleKey;
  final String descriptionKey;
  final String category;
  final int target;
  final String? icon;
  final int coinReward;
  final int sortOrder;
  const AchievementRow({
    required this.id,
    required this.key,
    required this.titleKey,
    required this.descriptionKey,
    required this.category,
    required this.target,
    this.icon,
    required this.coinReward,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['key'] = Variable<String>(key);
    map['title_key'] = Variable<String>(titleKey);
    map['description_key'] = Variable<String>(descriptionKey);
    map['category'] = Variable<String>(category);
    map['target'] = Variable<int>(target);
    if (!nullToAbsent || icon != null) {
      map['icon'] = Variable<String>(icon);
    }
    map['coin_reward'] = Variable<int>(coinReward);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  AchievementsCompanion toCompanion(bool nullToAbsent) {
    return AchievementsCompanion(
      id: Value(id),
      key: Value(key),
      titleKey: Value(titleKey),
      descriptionKey: Value(descriptionKey),
      category: Value(category),
      target: Value(target),
      icon: icon == null && nullToAbsent ? const Value.absent() : Value(icon),
      coinReward: Value(coinReward),
      sortOrder: Value(sortOrder),
    );
  }

  factory AchievementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AchievementRow(
      id: serializer.fromJson<String>(json['id']),
      key: serializer.fromJson<String>(json['key']),
      titleKey: serializer.fromJson<String>(json['titleKey']),
      descriptionKey: serializer.fromJson<String>(json['descriptionKey']),
      category: serializer.fromJson<String>(json['category']),
      target: serializer.fromJson<int>(json['target']),
      icon: serializer.fromJson<String?>(json['icon']),
      coinReward: serializer.fromJson<int>(json['coinReward']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'key': serializer.toJson<String>(key),
      'titleKey': serializer.toJson<String>(titleKey),
      'descriptionKey': serializer.toJson<String>(descriptionKey),
      'category': serializer.toJson<String>(category),
      'target': serializer.toJson<int>(target),
      'icon': serializer.toJson<String?>(icon),
      'coinReward': serializer.toJson<int>(coinReward),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  AchievementRow copyWith({
    String? id,
    String? key,
    String? titleKey,
    String? descriptionKey,
    String? category,
    int? target,
    Value<String?> icon = const Value.absent(),
    int? coinReward,
    int? sortOrder,
  }) => AchievementRow(
    id: id ?? this.id,
    key: key ?? this.key,
    titleKey: titleKey ?? this.titleKey,
    descriptionKey: descriptionKey ?? this.descriptionKey,
    category: category ?? this.category,
    target: target ?? this.target,
    icon: icon.present ? icon.value : this.icon,
    coinReward: coinReward ?? this.coinReward,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  AchievementRow copyWithCompanion(AchievementsCompanion data) {
    return AchievementRow(
      id: data.id.present ? data.id.value : this.id,
      key: data.key.present ? data.key.value : this.key,
      titleKey: data.titleKey.present ? data.titleKey.value : this.titleKey,
      descriptionKey: data.descriptionKey.present
          ? data.descriptionKey.value
          : this.descriptionKey,
      category: data.category.present ? data.category.value : this.category,
      target: data.target.present ? data.target.value : this.target,
      icon: data.icon.present ? data.icon.value : this.icon,
      coinReward: data.coinReward.present
          ? data.coinReward.value
          : this.coinReward,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AchievementRow(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('titleKey: $titleKey, ')
          ..write('descriptionKey: $descriptionKey, ')
          ..write('category: $category, ')
          ..write('target: $target, ')
          ..write('icon: $icon, ')
          ..write('coinReward: $coinReward, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    key,
    titleKey,
    descriptionKey,
    category,
    target,
    icon,
    coinReward,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AchievementRow &&
          other.id == this.id &&
          other.key == this.key &&
          other.titleKey == this.titleKey &&
          other.descriptionKey == this.descriptionKey &&
          other.category == this.category &&
          other.target == this.target &&
          other.icon == this.icon &&
          other.coinReward == this.coinReward &&
          other.sortOrder == this.sortOrder);
}

class AchievementsCompanion extends UpdateCompanion<AchievementRow> {
  final Value<String> id;
  final Value<String> key;
  final Value<String> titleKey;
  final Value<String> descriptionKey;
  final Value<String> category;
  final Value<int> target;
  final Value<String?> icon;
  final Value<int> coinReward;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const AchievementsCompanion({
    this.id = const Value.absent(),
    this.key = const Value.absent(),
    this.titleKey = const Value.absent(),
    this.descriptionKey = const Value.absent(),
    this.category = const Value.absent(),
    this.target = const Value.absent(),
    this.icon = const Value.absent(),
    this.coinReward = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AchievementsCompanion.insert({
    required String id,
    required String key,
    required String titleKey,
    required String descriptionKey,
    required String category,
    required int target,
    this.icon = const Value.absent(),
    this.coinReward = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       key = Value(key),
       titleKey = Value(titleKey),
       descriptionKey = Value(descriptionKey),
       category = Value(category),
       target = Value(target);
  static Insertable<AchievementRow> custom({
    Expression<String>? id,
    Expression<String>? key,
    Expression<String>? titleKey,
    Expression<String>? descriptionKey,
    Expression<String>? category,
    Expression<int>? target,
    Expression<String>? icon,
    Expression<int>? coinReward,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (key != null) 'key': key,
      if (titleKey != null) 'title_key': titleKey,
      if (descriptionKey != null) 'description_key': descriptionKey,
      if (category != null) 'category': category,
      if (target != null) 'target': target,
      if (icon != null) 'icon': icon,
      if (coinReward != null) 'coin_reward': coinReward,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AchievementsCompanion copyWith({
    Value<String>? id,
    Value<String>? key,
    Value<String>? titleKey,
    Value<String>? descriptionKey,
    Value<String>? category,
    Value<int>? target,
    Value<String?>? icon,
    Value<int>? coinReward,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return AchievementsCompanion(
      id: id ?? this.id,
      key: key ?? this.key,
      titleKey: titleKey ?? this.titleKey,
      descriptionKey: descriptionKey ?? this.descriptionKey,
      category: category ?? this.category,
      target: target ?? this.target,
      icon: icon ?? this.icon,
      coinReward: coinReward ?? this.coinReward,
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
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (titleKey.present) {
      map['title_key'] = Variable<String>(titleKey.value);
    }
    if (descriptionKey.present) {
      map['description_key'] = Variable<String>(descriptionKey.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (target.present) {
      map['target'] = Variable<int>(target.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (coinReward.present) {
      map['coin_reward'] = Variable<int>(coinReward.value);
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
    return (StringBuffer('AchievementsCompanion(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('titleKey: $titleKey, ')
          ..write('descriptionKey: $descriptionKey, ')
          ..write('category: $category, ')
          ..write('target: $target, ')
          ..write('icon: $icon, ')
          ..write('coinReward: $coinReward, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserAchievementsTable extends UserAchievements
    with TableInfo<$UserAchievementsTable, UserAchievementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserAchievementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _achievementIdMeta = const VerificationMeta(
    'achievementId',
  );
  @override
  late final GeneratedColumn<String> achievementId = GeneratedColumn<String>(
    'achievement_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES achievements (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<int> progress = GeneratedColumn<int>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _unlockedAtMeta = const VerificationMeta(
    'unlockedAt',
  );
  @override
  late final GeneratedColumn<int> unlockedAt = GeneratedColumn<int>(
    'unlocked_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seenMeta = const VerificationMeta('seen');
  @override
  late final GeneratedColumn<bool> seen = GeneratedColumn<bool>(
    'seen',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("seen" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    achievementId,
    progress,
    unlockedAt,
    seen,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_achievements';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserAchievementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('achievement_id')) {
      context.handle(
        _achievementIdMeta,
        achievementId.isAcceptableOrUnknown(
          data['achievement_id']!,
          _achievementIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_achievementIdMeta);
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    if (data.containsKey('unlocked_at')) {
      context.handle(
        _unlockedAtMeta,
        unlockedAt.isAcceptableOrUnknown(data['unlocked_at']!, _unlockedAtMeta),
      );
    }
    if (data.containsKey('seen')) {
      context.handle(
        _seenMeta,
        seen.isAcceptableOrUnknown(data['seen']!, _seenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {achievementId};
  @override
  UserAchievementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserAchievementRow(
      achievementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}achievement_id'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}progress'],
      )!,
      unlockedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unlocked_at'],
      ),
      seen: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}seen'],
      )!,
    );
  }

  @override
  $UserAchievementsTable createAlias(String alias) {
    return $UserAchievementsTable(attachedDatabase, alias);
  }
}

class UserAchievementRow extends DataClass
    implements Insertable<UserAchievementRow> {
  final String achievementId;
  final int progress;
  final int? unlockedAt;
  final bool seen;
  const UserAchievementRow({
    required this.achievementId,
    required this.progress,
    this.unlockedAt,
    required this.seen,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['achievement_id'] = Variable<String>(achievementId);
    map['progress'] = Variable<int>(progress);
    if (!nullToAbsent || unlockedAt != null) {
      map['unlocked_at'] = Variable<int>(unlockedAt);
    }
    map['seen'] = Variable<bool>(seen);
    return map;
  }

  UserAchievementsCompanion toCompanion(bool nullToAbsent) {
    return UserAchievementsCompanion(
      achievementId: Value(achievementId),
      progress: Value(progress),
      unlockedAt: unlockedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(unlockedAt),
      seen: Value(seen),
    );
  }

  factory UserAchievementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserAchievementRow(
      achievementId: serializer.fromJson<String>(json['achievementId']),
      progress: serializer.fromJson<int>(json['progress']),
      unlockedAt: serializer.fromJson<int?>(json['unlockedAt']),
      seen: serializer.fromJson<bool>(json['seen']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'achievementId': serializer.toJson<String>(achievementId),
      'progress': serializer.toJson<int>(progress),
      'unlockedAt': serializer.toJson<int?>(unlockedAt),
      'seen': serializer.toJson<bool>(seen),
    };
  }

  UserAchievementRow copyWith({
    String? achievementId,
    int? progress,
    Value<int?> unlockedAt = const Value.absent(),
    bool? seen,
  }) => UserAchievementRow(
    achievementId: achievementId ?? this.achievementId,
    progress: progress ?? this.progress,
    unlockedAt: unlockedAt.present ? unlockedAt.value : this.unlockedAt,
    seen: seen ?? this.seen,
  );
  UserAchievementRow copyWithCompanion(UserAchievementsCompanion data) {
    return UserAchievementRow(
      achievementId: data.achievementId.present
          ? data.achievementId.value
          : this.achievementId,
      progress: data.progress.present ? data.progress.value : this.progress,
      unlockedAt: data.unlockedAt.present
          ? data.unlockedAt.value
          : this.unlockedAt,
      seen: data.seen.present ? data.seen.value : this.seen,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserAchievementRow(')
          ..write('achievementId: $achievementId, ')
          ..write('progress: $progress, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('seen: $seen')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(achievementId, progress, unlockedAt, seen);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserAchievementRow &&
          other.achievementId == this.achievementId &&
          other.progress == this.progress &&
          other.unlockedAt == this.unlockedAt &&
          other.seen == this.seen);
}

class UserAchievementsCompanion extends UpdateCompanion<UserAchievementRow> {
  final Value<String> achievementId;
  final Value<int> progress;
  final Value<int?> unlockedAt;
  final Value<bool> seen;
  final Value<int> rowid;
  const UserAchievementsCompanion({
    this.achievementId = const Value.absent(),
    this.progress = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.seen = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserAchievementsCompanion.insert({
    required String achievementId,
    this.progress = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.seen = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : achievementId = Value(achievementId);
  static Insertable<UserAchievementRow> custom({
    Expression<String>? achievementId,
    Expression<int>? progress,
    Expression<int>? unlockedAt,
    Expression<bool>? seen,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (achievementId != null) 'achievement_id': achievementId,
      if (progress != null) 'progress': progress,
      if (unlockedAt != null) 'unlocked_at': unlockedAt,
      if (seen != null) 'seen': seen,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserAchievementsCompanion copyWith({
    Value<String>? achievementId,
    Value<int>? progress,
    Value<int?>? unlockedAt,
    Value<bool>? seen,
    Value<int>? rowid,
  }) {
    return UserAchievementsCompanion(
      achievementId: achievementId ?? this.achievementId,
      progress: progress ?? this.progress,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      seen: seen ?? this.seen,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (achievementId.present) {
      map['achievement_id'] = Variable<String>(achievementId.value);
    }
    if (progress.present) {
      map['progress'] = Variable<int>(progress.value);
    }
    if (unlockedAt.present) {
      map['unlocked_at'] = Variable<int>(unlockedAt.value);
    }
    if (seen.present) {
      map['seen'] = Variable<bool>(seen.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserAchievementsCompanion(')
          ..write('achievementId: $achievementId, ')
          ..write('progress: $progress, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('seen: $seen, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CoinLedgerTable extends CoinLedger
    with TableInfo<$CoinLedgerTable, CoinLedgerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CoinLedgerTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refIdMeta = const VerificationMeta('refId');
  @override
  late final GeneratedColumn<String> refId = GeneratedColumn<String>(
    'ref_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, amount, reason, refId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'coin_ledger';
  @override
  VerificationContext validateIntegrity(
    Insertable<CoinLedgerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('ref_id')) {
      context.handle(
        _refIdMeta,
        refId.isAcceptableOrUnknown(data['ref_id']!, _refIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CoinLedgerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CoinLedgerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      refId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CoinLedgerTable createAlias(String alias) {
    return $CoinLedgerTable(attachedDatabase, alias);
  }
}

class CoinLedgerRow extends DataClass implements Insertable<CoinLedgerRow> {
  final String id;
  final int amount;
  final String reason;
  final String? refId;
  final int createdAt;
  const CoinLedgerRow({
    required this.id,
    required this.amount,
    required this.reason,
    this.refId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['amount'] = Variable<int>(amount);
    map['reason'] = Variable<String>(reason);
    if (!nullToAbsent || refId != null) {
      map['ref_id'] = Variable<String>(refId);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  CoinLedgerCompanion toCompanion(bool nullToAbsent) {
    return CoinLedgerCompanion(
      id: Value(id),
      amount: Value(amount),
      reason: Value(reason),
      refId: refId == null && nullToAbsent
          ? const Value.absent()
          : Value(refId),
      createdAt: Value(createdAt),
    );
  }

  factory CoinLedgerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CoinLedgerRow(
      id: serializer.fromJson<String>(json['id']),
      amount: serializer.fromJson<int>(json['amount']),
      reason: serializer.fromJson<String>(json['reason']),
      refId: serializer.fromJson<String?>(json['refId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'amount': serializer.toJson<int>(amount),
      'reason': serializer.toJson<String>(reason),
      'refId': serializer.toJson<String?>(refId),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  CoinLedgerRow copyWith({
    String? id,
    int? amount,
    String? reason,
    Value<String?> refId = const Value.absent(),
    int? createdAt,
  }) => CoinLedgerRow(
    id: id ?? this.id,
    amount: amount ?? this.amount,
    reason: reason ?? this.reason,
    refId: refId.present ? refId.value : this.refId,
    createdAt: createdAt ?? this.createdAt,
  );
  CoinLedgerRow copyWithCompanion(CoinLedgerCompanion data) {
    return CoinLedgerRow(
      id: data.id.present ? data.id.value : this.id,
      amount: data.amount.present ? data.amount.value : this.amount,
      reason: data.reason.present ? data.reason.value : this.reason,
      refId: data.refId.present ? data.refId.value : this.refId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CoinLedgerRow(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('reason: $reason, ')
          ..write('refId: $refId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, amount, reason, refId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CoinLedgerRow &&
          other.id == this.id &&
          other.amount == this.amount &&
          other.reason == this.reason &&
          other.refId == this.refId &&
          other.createdAt == this.createdAt);
}

class CoinLedgerCompanion extends UpdateCompanion<CoinLedgerRow> {
  final Value<String> id;
  final Value<int> amount;
  final Value<String> reason;
  final Value<String?> refId;
  final Value<int> createdAt;
  final Value<int> rowid;
  const CoinLedgerCompanion({
    this.id = const Value.absent(),
    this.amount = const Value.absent(),
    this.reason = const Value.absent(),
    this.refId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CoinLedgerCompanion.insert({
    required String id,
    required int amount,
    required String reason,
    this.refId = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       amount = Value(amount),
       reason = Value(reason),
       createdAt = Value(createdAt);
  static Insertable<CoinLedgerRow> custom({
    Expression<String>? id,
    Expression<int>? amount,
    Expression<String>? reason,
    Expression<String>? refId,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (amount != null) 'amount': amount,
      if (reason != null) 'reason': reason,
      if (refId != null) 'ref_id': refId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CoinLedgerCompanion copyWith({
    Value<String>? id,
    Value<int>? amount,
    Value<String>? reason,
    Value<String?>? refId,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return CoinLedgerCompanion(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      reason: reason ?? this.reason,
      refId: refId ?? this.refId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (refId.present) {
      map['ref_id'] = Variable<String>(refId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CoinLedgerCompanion(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('reason: $reason, ')
          ..write('refId: $refId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShopItemsTable extends ShopItems
    with TableInfo<$ShopItemsTable, ShopItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShopItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _titleKeyMeta = const VerificationMeta(
    'titleKey',
  );
  @override
  late final GeneratedColumn<String> titleKey = GeneratedColumn<String>(
    'title_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionKeyMeta = const VerificationMeta(
    'descriptionKey',
  );
  @override
  late final GeneratedColumn<String> descriptionKey = GeneratedColumn<String>(
    'description_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<int> price = GeneratedColumn<int>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _assetPathMeta = const VerificationMeta(
    'assetPath',
  );
  @override
  late final GeneratedColumn<String> assetPath = GeneratedColumn<String>(
    'asset_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _metadataJsonMeta = const VerificationMeta(
    'metadataJson',
  );
  @override
  late final GeneratedColumn<String> metadataJson = GeneratedColumn<String>(
    'metadata_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    key,
    titleKey,
    descriptionKey,
    kind,
    price,
    assetPath,
    sortOrder,
    metadataJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shop_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShopItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('title_key')) {
      context.handle(
        _titleKeyMeta,
        titleKey.isAcceptableOrUnknown(data['title_key']!, _titleKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_titleKeyMeta);
    }
    if (data.containsKey('description_key')) {
      context.handle(
        _descriptionKeyMeta,
        descriptionKey.isAcceptableOrUnknown(
          data['description_key']!,
          _descriptionKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionKeyMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('asset_path')) {
      context.handle(
        _assetPathMeta,
        assetPath.isAcceptableOrUnknown(data['asset_path']!, _assetPathMeta),
      );
    } else if (isInserting) {
      context.missing(_assetPathMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('metadata_json')) {
      context.handle(
        _metadataJsonMeta,
        metadataJson.isAcceptableOrUnknown(
          data['metadata_json']!,
          _metadataJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShopItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShopItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      titleKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_key'],
      )!,
      descriptionKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description_key'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price'],
      )!,
      assetPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_path'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      metadataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metadata_json'],
      )!,
    );
  }

  @override
  $ShopItemsTable createAlias(String alias) {
    return $ShopItemsTable(attachedDatabase, alias);
  }
}

class ShopItemRow extends DataClass implements Insertable<ShopItemRow> {
  final String id;
  final String key;
  final String titleKey;
  final String descriptionKey;
  final String kind;
  final int price;
  final String assetPath;
  final int sortOrder;
  final String metadataJson;
  const ShopItemRow({
    required this.id,
    required this.key,
    required this.titleKey,
    required this.descriptionKey,
    required this.kind,
    required this.price,
    required this.assetPath,
    required this.sortOrder,
    required this.metadataJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['key'] = Variable<String>(key);
    map['title_key'] = Variable<String>(titleKey);
    map['description_key'] = Variable<String>(descriptionKey);
    map['kind'] = Variable<String>(kind);
    map['price'] = Variable<int>(price);
    map['asset_path'] = Variable<String>(assetPath);
    map['sort_order'] = Variable<int>(sortOrder);
    map['metadata_json'] = Variable<String>(metadataJson);
    return map;
  }

  ShopItemsCompanion toCompanion(bool nullToAbsent) {
    return ShopItemsCompanion(
      id: Value(id),
      key: Value(key),
      titleKey: Value(titleKey),
      descriptionKey: Value(descriptionKey),
      kind: Value(kind),
      price: Value(price),
      assetPath: Value(assetPath),
      sortOrder: Value(sortOrder),
      metadataJson: Value(metadataJson),
    );
  }

  factory ShopItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShopItemRow(
      id: serializer.fromJson<String>(json['id']),
      key: serializer.fromJson<String>(json['key']),
      titleKey: serializer.fromJson<String>(json['titleKey']),
      descriptionKey: serializer.fromJson<String>(json['descriptionKey']),
      kind: serializer.fromJson<String>(json['kind']),
      price: serializer.fromJson<int>(json['price']),
      assetPath: serializer.fromJson<String>(json['assetPath']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      metadataJson: serializer.fromJson<String>(json['metadataJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'key': serializer.toJson<String>(key),
      'titleKey': serializer.toJson<String>(titleKey),
      'descriptionKey': serializer.toJson<String>(descriptionKey),
      'kind': serializer.toJson<String>(kind),
      'price': serializer.toJson<int>(price),
      'assetPath': serializer.toJson<String>(assetPath),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'metadataJson': serializer.toJson<String>(metadataJson),
    };
  }

  ShopItemRow copyWith({
    String? id,
    String? key,
    String? titleKey,
    String? descriptionKey,
    String? kind,
    int? price,
    String? assetPath,
    int? sortOrder,
    String? metadataJson,
  }) => ShopItemRow(
    id: id ?? this.id,
    key: key ?? this.key,
    titleKey: titleKey ?? this.titleKey,
    descriptionKey: descriptionKey ?? this.descriptionKey,
    kind: kind ?? this.kind,
    price: price ?? this.price,
    assetPath: assetPath ?? this.assetPath,
    sortOrder: sortOrder ?? this.sortOrder,
    metadataJson: metadataJson ?? this.metadataJson,
  );
  ShopItemRow copyWithCompanion(ShopItemsCompanion data) {
    return ShopItemRow(
      id: data.id.present ? data.id.value : this.id,
      key: data.key.present ? data.key.value : this.key,
      titleKey: data.titleKey.present ? data.titleKey.value : this.titleKey,
      descriptionKey: data.descriptionKey.present
          ? data.descriptionKey.value
          : this.descriptionKey,
      kind: data.kind.present ? data.kind.value : this.kind,
      price: data.price.present ? data.price.value : this.price,
      assetPath: data.assetPath.present ? data.assetPath.value : this.assetPath,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      metadataJson: data.metadataJson.present
          ? data.metadataJson.value
          : this.metadataJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShopItemRow(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('titleKey: $titleKey, ')
          ..write('descriptionKey: $descriptionKey, ')
          ..write('kind: $kind, ')
          ..write('price: $price, ')
          ..write('assetPath: $assetPath, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('metadataJson: $metadataJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    key,
    titleKey,
    descriptionKey,
    kind,
    price,
    assetPath,
    sortOrder,
    metadataJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShopItemRow &&
          other.id == this.id &&
          other.key == this.key &&
          other.titleKey == this.titleKey &&
          other.descriptionKey == this.descriptionKey &&
          other.kind == this.kind &&
          other.price == this.price &&
          other.assetPath == this.assetPath &&
          other.sortOrder == this.sortOrder &&
          other.metadataJson == this.metadataJson);
}

class ShopItemsCompanion extends UpdateCompanion<ShopItemRow> {
  final Value<String> id;
  final Value<String> key;
  final Value<String> titleKey;
  final Value<String> descriptionKey;
  final Value<String> kind;
  final Value<int> price;
  final Value<String> assetPath;
  final Value<int> sortOrder;
  final Value<String> metadataJson;
  final Value<int> rowid;
  const ShopItemsCompanion({
    this.id = const Value.absent(),
    this.key = const Value.absent(),
    this.titleKey = const Value.absent(),
    this.descriptionKey = const Value.absent(),
    this.kind = const Value.absent(),
    this.price = const Value.absent(),
    this.assetPath = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.metadataJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShopItemsCompanion.insert({
    required String id,
    required String key,
    required String titleKey,
    required String descriptionKey,
    required String kind,
    required int price,
    required String assetPath,
    this.sortOrder = const Value.absent(),
    this.metadataJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       key = Value(key),
       titleKey = Value(titleKey),
       descriptionKey = Value(descriptionKey),
       kind = Value(kind),
       price = Value(price),
       assetPath = Value(assetPath);
  static Insertable<ShopItemRow> custom({
    Expression<String>? id,
    Expression<String>? key,
    Expression<String>? titleKey,
    Expression<String>? descriptionKey,
    Expression<String>? kind,
    Expression<int>? price,
    Expression<String>? assetPath,
    Expression<int>? sortOrder,
    Expression<String>? metadataJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (key != null) 'key': key,
      if (titleKey != null) 'title_key': titleKey,
      if (descriptionKey != null) 'description_key': descriptionKey,
      if (kind != null) 'kind': kind,
      if (price != null) 'price': price,
      if (assetPath != null) 'asset_path': assetPath,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (metadataJson != null) 'metadata_json': metadataJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShopItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? key,
    Value<String>? titleKey,
    Value<String>? descriptionKey,
    Value<String>? kind,
    Value<int>? price,
    Value<String>? assetPath,
    Value<int>? sortOrder,
    Value<String>? metadataJson,
    Value<int>? rowid,
  }) {
    return ShopItemsCompanion(
      id: id ?? this.id,
      key: key ?? this.key,
      titleKey: titleKey ?? this.titleKey,
      descriptionKey: descriptionKey ?? this.descriptionKey,
      kind: kind ?? this.kind,
      price: price ?? this.price,
      assetPath: assetPath ?? this.assetPath,
      sortOrder: sortOrder ?? this.sortOrder,
      metadataJson: metadataJson ?? this.metadataJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (titleKey.present) {
      map['title_key'] = Variable<String>(titleKey.value);
    }
    if (descriptionKey.present) {
      map['description_key'] = Variable<String>(descriptionKey.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (price.present) {
      map['price'] = Variable<int>(price.value);
    }
    if (assetPath.present) {
      map['asset_path'] = Variable<String>(assetPath.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (metadataJson.present) {
      map['metadata_json'] = Variable<String>(metadataJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShopItemsCompanion(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('titleKey: $titleKey, ')
          ..write('descriptionKey: $descriptionKey, ')
          ..write('kind: $kind, ')
          ..write('price: $price, ')
          ..write('assetPath: $assetPath, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('metadataJson: $metadataJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InventoryTable extends Inventory
    with TableInfo<$InventoryTable, InventoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InventoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES shop_items (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _acquiredAtMeta = const VerificationMeta(
    'acquiredAt',
  );
  @override
  late final GeneratedColumn<int> acquiredAt = GeneratedColumn<int>(
    'acquired_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _equippedMeta = const VerificationMeta(
    'equipped',
  );
  @override
  late final GeneratedColumn<bool> equipped = GeneratedColumn<bool>(
    'equipped',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("equipped" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [itemId, acquiredAt, equipped];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inventory';
  @override
  VerificationContext validateIntegrity(
    Insertable<InventoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('acquired_at')) {
      context.handle(
        _acquiredAtMeta,
        acquiredAt.isAcceptableOrUnknown(data['acquired_at']!, _acquiredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_acquiredAtMeta);
    }
    if (data.containsKey('equipped')) {
      context.handle(
        _equippedMeta,
        equipped.isAcceptableOrUnknown(data['equipped']!, _equippedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId};
  @override
  InventoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InventoryRow(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      acquiredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}acquired_at'],
      )!,
      equipped: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}equipped'],
      )!,
    );
  }

  @override
  $InventoryTable createAlias(String alias) {
    return $InventoryTable(attachedDatabase, alias);
  }
}

class InventoryRow extends DataClass implements Insertable<InventoryRow> {
  final String itemId;
  final int acquiredAt;
  final bool equipped;
  const InventoryRow({
    required this.itemId,
    required this.acquiredAt,
    required this.equipped,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['acquired_at'] = Variable<int>(acquiredAt);
    map['equipped'] = Variable<bool>(equipped);
    return map;
  }

  InventoryCompanion toCompanion(bool nullToAbsent) {
    return InventoryCompanion(
      itemId: Value(itemId),
      acquiredAt: Value(acquiredAt),
      equipped: Value(equipped),
    );
  }

  factory InventoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InventoryRow(
      itemId: serializer.fromJson<String>(json['itemId']),
      acquiredAt: serializer.fromJson<int>(json['acquiredAt']),
      equipped: serializer.fromJson<bool>(json['equipped']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<String>(itemId),
      'acquiredAt': serializer.toJson<int>(acquiredAt),
      'equipped': serializer.toJson<bool>(equipped),
    };
  }

  InventoryRow copyWith({String? itemId, int? acquiredAt, bool? equipped}) =>
      InventoryRow(
        itemId: itemId ?? this.itemId,
        acquiredAt: acquiredAt ?? this.acquiredAt,
        equipped: equipped ?? this.equipped,
      );
  InventoryRow copyWithCompanion(InventoryCompanion data) {
    return InventoryRow(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      acquiredAt: data.acquiredAt.present
          ? data.acquiredAt.value
          : this.acquiredAt,
      equipped: data.equipped.present ? data.equipped.value : this.equipped,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InventoryRow(')
          ..write('itemId: $itemId, ')
          ..write('acquiredAt: $acquiredAt, ')
          ..write('equipped: $equipped')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(itemId, acquiredAt, equipped);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InventoryRow &&
          other.itemId == this.itemId &&
          other.acquiredAt == this.acquiredAt &&
          other.equipped == this.equipped);
}

class InventoryCompanion extends UpdateCompanion<InventoryRow> {
  final Value<String> itemId;
  final Value<int> acquiredAt;
  final Value<bool> equipped;
  final Value<int> rowid;
  const InventoryCompanion({
    this.itemId = const Value.absent(),
    this.acquiredAt = const Value.absent(),
    this.equipped = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InventoryCompanion.insert({
    required String itemId,
    required int acquiredAt,
    this.equipped = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       acquiredAt = Value(acquiredAt);
  static Insertable<InventoryRow> custom({
    Expression<String>? itemId,
    Expression<int>? acquiredAt,
    Expression<bool>? equipped,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (acquiredAt != null) 'acquired_at': acquiredAt,
      if (equipped != null) 'equipped': equipped,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InventoryCompanion copyWith({
    Value<String>? itemId,
    Value<int>? acquiredAt,
    Value<bool>? equipped,
    Value<int>? rowid,
  }) {
    return InventoryCompanion(
      itemId: itemId ?? this.itemId,
      acquiredAt: acquiredAt ?? this.acquiredAt,
      equipped: equipped ?? this.equipped,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (acquiredAt.present) {
      map['acquired_at'] = Variable<int>(acquiredAt.value);
    }
    if (equipped.present) {
      map['equipped'] = Variable<bool>(equipped.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InventoryCompanion(')
          ..write('itemId: $itemId, ')
          ..write('acquiredAt: $acquiredAt, ')
          ..write('equipped: $equipped, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $LibraryShowsTable libraryShows = $LibraryShowsTable(this);
  late final $LibraryEpisodesTable libraryEpisodes = $LibraryEpisodesTable(
    this,
  );
  late final $SubtitleTracksTable subtitleTracks = $SubtitleTracksTable(this);
  late final $SubtitleLinesTable subtitleLines = $SubtitleLinesTable(this);
  late final $DictionarySourcesTable dictionarySources =
      $DictionarySourcesTable(this);
  late final $DictTermsTable dictTerms = $DictTermsTable(this);
  late final $DictKanjiTable dictKanji = $DictKanjiTable(this);
  late final $KnownWordsTable knownWords = $KnownWordsTable(this);
  late final $DeckOptionsTable deckOptions = $DeckOptionsTable(this);
  late final $DecksTable decks = $DecksTable(this);
  late final $TagsTable tags = $TagsTable(this);
  late final $NotesTable notes = $NotesTable(this);
  late final $NoteTagsTable noteTags = $NoteTagsTable(this);
  late final $CardsTable cards = $CardsTable(this);
  late final $ReviewsTable reviews = $ReviewsTable(this);
  late final $MediaAssetsTable mediaAssets = $MediaAssetsTable(this);
  late final $NoteMediaTable noteMedia = $NoteMediaTable(this);
  late final $MediaJobsTable mediaJobs = $MediaJobsTable(this);
  late final $SavedFiltersTable savedFilters = $SavedFiltersTable(this);
  late final $AiProfilesTable aiProfiles = $AiProfilesTable(this);
  late final $AiThreadsTable aiThreads = $AiThreadsTable(this);
  late final $AiMessagesTable aiMessages = $AiMessagesTable(this);
  late final $AiCacheTable aiCache = $AiCacheTable(this);
  late final $WordNotesTable wordNotes = $WordNotesTable(this);
  late final $AchievementsTable achievements = $AchievementsTable(this);
  late final $UserAchievementsTable userAchievements = $UserAchievementsTable(
    this,
  );
  late final $CoinLedgerTable coinLedger = $CoinLedgerTable(this);
  late final $ShopItemsTable shopItems = $ShopItemsTable(this);
  late final $InventoryTable inventory = $InventoryTable(this);
  late final Index idxLibraryShowsAnilist = Index(
    'idx_library_shows_anilist',
    'CREATE UNIQUE INDEX idx_library_shows_anilist ON library_shows (anilist_id)',
  );
  late final Index idxLibraryEpisodesShow = Index(
    'idx_library_episodes_show',
    'CREATE INDEX idx_library_episodes_show ON library_episodes (show_id)',
  );
  late final Index idxLibraryEpisodesShowNumber = Index(
    'idx_library_episodes_show_number',
    'CREATE UNIQUE INDEX idx_library_episodes_show_number ON library_episodes (show_id, number)',
  );
  late final Index idxSubtitleTracksEpisode = Index(
    'idx_subtitle_tracks_episode',
    'CREATE INDEX idx_subtitle_tracks_episode ON subtitle_tracks (episode_id)',
  );
  late final Index idxSubtitleLinesTrackStart = Index(
    'idx_subtitle_lines_track_start',
    'CREATE INDEX idx_subtitle_lines_track_start ON subtitle_lines (track_id, start_ms)',
  );
  late final Index idxSubtitleLinesTrackLine = Index(
    'idx_subtitle_lines_track_line',
    'CREATE UNIQUE INDEX idx_subtitle_lines_track_line ON subtitle_lines (track_id, line_index)',
  );
  late final Index idxDictionarySourcesEnabledPriority = Index(
    'idx_dictionary_sources_enabled_priority',
    'CREATE INDEX idx_dictionary_sources_enabled_priority ON dictionary_sources (enabled, priority)',
  );
  late final Index idxDictTermsExpression = Index(
    'idx_dict_terms_expression',
    'CREATE INDEX idx_dict_terms_expression ON dict_terms (expression)',
  );
  late final Index idxDictTermsReading = Index(
    'idx_dict_terms_reading',
    'CREATE INDEX idx_dict_terms_reading ON dict_terms (reading)',
  );
  late final Index idxDictTermsExprSource = Index(
    'idx_dict_terms_expr_source',
    'CREATE INDEX idx_dict_terms_expr_source ON dict_terms (expression, source_id)',
  );
  late final Index idxDictKanjiCharacter = Index(
    'idx_dict_kanji_character',
    'CREATE INDEX idx_dict_kanji_character ON dict_kanji (character)',
  );
  late final Index idxDictKanjiSourceCharacter = Index(
    'idx_dict_kanji_source_character',
    'CREATE UNIQUE INDEX idx_dict_kanji_source_character ON dict_kanji (source_id, character)',
  );
  late final Index idxKnownWordsExpressionReading = Index(
    'idx_known_words_expression_reading',
    'CREATE UNIQUE INDEX idx_known_words_expression_reading ON known_words (expression, reading)',
  );
  late final Index idxDecksParent = Index(
    'idx_decks_parent',
    'CREATE INDEX idx_decks_parent ON decks (parent_id)',
  );
  late final Index idxDecksPath = Index(
    'idx_decks_path',
    'CREATE UNIQUE INDEX idx_decks_path ON decks (path)',
  );
  late final Index idxNotesDeck = Index(
    'idx_notes_deck',
    'CREATE INDEX idx_notes_deck ON notes (deck_id)',
  );
  late final Index idxNotesSourceShow = Index(
    'idx_notes_source_show',
    'CREATE INDEX idx_notes_source_show ON notes (source_show_id)',
  );
  late final Index idxNotesExpression = Index(
    'idx_notes_expression',
    'CREATE INDEX idx_notes_expression ON notes (expression)',
  );
  late final Index idxNotesCreated = Index(
    'idx_notes_created',
    'CREATE INDEX idx_notes_created ON notes (created_at)',
  );
  late final Index idxNoteTagsTag = Index(
    'idx_note_tags_tag',
    'CREATE INDEX idx_note_tags_tag ON note_tags (tag_id)',
  );
  late final Index idxCardsNote = Index(
    'idx_cards_note',
    'CREATE INDEX idx_cards_note ON cards (note_id)',
  );
  late final Index idxCardsState = Index(
    'idx_cards_state',
    'CREATE INDEX idx_cards_state ON cards (state)',
  );
  late final Index idxCardsType = Index(
    'idx_cards_type',
    'CREATE INDEX idx_cards_type ON cards (card_type)',
  );
  late final Index idxCardsDue = Index(
    'idx_cards_due',
    'CREATE INDEX idx_cards_due ON cards (due_at)',
  );
  late final Index idxReviewsCard = Index(
    'idx_reviews_card',
    'CREATE INDEX idx_reviews_card ON reviews (card_id)',
  );
  late final Index idxReviewsReviewed = Index(
    'idx_reviews_reviewed',
    'CREATE INDEX idx_reviews_reviewed ON reviews (reviewed_at)',
  );
  late final Index idxMediaKind = Index(
    'idx_media_kind',
    'CREATE INDEX idx_media_kind ON media_assets (kind)',
  );
  late final Index idxNoteMediaMedia = Index(
    'idx_note_media_media',
    'CREATE INDEX idx_note_media_media ON note_media (media_id)',
  );
  late final Index idxMediaJobsStatus = Index(
    'idx_media_jobs_status',
    'CREATE INDEX idx_media_jobs_status ON media_jobs (status)',
  );
  late final Index idxAiThreadsLine = Index(
    'idx_ai_threads_line',
    'CREATE INDEX idx_ai_threads_line ON ai_threads (line_id)',
  );
  late final Index idxAiMessagesThread = Index(
    'idx_ai_messages_thread',
    'CREATE INDEX idx_ai_messages_thread ON ai_messages (thread_id, created_at)',
  );
  late final Index idxAiCacheExpires = Index(
    'idx_ai_cache_expires',
    'CREATE INDEX idx_ai_cache_expires ON ai_cache (expires_at)',
  );
  late final Index idxWordNotesExpression = Index(
    'idx_word_notes_expression',
    'CREATE INDEX idx_word_notes_expression ON word_notes (expression)',
  );
  late final Index idxWordNotesLookup = Index(
    'idx_word_notes_lookup',
    'CREATE INDEX idx_word_notes_lookup ON word_notes (expression, reading)',
  );
  late final Index idxUserAchievementsUnlocked = Index(
    'idx_user_achievements_unlocked',
    'CREATE INDEX idx_user_achievements_unlocked ON user_achievements (unlocked_at)',
  );
  late final Index idxCoinLedgerCreated = Index(
    'idx_coin_ledger_created',
    'CREATE INDEX idx_coin_ledger_created ON coin_ledger (created_at)',
  );
  late final Index idxCoinLedgerRef = Index(
    'idx_coin_ledger_ref',
    'CREATE UNIQUE INDEX idx_coin_ledger_ref ON coin_ledger (ref_id)',
  );
  late final Index idxInventoryEquipped = Index(
    'idx_inventory_equipped',
    'CREATE INDEX idx_inventory_equipped ON inventory (equipped)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    appSettings,
    libraryShows,
    libraryEpisodes,
    subtitleTracks,
    subtitleLines,
    dictionarySources,
    dictTerms,
    dictKanji,
    knownWords,
    deckOptions,
    decks,
    tags,
    notes,
    noteTags,
    cards,
    reviews,
    mediaAssets,
    noteMedia,
    mediaJobs,
    savedFilters,
    aiProfiles,
    aiThreads,
    aiMessages,
    aiCache,
    wordNotes,
    achievements,
    userAchievements,
    coinLedger,
    shopItems,
    inventory,
    idxLibraryShowsAnilist,
    idxLibraryEpisodesShow,
    idxLibraryEpisodesShowNumber,
    idxSubtitleTracksEpisode,
    idxSubtitleLinesTrackStart,
    idxSubtitleLinesTrackLine,
    idxDictionarySourcesEnabledPriority,
    idxDictTermsExpression,
    idxDictTermsReading,
    idxDictTermsExprSource,
    idxDictKanjiCharacter,
    idxDictKanjiSourceCharacter,
    idxKnownWordsExpressionReading,
    idxDecksParent,
    idxDecksPath,
    idxNotesDeck,
    idxNotesSourceShow,
    idxNotesExpression,
    idxNotesCreated,
    idxNoteTagsTag,
    idxCardsNote,
    idxCardsState,
    idxCardsType,
    idxCardsDue,
    idxReviewsCard,
    idxReviewsReviewed,
    idxMediaKind,
    idxNoteMediaMedia,
    idxMediaJobsStatus,
    idxAiThreadsLine,
    idxAiMessagesThread,
    idxAiCacheExpires,
    idxWordNotesExpression,
    idxWordNotesLookup,
    idxUserAchievementsUnlocked,
    idxCoinLedgerCreated,
    idxCoinLedgerRef,
    idxInventoryEquipped,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'library_shows',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('library_episodes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'library_episodes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('subtitle_tracks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'subtitle_tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('subtitle_lines', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'dictionary_sources',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('dict_terms', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'dictionary_sources',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('dict_kanji', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'decks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('decks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'decks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('notes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'library_shows',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('notes', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'library_episodes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('notes', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'notes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('note_tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tags',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('note_tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'notes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cards', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cards',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reviews', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'notes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('note_media', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'notes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('media_jobs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'library_episodes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('ai_threads', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'subtitle_lines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('ai_threads', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ai_threads',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('ai_messages', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'achievements',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('user_achievements', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'shop_items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('inventory', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSetting>(table),
                  BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;
typedef $$LibraryShowsTableCreateCompanionBuilder =
    LibraryShowsCompanion Function({
      required String id,
      required String title,
      Value<String?> titleRomaji,
      Value<String?> titleNative,
      Value<int?> anilistId,
      Value<String?> coverPath,
      Value<String?> bannerPath,
      Value<String?> description,
      Value<String> genresJson,
      Value<int?> totalEpisodes,
      Value<int?> seasonYear,
      Value<String?> format,
      Value<String?> status,
      Value<String?> metadataJson,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$LibraryShowsTableUpdateCompanionBuilder =
    LibraryShowsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String?> titleRomaji,
      Value<String?> titleNative,
      Value<int?> anilistId,
      Value<String?> coverPath,
      Value<String?> bannerPath,
      Value<String?> description,
      Value<String> genresJson,
      Value<int?> totalEpisodes,
      Value<int?> seasonYear,
      Value<String?> format,
      Value<String?> status,
      Value<String?> metadataJson,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$LibraryShowsTableReferences
    extends BaseReferences<_$AppDatabase, $LibraryShowsTable, LibraryShowRow> {
  $$LibraryShowsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$LibraryEpisodesTable, List<LibraryEpisodeRow>>
  _libraryEpisodesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.libraryEpisodes,
    aliasName: 'library_shows__id__library_episodes__show_id',
  );

  $$LibraryEpisodesTableProcessedTableManager get libraryEpisodesRefs {
    final manager = $$LibraryEpisodesTableTableManager(
      $_db,
      $_db.libraryEpisodes,
    ).filter((f) => f.showId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _libraryEpisodesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NotesTable, List<NoteRow>> _notesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.notes,
    aliasName: 'library_shows__id__notes__source_show_id',
  );

  $$NotesTableProcessedTableManager get notesRefs {
    final manager = $$NotesTableTableManager(
      $_db,
      $_db.notes,
    ).filter((f) => f.sourceShowId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_notesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LibraryShowsTableFilterComposer
    extends Composer<_$AppDatabase, $LibraryShowsTable> {
  $$LibraryShowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleRomaji => $composableBuilder(
    column: $table.titleRomaji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleNative => $composableBuilder(
    column: $table.titleNative,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get anilistId => $composableBuilder(
    column: $table.anilistId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverPath => $composableBuilder(
    column: $table.coverPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bannerPath => $composableBuilder(
    column: $table.bannerPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genresJson => $composableBuilder(
    column: $table.genresJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalEpisodes => $composableBuilder(
    column: $table.totalEpisodes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seasonYear => $composableBuilder(
    column: $table.seasonYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> libraryEpisodesRefs(
    Expression<bool> Function($$LibraryEpisodesTableFilterComposer f) f,
  ) {
    final $$LibraryEpisodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.libraryEpisodes,
      getReferencedColumn: (t) => t.showId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryEpisodesTableFilterComposer(
            $db: $db,
            $table: $db.libraryEpisodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> notesRefs(
    Expression<bool> Function($$NotesTableFilterComposer f) f,
  ) {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.sourceShowId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LibraryShowsTableOrderingComposer
    extends Composer<_$AppDatabase, $LibraryShowsTable> {
  $$LibraryShowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleRomaji => $composableBuilder(
    column: $table.titleRomaji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleNative => $composableBuilder(
    column: $table.titleNative,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get anilistId => $composableBuilder(
    column: $table.anilistId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverPath => $composableBuilder(
    column: $table.coverPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bannerPath => $composableBuilder(
    column: $table.bannerPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genresJson => $composableBuilder(
    column: $table.genresJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalEpisodes => $composableBuilder(
    column: $table.totalEpisodes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seasonYear => $composableBuilder(
    column: $table.seasonYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LibraryShowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LibraryShowsTable> {
  $$LibraryShowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get titleRomaji => $composableBuilder(
    column: $table.titleRomaji,
    builder: (column) => column,
  );

  GeneratedColumn<String> get titleNative => $composableBuilder(
    column: $table.titleNative,
    builder: (column) => column,
  );

  GeneratedColumn<int> get anilistId =>
      $composableBuilder(column: $table.anilistId, builder: (column) => column);

  GeneratedColumn<String> get coverPath =>
      $composableBuilder(column: $table.coverPath, builder: (column) => column);

  GeneratedColumn<String> get bannerPath => $composableBuilder(
    column: $table.bannerPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get genresJson => $composableBuilder(
    column: $table.genresJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalEpisodes => $composableBuilder(
    column: $table.totalEpisodes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seasonYear => $composableBuilder(
    column: $table.seasonYear,
    builder: (column) => column,
  );

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> libraryEpisodesRefs<T extends Object>(
    Expression<T> Function($$LibraryEpisodesTableAnnotationComposer a) f,
  ) {
    final $$LibraryEpisodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.libraryEpisodes,
      getReferencedColumn: (t) => t.showId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryEpisodesTableAnnotationComposer(
            $db: $db,
            $table: $db.libraryEpisodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> notesRefs<T extends Object>(
    Expression<T> Function($$NotesTableAnnotationComposer a) f,
  ) {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.sourceShowId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LibraryShowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LibraryShowsTable,
          LibraryShowRow,
          $$LibraryShowsTableFilterComposer,
          $$LibraryShowsTableOrderingComposer,
          $$LibraryShowsTableAnnotationComposer,
          $$LibraryShowsTableCreateCompanionBuilder,
          $$LibraryShowsTableUpdateCompanionBuilder,
          (LibraryShowRow, $$LibraryShowsTableReferences),
          LibraryShowRow,
          PrefetchHooks Function({bool libraryEpisodesRefs, bool notesRefs})
        > {
  $$LibraryShowsTableTableManager(_$AppDatabase db, $LibraryShowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LibraryShowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LibraryShowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LibraryShowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> titleRomaji = const Value.absent(),
                Value<String?> titleNative = const Value.absent(),
                Value<int?> anilistId = const Value.absent(),
                Value<String?> coverPath = const Value.absent(),
                Value<String?> bannerPath = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String> genresJson = const Value.absent(),
                Value<int?> totalEpisodes = const Value.absent(),
                Value<int?> seasonYear = const Value.absent(),
                Value<String?> format = const Value.absent(),
                Value<String?> status = const Value.absent(),
                Value<String?> metadataJson = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LibraryShowsCompanion(
                id: id,
                title: title,
                titleRomaji: titleRomaji,
                titleNative: titleNative,
                anilistId: anilistId,
                coverPath: coverPath,
                bannerPath: bannerPath,
                description: description,
                genresJson: genresJson,
                totalEpisodes: totalEpisodes,
                seasonYear: seasonYear,
                format: format,
                status: status,
                metadataJson: metadataJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String?> titleRomaji = const Value.absent(),
                Value<String?> titleNative = const Value.absent(),
                Value<int?> anilistId = const Value.absent(),
                Value<String?> coverPath = const Value.absent(),
                Value<String?> bannerPath = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String> genresJson = const Value.absent(),
                Value<int?> totalEpisodes = const Value.absent(),
                Value<int?> seasonYear = const Value.absent(),
                Value<String?> format = const Value.absent(),
                Value<String?> status = const Value.absent(),
                Value<String?> metadataJson = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => LibraryShowsCompanion.insert(
                id: id,
                title: title,
                titleRomaji: titleRomaji,
                titleNative: titleNative,
                anilistId: anilistId,
                coverPath: coverPath,
                bannerPath: bannerPath,
                description: description,
                genresJson: genresJson,
                totalEpisodes: totalEpisodes,
                seasonYear: seasonYear,
                format: format,
                status: status,
                metadataJson: metadataJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LibraryShowsTable, LibraryShowRow>(table),
                  $$LibraryShowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({libraryEpisodesRefs = false, notesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (libraryEpisodesRefs) db.libraryEpisodes,
                    if (notesRefs) db.notes,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (libraryEpisodesRefs)
                        await $_getPrefetchedDataByColumns<
                          LibraryShowRow,
                          $LibraryShowsTable,
                          LibraryEpisodeRow,
                          $LibraryEpisodesTable
                        >(
                          currentTable: table,
                          referencedTable: $$LibraryShowsTableReferences
                              ._libraryEpisodesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibraryShowsTableReferences(
                                db,
                                table,
                                p0,
                              ).libraryEpisodesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'show_id',
                          typedResults: items,
                        ),
                      if (notesRefs)
                        await $_getPrefetchedDataByColumns<
                          LibraryShowRow,
                          $LibraryShowsTable,
                          NoteRow,
                          $NotesTable
                        >(
                          currentTable: table,
                          referencedTable: $$LibraryShowsTableReferences
                              ._notesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibraryShowsTableReferences(
                                db,
                                table,
                                p0,
                              ).notesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_show_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LibraryShowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LibraryShowsTable,
      LibraryShowRow,
      $$LibraryShowsTableFilterComposer,
      $$LibraryShowsTableOrderingComposer,
      $$LibraryShowsTableAnnotationComposer,
      $$LibraryShowsTableCreateCompanionBuilder,
      $$LibraryShowsTableUpdateCompanionBuilder,
      (LibraryShowRow, $$LibraryShowsTableReferences),
      LibraryShowRow,
      PrefetchHooks Function({bool libraryEpisodesRefs, bool notesRefs})
    >;
typedef $$LibraryEpisodesTableCreateCompanionBuilder =
    LibraryEpisodesCompanion Function({
      required String id,
      required String showId,
      Value<double?> number,
      Value<String?> title,
      required String videoPath,
      Value<String?> videoHash,
      Value<String?> thumbnailPath,
      Value<int?> durationMs,
      Value<int> lastPositionMs,
      Value<int> watchedMs,
      Value<bool> finished,
      required int addedAt,
      required int updatedAt,
      Value<String?> metadataJson,
      Value<int> rowid,
    });
typedef $$LibraryEpisodesTableUpdateCompanionBuilder =
    LibraryEpisodesCompanion Function({
      Value<String> id,
      Value<String> showId,
      Value<double?> number,
      Value<String?> title,
      Value<String> videoPath,
      Value<String?> videoHash,
      Value<String?> thumbnailPath,
      Value<int?> durationMs,
      Value<int> lastPositionMs,
      Value<int> watchedMs,
      Value<bool> finished,
      Value<int> addedAt,
      Value<int> updatedAt,
      Value<String?> metadataJson,
      Value<int> rowid,
    });

final class $$LibraryEpisodesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $LibraryEpisodesTable,
          LibraryEpisodeRow
        > {
  $$LibraryEpisodesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LibraryShowsTable _showIdTable(_$AppDatabase db) => db.libraryShows
      .createAlias('library_episodes__show_id__library_shows__id');

  $$LibraryShowsTableProcessedTableManager get showId {
    final $_column = $_itemColumn<String>('show_id')!;

    final manager = $$LibraryShowsTableTableManager(
      $_db,
      $_db.libraryShows,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_showIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SubtitleTracksTable, List<SubtitleTrackRow>>
  _subtitleTracksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.subtitleTracks,
    aliasName: 'library_episodes__id__subtitle_tracks__episode_id',
  );

  $$SubtitleTracksTableProcessedTableManager get subtitleTracksRefs {
    final manager = $$SubtitleTracksTableTableManager(
      $_db,
      $_db.subtitleTracks,
    ).filter((f) => f.episodeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_subtitleTracksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NotesTable, List<NoteRow>> _notesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.notes,
    aliasName: 'library_episodes__id__notes__source_episode_id',
  );

  $$NotesTableProcessedTableManager get notesRefs {
    final manager = $$NotesTableTableManager($_db, $_db.notes).filter(
      (f) => f.sourceEpisodeId.id.sqlEquals($_itemColumn<String>('id')!),
    );

    final cache = $_typedResult.readTableOrNull(_notesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AiThreadsTable, List<AiThreadRow>>
  _aiThreadsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.aiThreads,
    aliasName: 'library_episodes__id__ai_threads__episode_id',
  );

  $$AiThreadsTableProcessedTableManager get aiThreadsRefs {
    final manager = $$AiThreadsTableTableManager(
      $_db,
      $_db.aiThreads,
    ).filter((f) => f.episodeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_aiThreadsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LibraryEpisodesTableFilterComposer
    extends Composer<_$AppDatabase, $LibraryEpisodesTable> {
  $$LibraryEpisodesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get videoPath => $composableBuilder(
    column: $table.videoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get videoHash => $composableBuilder(
    column: $table.videoHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastPositionMs => $composableBuilder(
    column: $table.lastPositionMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get watchedMs => $composableBuilder(
    column: $table.watchedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get finished => $composableBuilder(
    column: $table.finished,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => ColumnFilters(column),
  );

  $$LibraryShowsTableFilterComposer get showId {
    final $$LibraryShowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.showId,
      referencedTable: $db.libraryShows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryShowsTableFilterComposer(
            $db: $db,
            $table: $db.libraryShows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> subtitleTracksRefs(
    Expression<bool> Function($$SubtitleTracksTableFilterComposer f) f,
  ) {
    final $$SubtitleTracksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subtitleTracks,
      getReferencedColumn: (t) => t.episodeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubtitleTracksTableFilterComposer(
            $db: $db,
            $table: $db.subtitleTracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> notesRefs(
    Expression<bool> Function($$NotesTableFilterComposer f) f,
  ) {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.sourceEpisodeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> aiThreadsRefs(
    Expression<bool> Function($$AiThreadsTableFilterComposer f) f,
  ) {
    final $$AiThreadsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.aiThreads,
      getReferencedColumn: (t) => t.episodeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AiThreadsTableFilterComposer(
            $db: $db,
            $table: $db.aiThreads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LibraryEpisodesTableOrderingComposer
    extends Composer<_$AppDatabase, $LibraryEpisodesTable> {
  $$LibraryEpisodesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get videoPath => $composableBuilder(
    column: $table.videoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get videoHash => $composableBuilder(
    column: $table.videoHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastPositionMs => $composableBuilder(
    column: $table.lastPositionMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get watchedMs => $composableBuilder(
    column: $table.watchedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get finished => $composableBuilder(
    column: $table.finished,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$LibraryShowsTableOrderingComposer get showId {
    final $$LibraryShowsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.showId,
      referencedTable: $db.libraryShows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryShowsTableOrderingComposer(
            $db: $db,
            $table: $db.libraryShows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LibraryEpisodesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LibraryEpisodesTable> {
  $$LibraryEpisodesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get videoPath =>
      $composableBuilder(column: $table.videoPath, builder: (column) => column);

  GeneratedColumn<String> get videoHash =>
      $composableBuilder(column: $table.videoHash, builder: (column) => column);

  GeneratedColumn<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastPositionMs => $composableBuilder(
    column: $table.lastPositionMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get watchedMs =>
      $composableBuilder(column: $table.watchedMs, builder: (column) => column);

  GeneratedColumn<bool> get finished =>
      $composableBuilder(column: $table.finished, builder: (column) => column);

  GeneratedColumn<int> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => column,
  );

  $$LibraryShowsTableAnnotationComposer get showId {
    final $$LibraryShowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.showId,
      referencedTable: $db.libraryShows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryShowsTableAnnotationComposer(
            $db: $db,
            $table: $db.libraryShows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> subtitleTracksRefs<T extends Object>(
    Expression<T> Function($$SubtitleTracksTableAnnotationComposer a) f,
  ) {
    final $$SubtitleTracksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subtitleTracks,
      getReferencedColumn: (t) => t.episodeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubtitleTracksTableAnnotationComposer(
            $db: $db,
            $table: $db.subtitleTracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> notesRefs<T extends Object>(
    Expression<T> Function($$NotesTableAnnotationComposer a) f,
  ) {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.sourceEpisodeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> aiThreadsRefs<T extends Object>(
    Expression<T> Function($$AiThreadsTableAnnotationComposer a) f,
  ) {
    final $$AiThreadsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.aiThreads,
      getReferencedColumn: (t) => t.episodeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AiThreadsTableAnnotationComposer(
            $db: $db,
            $table: $db.aiThreads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LibraryEpisodesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LibraryEpisodesTable,
          LibraryEpisodeRow,
          $$LibraryEpisodesTableFilterComposer,
          $$LibraryEpisodesTableOrderingComposer,
          $$LibraryEpisodesTableAnnotationComposer,
          $$LibraryEpisodesTableCreateCompanionBuilder,
          $$LibraryEpisodesTableUpdateCompanionBuilder,
          (LibraryEpisodeRow, $$LibraryEpisodesTableReferences),
          LibraryEpisodeRow,
          PrefetchHooks Function({
            bool showId,
            bool subtitleTracksRefs,
            bool notesRefs,
            bool aiThreadsRefs,
          })
        > {
  $$LibraryEpisodesTableTableManager(
    _$AppDatabase db,
    $LibraryEpisodesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LibraryEpisodesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LibraryEpisodesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LibraryEpisodesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> showId = const Value.absent(),
                Value<double?> number = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String> videoPath = const Value.absent(),
                Value<String?> videoHash = const Value.absent(),
                Value<String?> thumbnailPath = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int> lastPositionMs = const Value.absent(),
                Value<int> watchedMs = const Value.absent(),
                Value<bool> finished = const Value.absent(),
                Value<int> addedAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String?> metadataJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LibraryEpisodesCompanion(
                id: id,
                showId: showId,
                number: number,
                title: title,
                videoPath: videoPath,
                videoHash: videoHash,
                thumbnailPath: thumbnailPath,
                durationMs: durationMs,
                lastPositionMs: lastPositionMs,
                watchedMs: watchedMs,
                finished: finished,
                addedAt: addedAt,
                updatedAt: updatedAt,
                metadataJson: metadataJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String showId,
                Value<double?> number = const Value.absent(),
                Value<String?> title = const Value.absent(),
                required String videoPath,
                Value<String?> videoHash = const Value.absent(),
                Value<String?> thumbnailPath = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int> lastPositionMs = const Value.absent(),
                Value<int> watchedMs = const Value.absent(),
                Value<bool> finished = const Value.absent(),
                required int addedAt,
                required int updatedAt,
                Value<String?> metadataJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LibraryEpisodesCompanion.insert(
                id: id,
                showId: showId,
                number: number,
                title: title,
                videoPath: videoPath,
                videoHash: videoHash,
                thumbnailPath: thumbnailPath,
                durationMs: durationMs,
                lastPositionMs: lastPositionMs,
                watchedMs: watchedMs,
                finished: finished,
                addedAt: addedAt,
                updatedAt: updatedAt,
                metadataJson: metadataJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LibraryEpisodesTable, LibraryEpisodeRow>(table),
                  $$LibraryEpisodesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                showId = false,
                subtitleTracksRefs = false,
                notesRefs = false,
                aiThreadsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (subtitleTracksRefs) db.subtitleTracks,
                    if (notesRefs) db.notes,
                    if (aiThreadsRefs) db.aiThreads,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (showId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.showId,
                            referencedTable: $$LibraryEpisodesTableReferences
                                ._showIdTable(db),
                            referencedColumn: $$LibraryEpisodesTableReferences
                                ._showIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (subtitleTracksRefs)
                        await $_getPrefetchedDataByColumns<
                          LibraryEpisodeRow,
                          $LibraryEpisodesTable,
                          SubtitleTrackRow,
                          $SubtitleTracksTable
                        >(
                          currentTable: table,
                          referencedTable: $$LibraryEpisodesTableReferences
                              ._subtitleTracksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibraryEpisodesTableReferences(
                                db,
                                table,
                                p0,
                              ).subtitleTracksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'episode_id',
                          typedResults: items,
                        ),
                      if (notesRefs)
                        await $_getPrefetchedDataByColumns<
                          LibraryEpisodeRow,
                          $LibraryEpisodesTable,
                          NoteRow,
                          $NotesTable
                        >(
                          currentTable: table,
                          referencedTable: $$LibraryEpisodesTableReferences
                              ._notesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibraryEpisodesTableReferences(
                                db,
                                table,
                                p0,
                              ).notesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_episode_id',
                          typedResults: items,
                        ),
                      if (aiThreadsRefs)
                        await $_getPrefetchedDataByColumns<
                          LibraryEpisodeRow,
                          $LibraryEpisodesTable,
                          AiThreadRow,
                          $AiThreadsTable
                        >(
                          currentTable: table,
                          referencedTable: $$LibraryEpisodesTableReferences
                              ._aiThreadsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibraryEpisodesTableReferences(
                                db,
                                table,
                                p0,
                              ).aiThreadsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'episode_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LibraryEpisodesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LibraryEpisodesTable,
      LibraryEpisodeRow,
      $$LibraryEpisodesTableFilterComposer,
      $$LibraryEpisodesTableOrderingComposer,
      $$LibraryEpisodesTableAnnotationComposer,
      $$LibraryEpisodesTableCreateCompanionBuilder,
      $$LibraryEpisodesTableUpdateCompanionBuilder,
      (LibraryEpisodeRow, $$LibraryEpisodesTableReferences),
      LibraryEpisodeRow,
      PrefetchHooks Function({
        bool showId,
        bool subtitleTracksRefs,
        bool notesRefs,
        bool aiThreadsRefs,
      })
    >;
typedef $$SubtitleTracksTableCreateCompanionBuilder =
    SubtitleTracksCompanion Function({
      required String id,
      required String episodeId,
      Value<String> language,
      required String format,
      required String path,
      Value<int> offsetMs,
      Value<bool> isPrimary,
      Value<String> encoding,
      Value<String?> metaJson,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$SubtitleTracksTableUpdateCompanionBuilder =
    SubtitleTracksCompanion Function({
      Value<String> id,
      Value<String> episodeId,
      Value<String> language,
      Value<String> format,
      Value<String> path,
      Value<int> offsetMs,
      Value<bool> isPrimary,
      Value<String> encoding,
      Value<String?> metaJson,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $$SubtitleTracksTableReferences
    extends
        BaseReferences<_$AppDatabase, $SubtitleTracksTable, SubtitleTrackRow> {
  $$SubtitleTracksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LibraryEpisodesTable _episodeIdTable(_$AppDatabase db) => db
      .libraryEpisodes
      .createAlias('subtitle_tracks__episode_id__library_episodes__id');

  $$LibraryEpisodesTableProcessedTableManager get episodeId {
    final $_column = $_itemColumn<String>('episode_id')!;

    final manager = $$LibraryEpisodesTableTableManager(
      $_db,
      $_db.libraryEpisodes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_episodeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SubtitleLinesTable, List<SubtitleLineRow>>
  _subtitleLinesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.subtitleLines,
    aliasName: 'subtitle_tracks__id__subtitle_lines__track_id',
  );

  $$SubtitleLinesTableProcessedTableManager get subtitleLinesRefs {
    final manager = $$SubtitleLinesTableTableManager(
      $_db,
      $_db.subtitleLines,
    ).filter((f) => f.trackId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_subtitleLinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SubtitleTracksTableFilterComposer
    extends Composer<_$AppDatabase, $SubtitleTracksTable> {
  $$SubtitleTracksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get offsetMs => $composableBuilder(
    column: $table.offsetMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get encoding => $composableBuilder(
    column: $table.encoding,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metaJson => $composableBuilder(
    column: $table.metaJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$LibraryEpisodesTableFilterComposer get episodeId {
    final $$LibraryEpisodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.episodeId,
      referencedTable: $db.libraryEpisodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryEpisodesTableFilterComposer(
            $db: $db,
            $table: $db.libraryEpisodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> subtitleLinesRefs(
    Expression<bool> Function($$SubtitleLinesTableFilterComposer f) f,
  ) {
    final $$SubtitleLinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subtitleLines,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubtitleLinesTableFilterComposer(
            $db: $db,
            $table: $db.subtitleLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SubtitleTracksTableOrderingComposer
    extends Composer<_$AppDatabase, $SubtitleTracksTable> {
  $$SubtitleTracksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get offsetMs => $composableBuilder(
    column: $table.offsetMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get encoding => $composableBuilder(
    column: $table.encoding,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metaJson => $composableBuilder(
    column: $table.metaJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$LibraryEpisodesTableOrderingComposer get episodeId {
    final $$LibraryEpisodesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.episodeId,
      referencedTable: $db.libraryEpisodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryEpisodesTableOrderingComposer(
            $db: $db,
            $table: $db.libraryEpisodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubtitleTracksTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubtitleTracksTable> {
  $$SubtitleTracksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<int> get offsetMs =>
      $composableBuilder(column: $table.offsetMs, builder: (column) => column);

  GeneratedColumn<bool> get isPrimary =>
      $composableBuilder(column: $table.isPrimary, builder: (column) => column);

  GeneratedColumn<String> get encoding =>
      $composableBuilder(column: $table.encoding, builder: (column) => column);

  GeneratedColumn<String> get metaJson =>
      $composableBuilder(column: $table.metaJson, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$LibraryEpisodesTableAnnotationComposer get episodeId {
    final $$LibraryEpisodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.episodeId,
      referencedTable: $db.libraryEpisodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryEpisodesTableAnnotationComposer(
            $db: $db,
            $table: $db.libraryEpisodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> subtitleLinesRefs<T extends Object>(
    Expression<T> Function($$SubtitleLinesTableAnnotationComposer a) f,
  ) {
    final $$SubtitleLinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subtitleLines,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubtitleLinesTableAnnotationComposer(
            $db: $db,
            $table: $db.subtitleLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SubtitleTracksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubtitleTracksTable,
          SubtitleTrackRow,
          $$SubtitleTracksTableFilterComposer,
          $$SubtitleTracksTableOrderingComposer,
          $$SubtitleTracksTableAnnotationComposer,
          $$SubtitleTracksTableCreateCompanionBuilder,
          $$SubtitleTracksTableUpdateCompanionBuilder,
          (SubtitleTrackRow, $$SubtitleTracksTableReferences),
          SubtitleTrackRow,
          PrefetchHooks Function({bool episodeId, bool subtitleLinesRefs})
        > {
  $$SubtitleTracksTableTableManager(
    _$AppDatabase db,
    $SubtitleTracksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubtitleTracksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubtitleTracksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubtitleTracksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> episodeId = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> format = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<int> offsetMs = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                Value<String> encoding = const Value.absent(),
                Value<String?> metaJson = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubtitleTracksCompanion(
                id: id,
                episodeId: episodeId,
                language: language,
                format: format,
                path: path,
                offsetMs: offsetMs,
                isPrimary: isPrimary,
                encoding: encoding,
                metaJson: metaJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String episodeId,
                Value<String> language = const Value.absent(),
                required String format,
                required String path,
                Value<int> offsetMs = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                Value<String> encoding = const Value.absent(),
                Value<String?> metaJson = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => SubtitleTracksCompanion.insert(
                id: id,
                episodeId: episodeId,
                language: language,
                format: format,
                path: path,
                offsetMs: offsetMs,
                isPrimary: isPrimary,
                encoding: encoding,
                metaJson: metaJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SubtitleTracksTable, SubtitleTrackRow>(table),
                  $$SubtitleTracksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({episodeId = false, subtitleLinesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (subtitleLinesRefs) db.subtitleLines,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (episodeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.episodeId,
                            referencedTable: $$SubtitleTracksTableReferences
                                ._episodeIdTable(db),
                            referencedColumn: $$SubtitleTracksTableReferences
                                ._episodeIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (subtitleLinesRefs)
                        await $_getPrefetchedDataByColumns<
                          SubtitleTrackRow,
                          $SubtitleTracksTable,
                          SubtitleLineRow,
                          $SubtitleLinesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SubtitleTracksTableReferences
                              ._subtitleLinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SubtitleTracksTableReferences(
                                db,
                                table,
                                p0,
                              ).subtitleLinesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'track_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SubtitleTracksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubtitleTracksTable,
      SubtitleTrackRow,
      $$SubtitleTracksTableFilterComposer,
      $$SubtitleTracksTableOrderingComposer,
      $$SubtitleTracksTableAnnotationComposer,
      $$SubtitleTracksTableCreateCompanionBuilder,
      $$SubtitleTracksTableUpdateCompanionBuilder,
      (SubtitleTrackRow, $$SubtitleTracksTableReferences),
      SubtitleTrackRow,
      PrefetchHooks Function({bool episodeId, bool subtitleLinesRefs})
    >;
typedef $$SubtitleLinesTableCreateCompanionBuilder =
    SubtitleLinesCompanion Function({
      Value<int> id,
      required String trackId,
      required int lineIndex,
      required int startMs,
      required int endMs,
      required String lineText,
      required String rawText,
      Value<String?> style,
      Value<bool> isSign,
      Value<String?> translation,
      Value<String?> metaJson,
    });
typedef $$SubtitleLinesTableUpdateCompanionBuilder =
    SubtitleLinesCompanion Function({
      Value<int> id,
      Value<String> trackId,
      Value<int> lineIndex,
      Value<int> startMs,
      Value<int> endMs,
      Value<String> lineText,
      Value<String> rawText,
      Value<String?> style,
      Value<bool> isSign,
      Value<String?> translation,
      Value<String?> metaJson,
    });

final class $$SubtitleLinesTableReferences
    extends
        BaseReferences<_$AppDatabase, $SubtitleLinesTable, SubtitleLineRow> {
  $$SubtitleLinesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SubtitleTracksTable _trackIdTable(_$AppDatabase db) => db
      .subtitleTracks
      .createAlias('subtitle_lines__track_id__subtitle_tracks__id');

  $$SubtitleTracksTableProcessedTableManager get trackId {
    final $_column = $_itemColumn<String>('track_id')!;

    final manager = $$SubtitleTracksTableTableManager(
      $_db,
      $_db.subtitleTracks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_trackIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AiThreadsTable, List<AiThreadRow>>
  _aiThreadsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.aiThreads,
    aliasName: 'subtitle_lines__id__ai_threads__line_id',
  );

  $$AiThreadsTableProcessedTableManager get aiThreadsRefs {
    final manager = $$AiThreadsTableTableManager(
      $_db,
      $_db.aiThreads,
    ).filter((f) => f.lineId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_aiThreadsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SubtitleLinesTableFilterComposer
    extends Composer<_$AppDatabase, $SubtitleLinesTable> {
  $$SubtitleLinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lineIndex => $composableBuilder(
    column: $table.lineIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMs => $composableBuilder(
    column: $table.startMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endMs => $composableBuilder(
    column: $table.endMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lineText => $composableBuilder(
    column: $table.lineText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get style => $composableBuilder(
    column: $table.style,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSign => $composableBuilder(
    column: $table.isSign,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metaJson => $composableBuilder(
    column: $table.metaJson,
    builder: (column) => ColumnFilters(column),
  );

  $$SubtitleTracksTableFilterComposer get trackId {
    final $$SubtitleTracksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.subtitleTracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubtitleTracksTableFilterComposer(
            $db: $db,
            $table: $db.subtitleTracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> aiThreadsRefs(
    Expression<bool> Function($$AiThreadsTableFilterComposer f) f,
  ) {
    final $$AiThreadsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.aiThreads,
      getReferencedColumn: (t) => t.lineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AiThreadsTableFilterComposer(
            $db: $db,
            $table: $db.aiThreads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SubtitleLinesTableOrderingComposer
    extends Composer<_$AppDatabase, $SubtitleLinesTable> {
  $$SubtitleLinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lineIndex => $composableBuilder(
    column: $table.lineIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMs => $composableBuilder(
    column: $table.startMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endMs => $composableBuilder(
    column: $table.endMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lineText => $composableBuilder(
    column: $table.lineText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get style => $composableBuilder(
    column: $table.style,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSign => $composableBuilder(
    column: $table.isSign,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metaJson => $composableBuilder(
    column: $table.metaJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$SubtitleTracksTableOrderingComposer get trackId {
    final $$SubtitleTracksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.subtitleTracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubtitleTracksTableOrderingComposer(
            $db: $db,
            $table: $db.subtitleTracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubtitleLinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubtitleLinesTable> {
  $$SubtitleLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get lineIndex =>
      $composableBuilder(column: $table.lineIndex, builder: (column) => column);

  GeneratedColumn<int> get startMs =>
      $composableBuilder(column: $table.startMs, builder: (column) => column);

  GeneratedColumn<int> get endMs =>
      $composableBuilder(column: $table.endMs, builder: (column) => column);

  GeneratedColumn<String> get lineText =>
      $composableBuilder(column: $table.lineText, builder: (column) => column);

  GeneratedColumn<String> get rawText =>
      $composableBuilder(column: $table.rawText, builder: (column) => column);

  GeneratedColumn<String> get style =>
      $composableBuilder(column: $table.style, builder: (column) => column);

  GeneratedColumn<bool> get isSign =>
      $composableBuilder(column: $table.isSign, builder: (column) => column);

  GeneratedColumn<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get metaJson =>
      $composableBuilder(column: $table.metaJson, builder: (column) => column);

  $$SubtitleTracksTableAnnotationComposer get trackId {
    final $$SubtitleTracksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.subtitleTracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubtitleTracksTableAnnotationComposer(
            $db: $db,
            $table: $db.subtitleTracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> aiThreadsRefs<T extends Object>(
    Expression<T> Function($$AiThreadsTableAnnotationComposer a) f,
  ) {
    final $$AiThreadsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.aiThreads,
      getReferencedColumn: (t) => t.lineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AiThreadsTableAnnotationComposer(
            $db: $db,
            $table: $db.aiThreads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SubtitleLinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubtitleLinesTable,
          SubtitleLineRow,
          $$SubtitleLinesTableFilterComposer,
          $$SubtitleLinesTableOrderingComposer,
          $$SubtitleLinesTableAnnotationComposer,
          $$SubtitleLinesTableCreateCompanionBuilder,
          $$SubtitleLinesTableUpdateCompanionBuilder,
          (SubtitleLineRow, $$SubtitleLinesTableReferences),
          SubtitleLineRow,
          PrefetchHooks Function({bool trackId, bool aiThreadsRefs})
        > {
  $$SubtitleLinesTableTableManager(_$AppDatabase db, $SubtitleLinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubtitleLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubtitleLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubtitleLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> trackId = const Value.absent(),
                Value<int> lineIndex = const Value.absent(),
                Value<int> startMs = const Value.absent(),
                Value<int> endMs = const Value.absent(),
                Value<String> lineText = const Value.absent(),
                Value<String> rawText = const Value.absent(),
                Value<String?> style = const Value.absent(),
                Value<bool> isSign = const Value.absent(),
                Value<String?> translation = const Value.absent(),
                Value<String?> metaJson = const Value.absent(),
              }) => SubtitleLinesCompanion(
                id: id,
                trackId: trackId,
                lineIndex: lineIndex,
                startMs: startMs,
                endMs: endMs,
                lineText: lineText,
                rawText: rawText,
                style: style,
                isSign: isSign,
                translation: translation,
                metaJson: metaJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String trackId,
                required int lineIndex,
                required int startMs,
                required int endMs,
                required String lineText,
                required String rawText,
                Value<String?> style = const Value.absent(),
                Value<bool> isSign = const Value.absent(),
                Value<String?> translation = const Value.absent(),
                Value<String?> metaJson = const Value.absent(),
              }) => SubtitleLinesCompanion.insert(
                id: id,
                trackId: trackId,
                lineIndex: lineIndex,
                startMs: startMs,
                endMs: endMs,
                lineText: lineText,
                rawText: rawText,
                style: style,
                isSign: isSign,
                translation: translation,
                metaJson: metaJson,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SubtitleLinesTable, SubtitleLineRow>(table),
                  $$SubtitleLinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({trackId = false, aiThreadsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (aiThreadsRefs) db.aiThreads],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (trackId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.trackId,
                        referencedTable: $$SubtitleLinesTableReferences
                            ._trackIdTable(db),
                        referencedColumn: $$SubtitleLinesTableReferences
                            ._trackIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (aiThreadsRefs)
                    await $_getPrefetchedDataByColumns<
                      SubtitleLineRow,
                      $SubtitleLinesTable,
                      AiThreadRow,
                      $AiThreadsTable
                    >(
                      currentTable: table,
                      referencedTable: $$SubtitleLinesTableReferences
                          ._aiThreadsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$SubtitleLinesTableReferences(
                            db,
                            table,
                            p0,
                          ).aiThreadsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'line_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SubtitleLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubtitleLinesTable,
      SubtitleLineRow,
      $$SubtitleLinesTableFilterComposer,
      $$SubtitleLinesTableOrderingComposer,
      $$SubtitleLinesTableAnnotationComposer,
      $$SubtitleLinesTableCreateCompanionBuilder,
      $$SubtitleLinesTableUpdateCompanionBuilder,
      (SubtitleLineRow, $$SubtitleLinesTableReferences),
      SubtitleLineRow,
      PrefetchHooks Function({bool trackId, bool aiThreadsRefs})
    >;
typedef $$DictionarySourcesTableCreateCompanionBuilder =
    DictionarySourcesCompanion Function({
      required String id,
      required String name,
      required int formatVersion,
      Value<String?> revision,
      Value<int> priority,
      Value<bool> enabled,
      Value<int> termCount,
      Value<int> kanjiCount,
      required int importedAt,
      Value<String?> metaJson,
      Value<int> rowid,
    });
typedef $$DictionarySourcesTableUpdateCompanionBuilder =
    DictionarySourcesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> formatVersion,
      Value<String?> revision,
      Value<int> priority,
      Value<bool> enabled,
      Value<int> termCount,
      Value<int> kanjiCount,
      Value<int> importedAt,
      Value<String?> metaJson,
      Value<int> rowid,
    });

final class $$DictionarySourcesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $DictionarySourcesTable,
          DictionarySourceRow
        > {
  $$DictionarySourcesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$DictTermsTable, List<DictTermRow>>
  _dictTermsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.dictTerms,
    aliasName: 'dictionary_sources__id__dict_terms__source_id',
  );

  $$DictTermsTableProcessedTableManager get dictTermsRefs {
    final manager = $$DictTermsTableTableManager(
      $_db,
      $_db.dictTerms,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_dictTermsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DictKanjiTable, List<DictKanjiRow>>
  _dictKanjiRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.dictKanji,
    aliasName: 'dictionary_sources__id__dict_kanji__source_id',
  );

  $$DictKanjiTableProcessedTableManager get dictKanjiRefs {
    final manager = $$DictKanjiTableTableManager(
      $_db,
      $_db.dictKanji,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_dictKanjiRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DictionarySourcesTableFilterComposer
    extends Composer<_$AppDatabase, $DictionarySourcesTable> {
  $$DictionarySourcesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get formatVersion => $composableBuilder(
    column: $table.formatVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get termCount => $composableBuilder(
    column: $table.termCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kanjiCount => $composableBuilder(
    column: $table.kanjiCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metaJson => $composableBuilder(
    column: $table.metaJson,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> dictTermsRefs(
    Expression<bool> Function($$DictTermsTableFilterComposer f) f,
  ) {
    final $$DictTermsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dictTerms,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DictTermsTableFilterComposer(
            $db: $db,
            $table: $db.dictTerms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dictKanjiRefs(
    Expression<bool> Function($$DictKanjiTableFilterComposer f) f,
  ) {
    final $$DictKanjiTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dictKanji,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DictKanjiTableFilterComposer(
            $db: $db,
            $table: $db.dictKanji,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DictionarySourcesTableOrderingComposer
    extends Composer<_$AppDatabase, $DictionarySourcesTable> {
  $$DictionarySourcesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get formatVersion => $composableBuilder(
    column: $table.formatVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get termCount => $composableBuilder(
    column: $table.termCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kanjiCount => $composableBuilder(
    column: $table.kanjiCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metaJson => $composableBuilder(
    column: $table.metaJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DictionarySourcesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DictionarySourcesTable> {
  $$DictionarySourcesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get formatVersion => $composableBuilder(
    column: $table.formatVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<int> get termCount =>
      $composableBuilder(column: $table.termCount, builder: (column) => column);

  GeneratedColumn<int> get kanjiCount => $composableBuilder(
    column: $table.kanjiCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get metaJson =>
      $composableBuilder(column: $table.metaJson, builder: (column) => column);

  Expression<T> dictTermsRefs<T extends Object>(
    Expression<T> Function($$DictTermsTableAnnotationComposer a) f,
  ) {
    final $$DictTermsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dictTerms,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DictTermsTableAnnotationComposer(
            $db: $db,
            $table: $db.dictTerms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> dictKanjiRefs<T extends Object>(
    Expression<T> Function($$DictKanjiTableAnnotationComposer a) f,
  ) {
    final $$DictKanjiTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dictKanji,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DictKanjiTableAnnotationComposer(
            $db: $db,
            $table: $db.dictKanji,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DictionarySourcesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DictionarySourcesTable,
          DictionarySourceRow,
          $$DictionarySourcesTableFilterComposer,
          $$DictionarySourcesTableOrderingComposer,
          $$DictionarySourcesTableAnnotationComposer,
          $$DictionarySourcesTableCreateCompanionBuilder,
          $$DictionarySourcesTableUpdateCompanionBuilder,
          (DictionarySourceRow, $$DictionarySourcesTableReferences),
          DictionarySourceRow,
          PrefetchHooks Function({bool dictTermsRefs, bool dictKanjiRefs})
        > {
  $$DictionarySourcesTableTableManager(
    _$AppDatabase db,
    $DictionarySourcesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DictionarySourcesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DictionarySourcesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DictionarySourcesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> formatVersion = const Value.absent(),
                Value<String?> revision = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> termCount = const Value.absent(),
                Value<int> kanjiCount = const Value.absent(),
                Value<int> importedAt = const Value.absent(),
                Value<String?> metaJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DictionarySourcesCompanion(
                id: id,
                name: name,
                formatVersion: formatVersion,
                revision: revision,
                priority: priority,
                enabled: enabled,
                termCount: termCount,
                kanjiCount: kanjiCount,
                importedAt: importedAt,
                metaJson: metaJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required int formatVersion,
                Value<String?> revision = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> termCount = const Value.absent(),
                Value<int> kanjiCount = const Value.absent(),
                required int importedAt,
                Value<String?> metaJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DictionarySourcesCompanion.insert(
                id: id,
                name: name,
                formatVersion: formatVersion,
                revision: revision,
                priority: priority,
                enabled: enabled,
                termCount: termCount,
                kanjiCount: kanjiCount,
                importedAt: importedAt,
                metaJson: metaJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DictionarySourcesTable, DictionarySourceRow>(
                    table,
                  ),
                  $$DictionarySourcesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({dictTermsRefs = false, dictKanjiRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (dictTermsRefs) db.dictTerms,
                    if (dictKanjiRefs) db.dictKanji,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (dictTermsRefs)
                        await $_getPrefetchedDataByColumns<
                          DictionarySourceRow,
                          $DictionarySourcesTable,
                          DictTermRow,
                          $DictTermsTable
                        >(
                          currentTable: table,
                          referencedTable: $$DictionarySourcesTableReferences
                              ._dictTermsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DictionarySourcesTableReferences(
                                db,
                                table,
                                p0,
                              ).dictTermsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_id',
                          typedResults: items,
                        ),
                      if (dictKanjiRefs)
                        await $_getPrefetchedDataByColumns<
                          DictionarySourceRow,
                          $DictionarySourcesTable,
                          DictKanjiRow,
                          $DictKanjiTable
                        >(
                          currentTable: table,
                          referencedTable: $$DictionarySourcesTableReferences
                              ._dictKanjiRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DictionarySourcesTableReferences(
                                db,
                                table,
                                p0,
                              ).dictKanjiRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DictionarySourcesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DictionarySourcesTable,
      DictionarySourceRow,
      $$DictionarySourcesTableFilterComposer,
      $$DictionarySourcesTableOrderingComposer,
      $$DictionarySourcesTableAnnotationComposer,
      $$DictionarySourcesTableCreateCompanionBuilder,
      $$DictionarySourcesTableUpdateCompanionBuilder,
      (DictionarySourceRow, $$DictionarySourcesTableReferences),
      DictionarySourceRow,
      PrefetchHooks Function({bool dictTermsRefs, bool dictKanjiRefs})
    >;
typedef $$DictTermsTableCreateCompanionBuilder = DictTermsCompanion Function({
  Value<int> id,
  required String sourceId,
  required String expression,
  Value<String?> reading,
  Value<String?> definitionTags,
  Value<String?> rules,
  Value<int> score,
  required String glossaryJson,
  Value<int?> sequence,
  Value<String?> termTags,
  Value<String?> frequencyJson,
  Value<String?> pitchJson,
});
typedef $$DictTermsTableUpdateCompanionBuilder = DictTermsCompanion Function({
  Value<int> id,
  Value<String> sourceId,
  Value<String> expression,
  Value<String?> reading,
  Value<String?> definitionTags,
  Value<String?> rules,
  Value<int> score,
  Value<String> glossaryJson,
  Value<int?> sequence,
  Value<String?> termTags,
  Value<String?> frequencyJson,
  Value<String?> pitchJson,
});

final class $$DictTermsTableReferences
    extends BaseReferences<_$AppDatabase, $DictTermsTable, DictTermRow> {
  $$DictTermsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DictionarySourcesTable _sourceIdTable(_$AppDatabase db) => db
      .dictionarySources
      .createAlias('dict_terms__source_id__dictionary_sources__id');

  $$DictionarySourcesTableProcessedTableManager get sourceId {
    final $_column = $_itemColumn<String>('source_id')!;

    final manager = $$DictionarySourcesTableTableManager(
      $_db,
      $_db.dictionarySources,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DictTermsTableFilterComposer
    extends Composer<_$AppDatabase, $DictTermsTable> {
  $$DictTermsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definitionTags => $composableBuilder(
    column: $table.definitionTags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rules => $composableBuilder(
    column: $table.rules,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get glossaryJson => $composableBuilder(
    column: $table.glossaryJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get termTags => $composableBuilder(
    column: $table.termTags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get frequencyJson => $composableBuilder(
    column: $table.frequencyJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pitchJson => $composableBuilder(
    column: $table.pitchJson,
    builder: (column) => ColumnFilters(column),
  );

  $$DictionarySourcesTableFilterComposer get sourceId {
    final $$DictionarySourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.dictionarySources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DictionarySourcesTableFilterComposer(
            $db: $db,
            $table: $db.dictionarySources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DictTermsTableOrderingComposer
    extends Composer<_$AppDatabase, $DictTermsTable> {
  $$DictTermsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definitionTags => $composableBuilder(
    column: $table.definitionTags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rules => $composableBuilder(
    column: $table.rules,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get glossaryJson => $composableBuilder(
    column: $table.glossaryJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get termTags => $composableBuilder(
    column: $table.termTags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frequencyJson => $composableBuilder(
    column: $table.frequencyJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pitchJson => $composableBuilder(
    column: $table.pitchJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$DictionarySourcesTableOrderingComposer get sourceId {
    final $$DictionarySourcesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.dictionarySources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DictionarySourcesTableOrderingComposer(
            $db: $db,
            $table: $db.dictionarySources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DictTermsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DictTermsTable> {
  $$DictTermsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reading =>
      $composableBuilder(column: $table.reading, builder: (column) => column);

  GeneratedColumn<String> get definitionTags => $composableBuilder(
    column: $table.definitionTags,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rules =>
      $composableBuilder(column: $table.rules, builder: (column) => column);

  GeneratedColumn<int> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<String> get glossaryJson => $composableBuilder(
    column: $table.glossaryJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<String> get termTags =>
      $composableBuilder(column: $table.termTags, builder: (column) => column);

  GeneratedColumn<String> get frequencyJson => $composableBuilder(
    column: $table.frequencyJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pitchJson =>
      $composableBuilder(column: $table.pitchJson, builder: (column) => column);

  $$DictionarySourcesTableAnnotationComposer get sourceId {
    final $$DictionarySourcesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sourceId,
          referencedTable: $db.dictionarySources,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DictionarySourcesTableAnnotationComposer(
                $db: $db,
                $table: $db.dictionarySources,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$DictTermsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DictTermsTable,
          DictTermRow,
          $$DictTermsTableFilterComposer,
          $$DictTermsTableOrderingComposer,
          $$DictTermsTableAnnotationComposer,
          $$DictTermsTableCreateCompanionBuilder,
          $$DictTermsTableUpdateCompanionBuilder,
          (DictTermRow, $$DictTermsTableReferences),
          DictTermRow,
          PrefetchHooks Function({bool sourceId})
        > {
  $$DictTermsTableTableManager(_$AppDatabase db, $DictTermsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DictTermsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DictTermsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DictTermsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String> expression = const Value.absent(),
                Value<String?> reading = const Value.absent(),
                Value<String?> definitionTags = const Value.absent(),
                Value<String?> rules = const Value.absent(),
                Value<int> score = const Value.absent(),
                Value<String> glossaryJson = const Value.absent(),
                Value<int?> sequence = const Value.absent(),
                Value<String?> termTags = const Value.absent(),
                Value<String?> frequencyJson = const Value.absent(),
                Value<String?> pitchJson = const Value.absent(),
              }) => DictTermsCompanion(
                id: id,
                sourceId: sourceId,
                expression: expression,
                reading: reading,
                definitionTags: definitionTags,
                rules: rules,
                score: score,
                glossaryJson: glossaryJson,
                sequence: sequence,
                termTags: termTags,
                frequencyJson: frequencyJson,
                pitchJson: pitchJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String sourceId,
                required String expression,
                Value<String?> reading = const Value.absent(),
                Value<String?> definitionTags = const Value.absent(),
                Value<String?> rules = const Value.absent(),
                Value<int> score = const Value.absent(),
                required String glossaryJson,
                Value<int?> sequence = const Value.absent(),
                Value<String?> termTags = const Value.absent(),
                Value<String?> frequencyJson = const Value.absent(),
                Value<String?> pitchJson = const Value.absent(),
              }) => DictTermsCompanion.insert(
                id: id,
                sourceId: sourceId,
                expression: expression,
                reading: reading,
                definitionTags: definitionTags,
                rules: rules,
                score: score,
                glossaryJson: glossaryJson,
                sequence: sequence,
                termTags: termTags,
                frequencyJson: frequencyJson,
                pitchJson: pitchJson,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DictTermsTable, DictTermRow>(table),
                  $$DictTermsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sourceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sourceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sourceId,
                        referencedTable: $$DictTermsTableReferences
                            ._sourceIdTable(db),
                        referencedColumn: $$DictTermsTableReferences
                            ._sourceIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DictTermsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DictTermsTable,
      DictTermRow,
      $$DictTermsTableFilterComposer,
      $$DictTermsTableOrderingComposer,
      $$DictTermsTableAnnotationComposer,
      $$DictTermsTableCreateCompanionBuilder,
      $$DictTermsTableUpdateCompanionBuilder,
      (DictTermRow, $$DictTermsTableReferences),
      DictTermRow,
      PrefetchHooks Function({bool sourceId})
    >;
typedef $$DictKanjiTableCreateCompanionBuilder = DictKanjiCompanion Function({
  Value<int> id,
  required String sourceId,
  required String character,
  Value<String?> onyomiJson,
  Value<String?> kunyomiJson,
  Value<String?> tags,
  Value<String?> meaningsJson,
  Value<String?> statsJson,
});
typedef $$DictKanjiTableUpdateCompanionBuilder = DictKanjiCompanion Function({
  Value<int> id,
  Value<String> sourceId,
  Value<String> character,
  Value<String?> onyomiJson,
  Value<String?> kunyomiJson,
  Value<String?> tags,
  Value<String?> meaningsJson,
  Value<String?> statsJson,
});

final class $$DictKanjiTableReferences
    extends BaseReferences<_$AppDatabase, $DictKanjiTable, DictKanjiRow> {
  $$DictKanjiTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DictionarySourcesTable _sourceIdTable(_$AppDatabase db) => db
      .dictionarySources
      .createAlias('dict_kanji__source_id__dictionary_sources__id');

  $$DictionarySourcesTableProcessedTableManager get sourceId {
    final $_column = $_itemColumn<String>('source_id')!;

    final manager = $$DictionarySourcesTableTableManager(
      $_db,
      $_db.dictionarySources,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DictKanjiTableFilterComposer
    extends Composer<_$AppDatabase, $DictKanjiTable> {
  $$DictKanjiTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get character => $composableBuilder(
    column: $table.character,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get onyomiJson => $composableBuilder(
    column: $table.onyomiJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kunyomiJson => $composableBuilder(
    column: $table.kunyomiJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meaningsJson => $composableBuilder(
    column: $table.meaningsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statsJson => $composableBuilder(
    column: $table.statsJson,
    builder: (column) => ColumnFilters(column),
  );

  $$DictionarySourcesTableFilterComposer get sourceId {
    final $$DictionarySourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.dictionarySources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DictionarySourcesTableFilterComposer(
            $db: $db,
            $table: $db.dictionarySources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DictKanjiTableOrderingComposer
    extends Composer<_$AppDatabase, $DictKanjiTable> {
  $$DictKanjiTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get character => $composableBuilder(
    column: $table.character,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get onyomiJson => $composableBuilder(
    column: $table.onyomiJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kunyomiJson => $composableBuilder(
    column: $table.kunyomiJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meaningsJson => $composableBuilder(
    column: $table.meaningsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statsJson => $composableBuilder(
    column: $table.statsJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$DictionarySourcesTableOrderingComposer get sourceId {
    final $$DictionarySourcesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.dictionarySources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DictionarySourcesTableOrderingComposer(
            $db: $db,
            $table: $db.dictionarySources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DictKanjiTableAnnotationComposer
    extends Composer<_$AppDatabase, $DictKanjiTable> {
  $$DictKanjiTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get character =>
      $composableBuilder(column: $table.character, builder: (column) => column);

  GeneratedColumn<String> get onyomiJson => $composableBuilder(
    column: $table.onyomiJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kunyomiJson => $composableBuilder(
    column: $table.kunyomiJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<String> get meaningsJson => $composableBuilder(
    column: $table.meaningsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get statsJson =>
      $composableBuilder(column: $table.statsJson, builder: (column) => column);

  $$DictionarySourcesTableAnnotationComposer get sourceId {
    final $$DictionarySourcesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sourceId,
          referencedTable: $db.dictionarySources,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DictionarySourcesTableAnnotationComposer(
                $db: $db,
                $table: $db.dictionarySources,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$DictKanjiTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DictKanjiTable,
          DictKanjiRow,
          $$DictKanjiTableFilterComposer,
          $$DictKanjiTableOrderingComposer,
          $$DictKanjiTableAnnotationComposer,
          $$DictKanjiTableCreateCompanionBuilder,
          $$DictKanjiTableUpdateCompanionBuilder,
          (DictKanjiRow, $$DictKanjiTableReferences),
          DictKanjiRow,
          PrefetchHooks Function({bool sourceId})
        > {
  $$DictKanjiTableTableManager(_$AppDatabase db, $DictKanjiTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DictKanjiTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DictKanjiTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DictKanjiTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String> character = const Value.absent(),
                Value<String?> onyomiJson = const Value.absent(),
                Value<String?> kunyomiJson = const Value.absent(),
                Value<String?> tags = const Value.absent(),
                Value<String?> meaningsJson = const Value.absent(),
                Value<String?> statsJson = const Value.absent(),
              }) => DictKanjiCompanion(
                id: id,
                sourceId: sourceId,
                character: character,
                onyomiJson: onyomiJson,
                kunyomiJson: kunyomiJson,
                tags: tags,
                meaningsJson: meaningsJson,
                statsJson: statsJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String sourceId,
                required String character,
                Value<String?> onyomiJson = const Value.absent(),
                Value<String?> kunyomiJson = const Value.absent(),
                Value<String?> tags = const Value.absent(),
                Value<String?> meaningsJson = const Value.absent(),
                Value<String?> statsJson = const Value.absent(),
              }) => DictKanjiCompanion.insert(
                id: id,
                sourceId: sourceId,
                character: character,
                onyomiJson: onyomiJson,
                kunyomiJson: kunyomiJson,
                tags: tags,
                meaningsJson: meaningsJson,
                statsJson: statsJson,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DictKanjiTable, DictKanjiRow>(table),
                  $$DictKanjiTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sourceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sourceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sourceId,
                        referencedTable: $$DictKanjiTableReferences
                            ._sourceIdTable(db),
                        referencedColumn: $$DictKanjiTableReferences
                            ._sourceIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DictKanjiTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DictKanjiTable,
      DictKanjiRow,
      $$DictKanjiTableFilterComposer,
      $$DictKanjiTableOrderingComposer,
      $$DictKanjiTableAnnotationComposer,
      $$DictKanjiTableCreateCompanionBuilder,
      $$DictKanjiTableUpdateCompanionBuilder,
      (DictKanjiRow, $$DictKanjiTableReferences),
      DictKanjiRow,
      PrefetchHooks Function({bool sourceId})
    >;
typedef $$KnownWordsTableCreateCompanionBuilder = KnownWordsCompanion Function({
  required String id,
  required String expression,
  Value<String?> reading,
  Value<String> source,
  required int createdAt,
  Value<int> rowid,
});
typedef $$KnownWordsTableUpdateCompanionBuilder = KnownWordsCompanion Function({
  Value<String> id,
  Value<String> expression,
  Value<String?> reading,
  Value<String> source,
  Value<int> createdAt,
  Value<int> rowid,
});

class $$KnownWordsTableFilterComposer
    extends Composer<_$AppDatabase, $KnownWordsTable> {
  $$KnownWordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KnownWordsTableOrderingComposer
    extends Composer<_$AppDatabase, $KnownWordsTable> {
  $$KnownWordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KnownWordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $KnownWordsTable> {
  $$KnownWordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reading =>
      $composableBuilder(column: $table.reading, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$KnownWordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KnownWordsTable,
          KnownWordRow,
          $$KnownWordsTableFilterComposer,
          $$KnownWordsTableOrderingComposer,
          $$KnownWordsTableAnnotationComposer,
          $$KnownWordsTableCreateCompanionBuilder,
          $$KnownWordsTableUpdateCompanionBuilder,
          (
            KnownWordRow,
            BaseReferences<_$AppDatabase, $KnownWordsTable, KnownWordRow>,
          ),
          KnownWordRow,
          PrefetchHooks Function()
        > {
  $$KnownWordsTableTableManager(_$AppDatabase db, $KnownWordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KnownWordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KnownWordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KnownWordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> expression = const Value.absent(),
                Value<String?> reading = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KnownWordsCompanion(
                id: id,
                expression: expression,
                reading: reading,
                source: source,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String expression,
                Value<String?> reading = const Value.absent(),
                Value<String> source = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => KnownWordsCompanion.insert(
                id: id,
                expression: expression,
                reading: reading,
                source: source,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KnownWordsTable, KnownWordRow>(table),
                  BaseReferences<_$AppDatabase, $KnownWordsTable, KnownWordRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KnownWordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KnownWordsTable,
      KnownWordRow,
      $$KnownWordsTableFilterComposer,
      $$KnownWordsTableOrderingComposer,
      $$KnownWordsTableAnnotationComposer,
      $$KnownWordsTableCreateCompanionBuilder,
      $$KnownWordsTableUpdateCompanionBuilder,
      (
        KnownWordRow,
        BaseReferences<_$AppDatabase, $KnownWordsTable, KnownWordRow>,
      ),
      KnownWordRow,
      PrefetchHooks Function()
    >;
typedef $$DeckOptionsTableCreateCompanionBuilder =
    DeckOptionsCompanion Function({
      required String id,
      required String name,
      Value<int> newPerDay,
      Value<int> reviewsPerDay,
      Value<String> learningSteps,
      Value<String> relearningSteps,
      Value<double> desiredRetention,
      Value<int> maximumIntervalDays,
      Value<String?> fsrsParamsJson,
      Value<int> leechThreshold,
      Value<bool> burySiblings,
      Value<String> newOrder,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$DeckOptionsTableUpdateCompanionBuilder =
    DeckOptionsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> newPerDay,
      Value<int> reviewsPerDay,
      Value<String> learningSteps,
      Value<String> relearningSteps,
      Value<double> desiredRetention,
      Value<int> maximumIntervalDays,
      Value<String?> fsrsParamsJson,
      Value<int> leechThreshold,
      Value<bool> burySiblings,
      Value<String> newOrder,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$DeckOptionsTableReferences
    extends BaseReferences<_$AppDatabase, $DeckOptionsTable, DeckOptionsRow> {
  $$DeckOptionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DecksTable, List<DeckRow>> _decksRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.decks,
    aliasName: 'deck_options__id__decks__options_id',
  );

  $$DecksTableProcessedTableManager get decksRefs {
    final manager = $$DecksTableTableManager(
      $_db,
      $_db.decks,
    ).filter((f) => f.optionsId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_decksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DeckOptionsTableFilterComposer
    extends Composer<_$AppDatabase, $DeckOptionsTable> {
  $$DeckOptionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get newPerDay => $composableBuilder(
    column: $table.newPerDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reviewsPerDay => $composableBuilder(
    column: $table.reviewsPerDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get learningSteps => $composableBuilder(
    column: $table.learningSteps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relearningSteps => $composableBuilder(
    column: $table.relearningSteps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get desiredRetention => $composableBuilder(
    column: $table.desiredRetention,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maximumIntervalDays => $composableBuilder(
    column: $table.maximumIntervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fsrsParamsJson => $composableBuilder(
    column: $table.fsrsParamsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get leechThreshold => $composableBuilder(
    column: $table.leechThreshold,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get burySiblings => $composableBuilder(
    column: $table.burySiblings,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get newOrder => $composableBuilder(
    column: $table.newOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> decksRefs(
    Expression<bool> Function($$DecksTableFilterComposer f) f,
  ) {
    final $$DecksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.decks,
      getReferencedColumn: (t) => t.optionsId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksTableFilterComposer(
            $db: $db,
            $table: $db.decks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DeckOptionsTableOrderingComposer
    extends Composer<_$AppDatabase, $DeckOptionsTable> {
  $$DeckOptionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get newPerDay => $composableBuilder(
    column: $table.newPerDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reviewsPerDay => $composableBuilder(
    column: $table.reviewsPerDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get learningSteps => $composableBuilder(
    column: $table.learningSteps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relearningSteps => $composableBuilder(
    column: $table.relearningSteps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get desiredRetention => $composableBuilder(
    column: $table.desiredRetention,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maximumIntervalDays => $composableBuilder(
    column: $table.maximumIntervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fsrsParamsJson => $composableBuilder(
    column: $table.fsrsParamsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get leechThreshold => $composableBuilder(
    column: $table.leechThreshold,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get burySiblings => $composableBuilder(
    column: $table.burySiblings,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get newOrder => $composableBuilder(
    column: $table.newOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DeckOptionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeckOptionsTable> {
  $$DeckOptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get newPerDay =>
      $composableBuilder(column: $table.newPerDay, builder: (column) => column);

  GeneratedColumn<int> get reviewsPerDay => $composableBuilder(
    column: $table.reviewsPerDay,
    builder: (column) => column,
  );

  GeneratedColumn<String> get learningSteps => $composableBuilder(
    column: $table.learningSteps,
    builder: (column) => column,
  );

  GeneratedColumn<String> get relearningSteps => $composableBuilder(
    column: $table.relearningSteps,
    builder: (column) => column,
  );

  GeneratedColumn<double> get desiredRetention => $composableBuilder(
    column: $table.desiredRetention,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maximumIntervalDays => $composableBuilder(
    column: $table.maximumIntervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fsrsParamsJson => $composableBuilder(
    column: $table.fsrsParamsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get leechThreshold => $composableBuilder(
    column: $table.leechThreshold,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get burySiblings => $composableBuilder(
    column: $table.burySiblings,
    builder: (column) => column,
  );

  GeneratedColumn<String> get newOrder =>
      $composableBuilder(column: $table.newOrder, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> decksRefs<T extends Object>(
    Expression<T> Function($$DecksTableAnnotationComposer a) f,
  ) {
    final $$DecksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.decks,
      getReferencedColumn: (t) => t.optionsId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksTableAnnotationComposer(
            $db: $db,
            $table: $db.decks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DeckOptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DeckOptionsTable,
          DeckOptionsRow,
          $$DeckOptionsTableFilterComposer,
          $$DeckOptionsTableOrderingComposer,
          $$DeckOptionsTableAnnotationComposer,
          $$DeckOptionsTableCreateCompanionBuilder,
          $$DeckOptionsTableUpdateCompanionBuilder,
          (DeckOptionsRow, $$DeckOptionsTableReferences),
          DeckOptionsRow,
          PrefetchHooks Function({bool decksRefs})
        > {
  $$DeckOptionsTableTableManager(_$AppDatabase db, $DeckOptionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeckOptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeckOptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeckOptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> newPerDay = const Value.absent(),
                Value<int> reviewsPerDay = const Value.absent(),
                Value<String> learningSteps = const Value.absent(),
                Value<String> relearningSteps = const Value.absent(),
                Value<double> desiredRetention = const Value.absent(),
                Value<int> maximumIntervalDays = const Value.absent(),
                Value<String?> fsrsParamsJson = const Value.absent(),
                Value<int> leechThreshold = const Value.absent(),
                Value<bool> burySiblings = const Value.absent(),
                Value<String> newOrder = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeckOptionsCompanion(
                id: id,
                name: name,
                newPerDay: newPerDay,
                reviewsPerDay: reviewsPerDay,
                learningSteps: learningSteps,
                relearningSteps: relearningSteps,
                desiredRetention: desiredRetention,
                maximumIntervalDays: maximumIntervalDays,
                fsrsParamsJson: fsrsParamsJson,
                leechThreshold: leechThreshold,
                burySiblings: burySiblings,
                newOrder: newOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<int> newPerDay = const Value.absent(),
                Value<int> reviewsPerDay = const Value.absent(),
                Value<String> learningSteps = const Value.absent(),
                Value<String> relearningSteps = const Value.absent(),
                Value<double> desiredRetention = const Value.absent(),
                Value<int> maximumIntervalDays = const Value.absent(),
                Value<String?> fsrsParamsJson = const Value.absent(),
                Value<int> leechThreshold = const Value.absent(),
                Value<bool> burySiblings = const Value.absent(),
                Value<String> newOrder = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => DeckOptionsCompanion.insert(
                id: id,
                name: name,
                newPerDay: newPerDay,
                reviewsPerDay: reviewsPerDay,
                learningSteps: learningSteps,
                relearningSteps: relearningSteps,
                desiredRetention: desiredRetention,
                maximumIntervalDays: maximumIntervalDays,
                fsrsParamsJson: fsrsParamsJson,
                leechThreshold: leechThreshold,
                burySiblings: burySiblings,
                newOrder: newOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeckOptionsTable, DeckOptionsRow>(table),
                  $$DeckOptionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({decksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (decksRefs) db.decks],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (decksRefs)
                    await $_getPrefetchedDataByColumns<
                      DeckOptionsRow,
                      $DeckOptionsTable,
                      DeckRow,
                      $DecksTable
                    >(
                      currentTable: table,
                      referencedTable: $$DeckOptionsTableReferences
                          ._decksRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$DeckOptionsTableReferences(db, table, p0).decksRefs,
                      currentColumn: 'id',
                      referencedColumn: 'options_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$DeckOptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DeckOptionsTable,
      DeckOptionsRow,
      $$DeckOptionsTableFilterComposer,
      $$DeckOptionsTableOrderingComposer,
      $$DeckOptionsTableAnnotationComposer,
      $$DeckOptionsTableCreateCompanionBuilder,
      $$DeckOptionsTableUpdateCompanionBuilder,
      (DeckOptionsRow, $$DeckOptionsTableReferences),
      DeckOptionsRow,
      PrefetchHooks Function({bool decksRefs})
    >;
typedef $$DecksTableCreateCompanionBuilder = DecksCompanion Function({
  required String id,
  Value<String?> parentId,
  required String name,
  required String path,
  required String optionsId,
  Value<int> sortOrder,
  Value<String?> backgroundPath,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$DecksTableUpdateCompanionBuilder = DecksCompanion Function({
  Value<String> id,
  Value<String?> parentId,
  Value<String> name,
  Value<String> path,
  Value<String> optionsId,
  Value<int> sortOrder,
  Value<String?> backgroundPath,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $$DecksTableReferences
    extends BaseReferences<_$AppDatabase, $DecksTable, DeckRow> {
  $$DecksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DecksTable _parentIdTable(_$AppDatabase db) =>
      db.decks.createAlias('decks__parent_id__decks__id');

  $$DecksTableProcessedTableManager? get parentId {
    final $_column = $_itemColumn<String>('parent_id');
    if ($_column == null) return null;
    final manager = $$DecksTableTableManager(
      $_db,
      $_db.decks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_parentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DeckOptionsTable _optionsIdTable(_$AppDatabase db) =>
      db.deckOptions.createAlias('decks__options_id__deck_options__id');

  $$DeckOptionsTableProcessedTableManager get optionsId {
    final $_column = $_itemColumn<String>('options_id')!;

    final manager = $$DeckOptionsTableTableManager(
      $_db,
      $_db.deckOptions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_optionsIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$NotesTable, List<NoteRow>> _notesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.notes,
    aliasName: 'decks__id__notes__deck_id',
  );

  $$NotesTableProcessedTableManager get notesRefs {
    final manager = $$NotesTableTableManager(
      $_db,
      $_db.notes,
    ).filter((f) => f.deckId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_notesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DecksTableFilterComposer extends Composer<_$AppDatabase, $DecksTable> {
  $$DecksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get backgroundPath => $composableBuilder(
    column: $table.backgroundPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$DecksTableFilterComposer get parentId {
    final $$DecksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.decks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksTableFilterComposer(
            $db: $db,
            $table: $db.decks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DeckOptionsTableFilterComposer get optionsId {
    final $$DeckOptionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.optionsId,
      referencedTable: $db.deckOptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeckOptionsTableFilterComposer(
            $db: $db,
            $table: $db.deckOptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> notesRefs(
    Expression<bool> Function($$NotesTableFilterComposer f) f,
  ) {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.deckId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DecksTableOrderingComposer
    extends Composer<_$AppDatabase, $DecksTable> {
  $$DecksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get backgroundPath => $composableBuilder(
    column: $table.backgroundPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DecksTableOrderingComposer get parentId {
    final $$DecksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.decks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksTableOrderingComposer(
            $db: $db,
            $table: $db.decks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DeckOptionsTableOrderingComposer get optionsId {
    final $$DeckOptionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.optionsId,
      referencedTable: $db.deckOptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeckOptionsTableOrderingComposer(
            $db: $db,
            $table: $db.deckOptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DecksTableAnnotationComposer
    extends Composer<_$AppDatabase, $DecksTable> {
  $$DecksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get backgroundPath => $composableBuilder(
    column: $table.backgroundPath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$DecksTableAnnotationComposer get parentId {
    final $$DecksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.decks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksTableAnnotationComposer(
            $db: $db,
            $table: $db.decks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DeckOptionsTableAnnotationComposer get optionsId {
    final $$DeckOptionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.optionsId,
      referencedTable: $db.deckOptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeckOptionsTableAnnotationComposer(
            $db: $db,
            $table: $db.deckOptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> notesRefs<T extends Object>(
    Expression<T> Function($$NotesTableAnnotationComposer a) f,
  ) {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.deckId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DecksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DecksTable,
          DeckRow,
          $$DecksTableFilterComposer,
          $$DecksTableOrderingComposer,
          $$DecksTableAnnotationComposer,
          $$DecksTableCreateCompanionBuilder,
          $$DecksTableUpdateCompanionBuilder,
          (DeckRow, $$DecksTableReferences),
          DeckRow,
          PrefetchHooks Function({
            bool parentId,
            bool optionsId,
            bool notesRefs,
          })
        > {
  $$DecksTableTableManager(_$AppDatabase db, $DecksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DecksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DecksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DecksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<String> optionsId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String?> backgroundPath = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DecksCompanion(
                id: id,
                parentId: parentId,
                name: name,
                path: path,
                optionsId: optionsId,
                sortOrder: sortOrder,
                backgroundPath: backgroundPath,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> parentId = const Value.absent(),
                required String name,
                required String path,
                required String optionsId,
                Value<int> sortOrder = const Value.absent(),
                Value<String?> backgroundPath = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => DecksCompanion.insert(
                id: id,
                parentId: parentId,
                name: name,
                path: path,
                optionsId: optionsId,
                sortOrder: sortOrder,
                backgroundPath: backgroundPath,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DecksTable, DeckRow>(table),
                  $$DecksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({parentId = false, optionsId = false, notesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (notesRefs) db.notes],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (parentId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.parentId,
                            referencedTable: $$DecksTableReferences
                                ._parentIdTable(db),
                            referencedColumn: $$DecksTableReferences
                                ._parentIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (optionsId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.optionsId,
                            referencedTable: $$DecksTableReferences
                                ._optionsIdTable(db),
                            referencedColumn: $$DecksTableReferences
                                ._optionsIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (notesRefs)
                        await $_getPrefetchedDataByColumns<
                          DeckRow,
                          $DecksTable,
                          NoteRow,
                          $NotesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DecksTableReferences
                              ._notesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DecksTableReferences(db, table, p0).notesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'deck_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DecksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DecksTable,
      DeckRow,
      $$DecksTableFilterComposer,
      $$DecksTableOrderingComposer,
      $$DecksTableAnnotationComposer,
      $$DecksTableCreateCompanionBuilder,
      $$DecksTableUpdateCompanionBuilder,
      (DeckRow, $$DecksTableReferences),
      DeckRow,
      PrefetchHooks Function({bool parentId, bool optionsId, bool notesRefs})
    >;
typedef $$TagsTableCreateCompanionBuilder = TagsCompanion Function({
  required String id,
  required String name,
  required int createdAt,
  Value<int> rowid,
});
typedef $$TagsTableUpdateCompanionBuilder = TagsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $$TagsTableReferences
    extends BaseReferences<_$AppDatabase, $TagsTable, TagRow> {
  $$TagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$NoteTagsTable, List<NoteTagRow>>
  _noteTagsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.noteTags,
    aliasName: 'tags__id__note_tags__tag_id',
  );

  $$NoteTagsTableProcessedTableManager get noteTagsRefs {
    final manager = $$NoteTagsTableTableManager(
      $_db,
      $_db.noteTags,
    ).filter((f) => f.tagId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_noteTagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TagsTableFilterComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> noteTagsRefs(
    Expression<bool> Function($$NoteTagsTableFilterComposer f) f,
  ) {
    final $$NoteTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteTags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteTagsTableFilterComposer(
            $db: $db,
            $table: $db.noteTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagsTableOrderingComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> noteTagsRefs<T extends Object>(
    Expression<T> Function($$NoteTagsTableAnnotationComposer a) f,
  ) {
    final $$NoteTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteTags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.noteTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TagsTable,
          TagRow,
          $$TagsTableFilterComposer,
          $$TagsTableOrderingComposer,
          $$TagsTableAnnotationComposer,
          $$TagsTableCreateCompanionBuilder,
          $$TagsTableUpdateCompanionBuilder,
          (TagRow, $$TagsTableReferences),
          TagRow,
          PrefetchHooks Function({bool noteTagsRefs})
        > {
  $$TagsTableTableManager(_$AppDatabase db, $TagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TagsCompanion(
                id: id,
                name: name,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => TagsCompanion.insert(
                id: id,
                name: name,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TagsTable, TagRow>(table),
                  $$TagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({noteTagsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (noteTagsRefs) db.noteTags],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (noteTagsRefs)
                    await $_getPrefetchedDataByColumns<
                      TagRow,
                      $TagsTable,
                      NoteTagRow,
                      $NoteTagsTable
                    >(
                      currentTable: table,
                      referencedTable: $$TagsTableReferences._noteTagsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$TagsTableReferences(db, table, p0).noteTagsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'tag_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$TagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TagsTable,
      TagRow,
      $$TagsTableFilterComposer,
      $$TagsTableOrderingComposer,
      $$TagsTableAnnotationComposer,
      $$TagsTableCreateCompanionBuilder,
      $$TagsTableUpdateCompanionBuilder,
      (TagRow, $$TagsTableReferences),
      TagRow,
      PrefetchHooks Function({bool noteTagsRefs})
    >;
typedef $$NotesTableCreateCompanionBuilder = NotesCompanion Function({
  required String id,
  required String deckId,
  required String expression,
  Value<String?> reading,
  required String sentence,
  Value<String?> sentenceFuriganaJson,
  Value<String?> translation,
  Value<String?> definitionJson,
  Value<String?> notes,
  Value<String> cardConfigJson,
  Value<String?> sourceShowId,
  Value<String?> sourceEpisodeId,
  Value<int?> sourceTimestampMs,
  Value<String?> sourceTitle,
  Value<String?> sourceEpisodeLabel,
  required String guid,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$NotesTableUpdateCompanionBuilder = NotesCompanion Function({
  Value<String> id,
  Value<String> deckId,
  Value<String> expression,
  Value<String?> reading,
  Value<String> sentence,
  Value<String?> sentenceFuriganaJson,
  Value<String?> translation,
  Value<String?> definitionJson,
  Value<String?> notes,
  Value<String> cardConfigJson,
  Value<String?> sourceShowId,
  Value<String?> sourceEpisodeId,
  Value<int?> sourceTimestampMs,
  Value<String?> sourceTitle,
  Value<String?> sourceEpisodeLabel,
  Value<String> guid,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $$NotesTableReferences
    extends BaseReferences<_$AppDatabase, $NotesTable, NoteRow> {
  $$NotesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DecksTable _deckIdTable(_$AppDatabase db) =>
      db.decks.createAlias('notes__deck_id__decks__id');

  $$DecksTableProcessedTableManager get deckId {
    final $_column = $_itemColumn<String>('deck_id')!;

    final manager = $$DecksTableTableManager(
      $_db,
      $_db.decks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_deckIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $LibraryShowsTable _sourceShowIdTable(_$AppDatabase db) =>
      db.libraryShows.createAlias('notes__source_show_id__library_shows__id');

  $$LibraryShowsTableProcessedTableManager? get sourceShowId {
    final $_column = $_itemColumn<String>('source_show_id');
    if ($_column == null) return null;
    final manager = $$LibraryShowsTableTableManager(
      $_db,
      $_db.libraryShows,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceShowIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $LibraryEpisodesTable _sourceEpisodeIdTable(_$AppDatabase db) => db
      .libraryEpisodes
      .createAlias('notes__source_episode_id__library_episodes__id');

  $$LibraryEpisodesTableProcessedTableManager? get sourceEpisodeId {
    final $_column = $_itemColumn<String>('source_episode_id');
    if ($_column == null) return null;
    final manager = $$LibraryEpisodesTableTableManager(
      $_db,
      $_db.libraryEpisodes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceEpisodeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$NoteTagsTable, List<NoteTagRow>>
  _noteTagsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.noteTags,
    aliasName: 'notes__id__note_tags__note_id',
  );

  $$NoteTagsTableProcessedTableManager get noteTagsRefs {
    final manager = $$NoteTagsTableTableManager(
      $_db,
      $_db.noteTags,
    ).filter((f) => f.noteId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_noteTagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CardsTable, List<CardRow>> _cardsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.cards,
    aliasName: 'notes__id__cards__note_id',
  );

  $$CardsTableProcessedTableManager get cardsRefs {
    final manager = $$CardsTableTableManager(
      $_db,
      $_db.cards,
    ).filter((f) => f.noteId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cardsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NoteMediaTable, List<NoteMediaRow>>
  _noteMediaRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.noteMedia,
    aliasName: 'notes__id__note_media__note_id',
  );

  $$NoteMediaTableProcessedTableManager get noteMediaRefs {
    final manager = $$NoteMediaTableTableManager(
      $_db,
      $_db.noteMedia,
    ).filter((f) => f.noteId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_noteMediaRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MediaJobsTable, List<MediaJobRow>>
  _mediaJobsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mediaJobs,
    aliasName: 'notes__id__media_jobs__note_id',
  );

  $$MediaJobsTableProcessedTableManager get mediaJobsRefs {
    final manager = $$MediaJobsTableTableManager(
      $_db,
      $_db.mediaJobs,
    ).filter((f) => f.noteId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_mediaJobsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$NotesTableFilterComposer extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sentence => $composableBuilder(
    column: $table.sentence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sentenceFuriganaJson => $composableBuilder(
    column: $table.sentenceFuriganaJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definitionJson => $composableBuilder(
    column: $table.definitionJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cardConfigJson => $composableBuilder(
    column: $table.cardConfigJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sourceTimestampMs => $composableBuilder(
    column: $table.sourceTimestampMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceTitle => $composableBuilder(
    column: $table.sourceTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceEpisodeLabel => $composableBuilder(
    column: $table.sourceEpisodeLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$DecksTableFilterComposer get deckId {
    final $$DecksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksTableFilterComposer(
            $db: $db,
            $table: $db.decks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LibraryShowsTableFilterComposer get sourceShowId {
    final $$LibraryShowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceShowId,
      referencedTable: $db.libraryShows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryShowsTableFilterComposer(
            $db: $db,
            $table: $db.libraryShows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LibraryEpisodesTableFilterComposer get sourceEpisodeId {
    final $$LibraryEpisodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceEpisodeId,
      referencedTable: $db.libraryEpisodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryEpisodesTableFilterComposer(
            $db: $db,
            $table: $db.libraryEpisodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> noteTagsRefs(
    Expression<bool> Function($$NoteTagsTableFilterComposer f) f,
  ) {
    final $$NoteTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteTags,
      getReferencedColumn: (t) => t.noteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteTagsTableFilterComposer(
            $db: $db,
            $table: $db.noteTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cardsRefs(
    Expression<bool> Function($$CardsTableFilterComposer f) f,
  ) {
    final $$CardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.noteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableFilterComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> noteMediaRefs(
    Expression<bool> Function($$NoteMediaTableFilterComposer f) f,
  ) {
    final $$NoteMediaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteMedia,
      getReferencedColumn: (t) => t.noteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteMediaTableFilterComposer(
            $db: $db,
            $table: $db.noteMedia,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> mediaJobsRefs(
    Expression<bool> Function($$MediaJobsTableFilterComposer f) f,
  ) {
    final $$MediaJobsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mediaJobs,
      getReferencedColumn: (t) => t.noteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaJobsTableFilterComposer(
            $db: $db,
            $table: $db.mediaJobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$NotesTableOrderingComposer
    extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sentence => $composableBuilder(
    column: $table.sentence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sentenceFuriganaJson => $composableBuilder(
    column: $table.sentenceFuriganaJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definitionJson => $composableBuilder(
    column: $table.definitionJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cardConfigJson => $composableBuilder(
    column: $table.cardConfigJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sourceTimestampMs => $composableBuilder(
    column: $table.sourceTimestampMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceTitle => $composableBuilder(
    column: $table.sourceTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceEpisodeLabel => $composableBuilder(
    column: $table.sourceEpisodeLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DecksTableOrderingComposer get deckId {
    final $$DecksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksTableOrderingComposer(
            $db: $db,
            $table: $db.decks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LibraryShowsTableOrderingComposer get sourceShowId {
    final $$LibraryShowsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceShowId,
      referencedTable: $db.libraryShows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryShowsTableOrderingComposer(
            $db: $db,
            $table: $db.libraryShows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LibraryEpisodesTableOrderingComposer get sourceEpisodeId {
    final $$LibraryEpisodesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceEpisodeId,
      referencedTable: $db.libraryEpisodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryEpisodesTableOrderingComposer(
            $db: $db,
            $table: $db.libraryEpisodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reading =>
      $composableBuilder(column: $table.reading, builder: (column) => column);

  GeneratedColumn<String> get sentence =>
      $composableBuilder(column: $table.sentence, builder: (column) => column);

  GeneratedColumn<String> get sentenceFuriganaJson => $composableBuilder(
    column: $table.sentenceFuriganaJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get definitionJson => $composableBuilder(
    column: $table.definitionJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get cardConfigJson => $composableBuilder(
    column: $table.cardConfigJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sourceTimestampMs => $composableBuilder(
    column: $table.sourceTimestampMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceTitle => $composableBuilder(
    column: $table.sourceTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceEpisodeLabel => $composableBuilder(
    column: $table.sourceEpisodeLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get guid =>
      $composableBuilder(column: $table.guid, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$DecksTableAnnotationComposer get deckId {
    final $$DecksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksTableAnnotationComposer(
            $db: $db,
            $table: $db.decks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LibraryShowsTableAnnotationComposer get sourceShowId {
    final $$LibraryShowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceShowId,
      referencedTable: $db.libraryShows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryShowsTableAnnotationComposer(
            $db: $db,
            $table: $db.libraryShows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LibraryEpisodesTableAnnotationComposer get sourceEpisodeId {
    final $$LibraryEpisodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceEpisodeId,
      referencedTable: $db.libraryEpisodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryEpisodesTableAnnotationComposer(
            $db: $db,
            $table: $db.libraryEpisodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> noteTagsRefs<T extends Object>(
    Expression<T> Function($$NoteTagsTableAnnotationComposer a) f,
  ) {
    final $$NoteTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteTags,
      getReferencedColumn: (t) => t.noteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.noteTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cardsRefs<T extends Object>(
    Expression<T> Function($$CardsTableAnnotationComposer a) f,
  ) {
    final $$CardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.noteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableAnnotationComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> noteMediaRefs<T extends Object>(
    Expression<T> Function($$NoteMediaTableAnnotationComposer a) f,
  ) {
    final $$NoteMediaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteMedia,
      getReferencedColumn: (t) => t.noteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteMediaTableAnnotationComposer(
            $db: $db,
            $table: $db.noteMedia,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> mediaJobsRefs<T extends Object>(
    Expression<T> Function($$MediaJobsTableAnnotationComposer a) f,
  ) {
    final $$MediaJobsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mediaJobs,
      getReferencedColumn: (t) => t.noteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaJobsTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaJobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$NotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotesTable,
          NoteRow,
          $$NotesTableFilterComposer,
          $$NotesTableOrderingComposer,
          $$NotesTableAnnotationComposer,
          $$NotesTableCreateCompanionBuilder,
          $$NotesTableUpdateCompanionBuilder,
          (NoteRow, $$NotesTableReferences),
          NoteRow,
          PrefetchHooks Function({
            bool deckId,
            bool sourceShowId,
            bool sourceEpisodeId,
            bool noteTagsRefs,
            bool cardsRefs,
            bool noteMediaRefs,
            bool mediaJobsRefs,
          })
        > {
  $$NotesTableTableManager(_$AppDatabase db, $NotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> deckId = const Value.absent(),
                Value<String> expression = const Value.absent(),
                Value<String?> reading = const Value.absent(),
                Value<String> sentence = const Value.absent(),
                Value<String?> sentenceFuriganaJson = const Value.absent(),
                Value<String?> translation = const Value.absent(),
                Value<String?> definitionJson = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> cardConfigJson = const Value.absent(),
                Value<String?> sourceShowId = const Value.absent(),
                Value<String?> sourceEpisodeId = const Value.absent(),
                Value<int?> sourceTimestampMs = const Value.absent(),
                Value<String?> sourceTitle = const Value.absent(),
                Value<String?> sourceEpisodeLabel = const Value.absent(),
                Value<String> guid = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotesCompanion(
                id: id,
                deckId: deckId,
                expression: expression,
                reading: reading,
                sentence: sentence,
                sentenceFuriganaJson: sentenceFuriganaJson,
                translation: translation,
                definitionJson: definitionJson,
                notes: notes,
                cardConfigJson: cardConfigJson,
                sourceShowId: sourceShowId,
                sourceEpisodeId: sourceEpisodeId,
                sourceTimestampMs: sourceTimestampMs,
                sourceTitle: sourceTitle,
                sourceEpisodeLabel: sourceEpisodeLabel,
                guid: guid,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String deckId,
                required String expression,
                Value<String?> reading = const Value.absent(),
                required String sentence,
                Value<String?> sentenceFuriganaJson = const Value.absent(),
                Value<String?> translation = const Value.absent(),
                Value<String?> definitionJson = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> cardConfigJson = const Value.absent(),
                Value<String?> sourceShowId = const Value.absent(),
                Value<String?> sourceEpisodeId = const Value.absent(),
                Value<int?> sourceTimestampMs = const Value.absent(),
                Value<String?> sourceTitle = const Value.absent(),
                Value<String?> sourceEpisodeLabel = const Value.absent(),
                required String guid,
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => NotesCompanion.insert(
                id: id,
                deckId: deckId,
                expression: expression,
                reading: reading,
                sentence: sentence,
                sentenceFuriganaJson: sentenceFuriganaJson,
                translation: translation,
                definitionJson: definitionJson,
                notes: notes,
                cardConfigJson: cardConfigJson,
                sourceShowId: sourceShowId,
                sourceEpisodeId: sourceEpisodeId,
                sourceTimestampMs: sourceTimestampMs,
                sourceTitle: sourceTitle,
                sourceEpisodeLabel: sourceEpisodeLabel,
                guid: guid,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NotesTable, NoteRow>(table),
                  $$NotesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                deckId = false,
                sourceShowId = false,
                sourceEpisodeId = false,
                noteTagsRefs = false,
                cardsRefs = false,
                noteMediaRefs = false,
                mediaJobsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (noteTagsRefs) db.noteTags,
                    if (cardsRefs) db.cards,
                    if (noteMediaRefs) db.noteMedia,
                    if (mediaJobsRefs) db.mediaJobs,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (deckId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.deckId,
                            referencedTable: $$NotesTableReferences
                                ._deckIdTable(db),
                            referencedColumn: $$NotesTableReferences
                                ._deckIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (sourceShowId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sourceShowId,
                            referencedTable: $$NotesTableReferences
                                ._sourceShowIdTable(db),
                            referencedColumn: $$NotesTableReferences
                                ._sourceShowIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (sourceEpisodeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sourceEpisodeId,
                            referencedTable: $$NotesTableReferences
                                ._sourceEpisodeIdTable(db),
                            referencedColumn: $$NotesTableReferences
                                ._sourceEpisodeIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (noteTagsRefs)
                        await $_getPrefetchedDataByColumns<
                          NoteRow,
                          $NotesTable,
                          NoteTagRow,
                          $NoteTagsTable
                        >(
                          currentTable: table,
                          referencedTable: $$NotesTableReferences
                              ._noteTagsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$NotesTableReferences(
                                db,
                                table,
                                p0,
                              ).noteTagsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'note_id',
                          typedResults: items,
                        ),
                      if (cardsRefs)
                        await $_getPrefetchedDataByColumns<
                          NoteRow,
                          $NotesTable,
                          CardRow,
                          $CardsTable
                        >(
                          currentTable: table,
                          referencedTable: $$NotesTableReferences
                              ._cardsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$NotesTableReferences(db, table, p0).cardsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'note_id',
                          typedResults: items,
                        ),
                      if (noteMediaRefs)
                        await $_getPrefetchedDataByColumns<
                          NoteRow,
                          $NotesTable,
                          NoteMediaRow,
                          $NoteMediaTable
                        >(
                          currentTable: table,
                          referencedTable: $$NotesTableReferences
                              ._noteMediaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$NotesTableReferences(
                                db,
                                table,
                                p0,
                              ).noteMediaRefs,
                          currentColumn: 'id',
                          referencedColumn: 'note_id',
                          typedResults: items,
                        ),
                      if (mediaJobsRefs)
                        await $_getPrefetchedDataByColumns<
                          NoteRow,
                          $NotesTable,
                          MediaJobRow,
                          $MediaJobsTable
                        >(
                          currentTable: table,
                          referencedTable: $$NotesTableReferences
                              ._mediaJobsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$NotesTableReferences(
                                db,
                                table,
                                p0,
                              ).mediaJobsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'note_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$NotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotesTable,
      NoteRow,
      $$NotesTableFilterComposer,
      $$NotesTableOrderingComposer,
      $$NotesTableAnnotationComposer,
      $$NotesTableCreateCompanionBuilder,
      $$NotesTableUpdateCompanionBuilder,
      (NoteRow, $$NotesTableReferences),
      NoteRow,
      PrefetchHooks Function({
        bool deckId,
        bool sourceShowId,
        bool sourceEpisodeId,
        bool noteTagsRefs,
        bool cardsRefs,
        bool noteMediaRefs,
        bool mediaJobsRefs,
      })
    >;
typedef $$NoteTagsTableCreateCompanionBuilder = NoteTagsCompanion Function({
  required String noteId,
  required String tagId,
  Value<int> rowid,
});
typedef $$NoteTagsTableUpdateCompanionBuilder = NoteTagsCompanion Function({
  Value<String> noteId,
  Value<String> tagId,
  Value<int> rowid,
});

final class $$NoteTagsTableReferences
    extends BaseReferences<_$AppDatabase, $NoteTagsTable, NoteTagRow> {
  $$NoteTagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $NotesTable _noteIdTable(_$AppDatabase db) =>
      db.notes.createAlias('note_tags__note_id__notes__id');

  $$NotesTableProcessedTableManager get noteId {
    final $_column = $_itemColumn<String>('note_id')!;

    final manager = $$NotesTableTableManager(
      $_db,
      $_db.notes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_noteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TagsTable _tagIdTable(_$AppDatabase db) =>
      db.tags.createAlias('note_tags__tag_id__tags__id');

  $$TagsTableProcessedTableManager get tagId {
    final $_column = $_itemColumn<String>('tag_id')!;

    final manager = $$TagsTableTableManager(
      $_db,
      $_db.tags,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$NoteTagsTableFilterComposer
    extends Composer<_$AppDatabase, $NoteTagsTable> {
  $$NoteTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$NotesTableFilterComposer get noteId {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableFilterComposer get tagId {
    final $$TagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableFilterComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $NoteTagsTable> {
  $$NoteTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$NotesTableOrderingComposer get noteId {
    final $$NotesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableOrderingComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableOrderingComposer get tagId {
    final $$TagsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableOrderingComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoteTagsTable> {
  $$NoteTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$NotesTableAnnotationComposer get noteId {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableAnnotationComposer get tagId {
    final $$TagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableAnnotationComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteTagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NoteTagsTable,
          NoteTagRow,
          $$NoteTagsTableFilterComposer,
          $$NoteTagsTableOrderingComposer,
          $$NoteTagsTableAnnotationComposer,
          $$NoteTagsTableCreateCompanionBuilder,
          $$NoteTagsTableUpdateCompanionBuilder,
          (NoteTagRow, $$NoteTagsTableReferences),
          NoteTagRow,
          PrefetchHooks Function({bool noteId, bool tagId})
        > {
  $$NoteTagsTableTableManager(_$AppDatabase db, $NoteTagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> noteId = const Value.absent(),
            Value<String> tagId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => NoteTagsCompanion(noteId: noteId, tagId: tagId, rowid: rowid),
          createCompanionCallback:
              ({
                required String noteId,
                required String tagId,
                Value<int> rowid = const Value.absent(),
              }) => NoteTagsCompanion.insert(
                noteId: noteId,
                tagId: tagId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoteTagsTable, NoteTagRow>(table),
                  $$NoteTagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({noteId = false, tagId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (noteId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.noteId,
                        referencedTable: $$NoteTagsTableReferences._noteIdTable(
                          db,
                        ),
                        referencedColumn: $$NoteTagsTableReferences
                            ._noteIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (tagId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.tagId,
                        referencedTable: $$NoteTagsTableReferences._tagIdTable(
                          db,
                        ),
                        referencedColumn: $$NoteTagsTableReferences
                            ._tagIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$NoteTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NoteTagsTable,
      NoteTagRow,
      $$NoteTagsTableFilterComposer,
      $$NoteTagsTableOrderingComposer,
      $$NoteTagsTableAnnotationComposer,
      $$NoteTagsTableCreateCompanionBuilder,
      $$NoteTagsTableUpdateCompanionBuilder,
      (NoteTagRow, $$NoteTagsTableReferences),
      NoteTagRow,
      PrefetchHooks Function({bool noteId, bool tagId})
    >;
typedef $$CardsTableCreateCompanionBuilder = CardsCompanion Function({
  required String id,
  required String noteId,
  required String cardType,
  Value<String> state,
  Value<int?> dueAt,
  Value<double?> stability,
  Value<double?> difficulty,
  Value<int> elapsedDays,
  Value<int> scheduledDays,
  Value<int> stepIndex,
  Value<int> reps,
  Value<int> lapses,
  Value<int?> lastReviewAt,
  Value<bool> suspended,
  Value<int?> buriedUntil,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$CardsTableUpdateCompanionBuilder = CardsCompanion Function({
  Value<String> id,
  Value<String> noteId,
  Value<String> cardType,
  Value<String> state,
  Value<int?> dueAt,
  Value<double?> stability,
  Value<double?> difficulty,
  Value<int> elapsedDays,
  Value<int> scheduledDays,
  Value<int> stepIndex,
  Value<int> reps,
  Value<int> lapses,
  Value<int?> lastReviewAt,
  Value<bool> suspended,
  Value<int?> buriedUntil,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $$CardsTableReferences
    extends BaseReferences<_$AppDatabase, $CardsTable, CardRow> {
  $$CardsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $NotesTable _noteIdTable(_$AppDatabase db) =>
      db.notes.createAlias('cards__note_id__notes__id');

  $$NotesTableProcessedTableManager get noteId {
    final $_column = $_itemColumn<String>('note_id')!;

    final manager = $$NotesTableTableManager(
      $_db,
      $_db.notes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_noteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ReviewsTable, List<ReviewRow>> _reviewsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.reviews,
    aliasName: 'cards__id__reviews__card_id',
  );

  $$ReviewsTableProcessedTableManager get reviewsRefs {
    final manager = $$ReviewsTableTableManager(
      $_db,
      $_db.reviews,
    ).filter((f) => f.cardId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_reviewsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CardsTableFilterComposer extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cardType => $composableBuilder(
    column: $table.cardType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get elapsedDays => $composableBuilder(
    column: $table.elapsedDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scheduledDays => $composableBuilder(
    column: $table.scheduledDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stepIndex => $composableBuilder(
    column: $table.stepIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastReviewAt => $composableBuilder(
    column: $table.lastReviewAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get suspended => $composableBuilder(
    column: $table.suspended,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get buriedUntil => $composableBuilder(
    column: $table.buriedUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$NotesTableFilterComposer get noteId {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> reviewsRefs(
    Expression<bool> Function($$ReviewsTableFilterComposer f) f,
  ) {
    final $$ReviewsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviews,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewsTableFilterComposer(
            $db: $db,
            $table: $db.reviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CardsTableOrderingComposer
    extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cardType => $composableBuilder(
    column: $table.cardType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get elapsedDays => $composableBuilder(
    column: $table.elapsedDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scheduledDays => $composableBuilder(
    column: $table.scheduledDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stepIndex => $composableBuilder(
    column: $table.stepIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastReviewAt => $composableBuilder(
    column: $table.lastReviewAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get suspended => $composableBuilder(
    column: $table.suspended,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get buriedUntil => $composableBuilder(
    column: $table.buriedUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$NotesTableOrderingComposer get noteId {
    final $$NotesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableOrderingComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get cardType =>
      $composableBuilder(column: $table.cardType, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<double> get stability =>
      $composableBuilder(column: $table.stability, builder: (column) => column);

  GeneratedColumn<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<int> get elapsedDays => $composableBuilder(
    column: $table.elapsedDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get scheduledDays => $composableBuilder(
    column: $table.scheduledDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stepIndex =>
      $composableBuilder(column: $table.stepIndex, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => column);

  GeneratedColumn<int> get lastReviewAt => $composableBuilder(
    column: $table.lastReviewAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get suspended =>
      $composableBuilder(column: $table.suspended, builder: (column) => column);

  GeneratedColumn<int> get buriedUntil => $composableBuilder(
    column: $table.buriedUntil,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$NotesTableAnnotationComposer get noteId {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> reviewsRefs<T extends Object>(
    Expression<T> Function($$ReviewsTableAnnotationComposer a) f,
  ) {
    final $$ReviewsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviews,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewsTableAnnotationComposer(
            $db: $db,
            $table: $db.reviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CardsTable,
          CardRow,
          $$CardsTableFilterComposer,
          $$CardsTableOrderingComposer,
          $$CardsTableAnnotationComposer,
          $$CardsTableCreateCompanionBuilder,
          $$CardsTableUpdateCompanionBuilder,
          (CardRow, $$CardsTableReferences),
          CardRow,
          PrefetchHooks Function({bool noteId, bool reviewsRefs})
        > {
  $$CardsTableTableManager(_$AppDatabase db, $CardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> noteId = const Value.absent(),
                Value<String> cardType = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int?> dueAt = const Value.absent(),
                Value<double?> stability = const Value.absent(),
                Value<double?> difficulty = const Value.absent(),
                Value<int> elapsedDays = const Value.absent(),
                Value<int> scheduledDays = const Value.absent(),
                Value<int> stepIndex = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<int?> lastReviewAt = const Value.absent(),
                Value<bool> suspended = const Value.absent(),
                Value<int?> buriedUntil = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardsCompanion(
                id: id,
                noteId: noteId,
                cardType: cardType,
                state: state,
                dueAt: dueAt,
                stability: stability,
                difficulty: difficulty,
                elapsedDays: elapsedDays,
                scheduledDays: scheduledDays,
                stepIndex: stepIndex,
                reps: reps,
                lapses: lapses,
                lastReviewAt: lastReviewAt,
                suspended: suspended,
                buriedUntil: buriedUntil,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String noteId,
                required String cardType,
                Value<String> state = const Value.absent(),
                Value<int?> dueAt = const Value.absent(),
                Value<double?> stability = const Value.absent(),
                Value<double?> difficulty = const Value.absent(),
                Value<int> elapsedDays = const Value.absent(),
                Value<int> scheduledDays = const Value.absent(),
                Value<int> stepIndex = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<int?> lastReviewAt = const Value.absent(),
                Value<bool> suspended = const Value.absent(),
                Value<int?> buriedUntil = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CardsCompanion.insert(
                id: id,
                noteId: noteId,
                cardType: cardType,
                state: state,
                dueAt: dueAt,
                stability: stability,
                difficulty: difficulty,
                elapsedDays: elapsedDays,
                scheduledDays: scheduledDays,
                stepIndex: stepIndex,
                reps: reps,
                lapses: lapses,
                lastReviewAt: lastReviewAt,
                suspended: suspended,
                buriedUntil: buriedUntil,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardsTable, CardRow>(table),
                  $$CardsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({noteId = false, reviewsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (reviewsRefs) db.reviews],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (noteId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.noteId,
                        referencedTable: $$CardsTableReferences._noteIdTable(
                          db,
                        ),
                        referencedColumn: $$CardsTableReferences
                            ._noteIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (reviewsRefs)
                    await $_getPrefetchedDataByColumns<
                      CardRow,
                      $CardsTable,
                      ReviewRow,
                      $ReviewsTable
                    >(
                      currentTable: table,
                      referencedTable: $$CardsTableReferences._reviewsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$CardsTableReferences(db, table, p0).reviewsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'card_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CardsTable,
      CardRow,
      $$CardsTableFilterComposer,
      $$CardsTableOrderingComposer,
      $$CardsTableAnnotationComposer,
      $$CardsTableCreateCompanionBuilder,
      $$CardsTableUpdateCompanionBuilder,
      (CardRow, $$CardsTableReferences),
      CardRow,
      PrefetchHooks Function({bool noteId, bool reviewsRefs})
    >;
typedef $$ReviewsTableCreateCompanionBuilder = ReviewsCompanion Function({
  required String id,
  required String cardId,
  required int rating,
  required String stateBefore,
  required String stateAfter,
  Value<int?> dueBefore,
  required int dueAfter,
  required int reviewedAt,
  Value<int?> durationMs,
  Value<int> scheduledDays,
  Value<int> elapsedDays,
  Value<double?> stability,
  Value<double?> difficulty,
  Value<String?> fsrsJson,
  Value<int> rowid,
});
typedef $$ReviewsTableUpdateCompanionBuilder = ReviewsCompanion Function({
  Value<String> id,
  Value<String> cardId,
  Value<int> rating,
  Value<String> stateBefore,
  Value<String> stateAfter,
  Value<int?> dueBefore,
  Value<int> dueAfter,
  Value<int> reviewedAt,
  Value<int?> durationMs,
  Value<int> scheduledDays,
  Value<int> elapsedDays,
  Value<double?> stability,
  Value<double?> difficulty,
  Value<String?> fsrsJson,
  Value<int> rowid,
});

final class $$ReviewsTableReferences
    extends BaseReferences<_$AppDatabase, $ReviewsTable, ReviewRow> {
  $$ReviewsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CardsTable _cardIdTable(_$AppDatabase db) =>
      db.cards.createAlias('reviews__card_id__cards__id');

  $$CardsTableProcessedTableManager get cardId {
    final $_column = $_itemColumn<String>('card_id')!;

    final manager = $$CardsTableTableManager(
      $_db,
      $_db.cards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReviewsTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewsTable> {
  $$ReviewsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stateBefore => $composableBuilder(
    column: $table.stateBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stateAfter => $composableBuilder(
    column: $table.stateAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueBefore => $composableBuilder(
    column: $table.dueBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueAfter => $composableBuilder(
    column: $table.dueAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scheduledDays => $composableBuilder(
    column: $table.scheduledDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get elapsedDays => $composableBuilder(
    column: $table.elapsedDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fsrsJson => $composableBuilder(
    column: $table.fsrsJson,
    builder: (column) => ColumnFilters(column),
  );

  $$CardsTableFilterComposer get cardId {
    final $$CardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableFilterComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewsTable> {
  $$ReviewsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stateBefore => $composableBuilder(
    column: $table.stateBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stateAfter => $composableBuilder(
    column: $table.stateAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueBefore => $composableBuilder(
    column: $table.dueBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueAfter => $composableBuilder(
    column: $table.dueAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scheduledDays => $composableBuilder(
    column: $table.scheduledDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get elapsedDays => $composableBuilder(
    column: $table.elapsedDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fsrsJson => $composableBuilder(
    column: $table.fsrsJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$CardsTableOrderingComposer get cardId {
    final $$CardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableOrderingComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewsTable> {
  $$ReviewsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<String> get stateBefore => $composableBuilder(
    column: $table.stateBefore,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stateAfter => $composableBuilder(
    column: $table.stateAfter,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dueBefore =>
      $composableBuilder(column: $table.dueBefore, builder: (column) => column);

  GeneratedColumn<int> get dueAfter =>
      $composableBuilder(column: $table.dueAfter, builder: (column) => column);

  GeneratedColumn<int> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get scheduledDays => $composableBuilder(
    column: $table.scheduledDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get elapsedDays => $composableBuilder(
    column: $table.elapsedDays,
    builder: (column) => column,
  );

  GeneratedColumn<double> get stability =>
      $composableBuilder(column: $table.stability, builder: (column) => column);

  GeneratedColumn<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fsrsJson =>
      $composableBuilder(column: $table.fsrsJson, builder: (column) => column);

  $$CardsTableAnnotationComposer get cardId {
    final $$CardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableAnnotationComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReviewsTable,
          ReviewRow,
          $$ReviewsTableFilterComposer,
          $$ReviewsTableOrderingComposer,
          $$ReviewsTableAnnotationComposer,
          $$ReviewsTableCreateCompanionBuilder,
          $$ReviewsTableUpdateCompanionBuilder,
          (ReviewRow, $$ReviewsTableReferences),
          ReviewRow,
          PrefetchHooks Function({bool cardId})
        > {
  $$ReviewsTableTableManager(_$AppDatabase db, $ReviewsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> cardId = const Value.absent(),
                Value<int> rating = const Value.absent(),
                Value<String> stateBefore = const Value.absent(),
                Value<String> stateAfter = const Value.absent(),
                Value<int?> dueBefore = const Value.absent(),
                Value<int> dueAfter = const Value.absent(),
                Value<int> reviewedAt = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int> scheduledDays = const Value.absent(),
                Value<int> elapsedDays = const Value.absent(),
                Value<double?> stability = const Value.absent(),
                Value<double?> difficulty = const Value.absent(),
                Value<String?> fsrsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewsCompanion(
                id: id,
                cardId: cardId,
                rating: rating,
                stateBefore: stateBefore,
                stateAfter: stateAfter,
                dueBefore: dueBefore,
                dueAfter: dueAfter,
                reviewedAt: reviewedAt,
                durationMs: durationMs,
                scheduledDays: scheduledDays,
                elapsedDays: elapsedDays,
                stability: stability,
                difficulty: difficulty,
                fsrsJson: fsrsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String cardId,
                required int rating,
                required String stateBefore,
                required String stateAfter,
                Value<int?> dueBefore = const Value.absent(),
                required int dueAfter,
                required int reviewedAt,
                Value<int?> durationMs = const Value.absent(),
                Value<int> scheduledDays = const Value.absent(),
                Value<int> elapsedDays = const Value.absent(),
                Value<double?> stability = const Value.absent(),
                Value<double?> difficulty = const Value.absent(),
                Value<String?> fsrsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewsCompanion.insert(
                id: id,
                cardId: cardId,
                rating: rating,
                stateBefore: stateBefore,
                stateAfter: stateAfter,
                dueBefore: dueBefore,
                dueAfter: dueAfter,
                reviewedAt: reviewedAt,
                durationMs: durationMs,
                scheduledDays: scheduledDays,
                elapsedDays: elapsedDays,
                stability: stability,
                difficulty: difficulty,
                fsrsJson: fsrsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewsTable, ReviewRow>(table),
                  $$ReviewsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cardId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (cardId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cardId,
                        referencedTable: $$ReviewsTableReferences._cardIdTable(
                          db,
                        ),
                        referencedColumn: $$ReviewsTableReferences
                            ._cardIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReviewsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReviewsTable,
      ReviewRow,
      $$ReviewsTableFilterComposer,
      $$ReviewsTableOrderingComposer,
      $$ReviewsTableAnnotationComposer,
      $$ReviewsTableCreateCompanionBuilder,
      $$ReviewsTableUpdateCompanionBuilder,
      (ReviewRow, $$ReviewsTableReferences),
      ReviewRow,
      PrefetchHooks Function({bool cardId})
    >;
typedef $$MediaAssetsTableCreateCompanionBuilder =
    MediaAssetsCompanion Function({
      required String id,
      required String sha256,
      required String kind,
      required String mime,
      required String relativePath,
      required int bytes,
      Value<int?> width,
      Value<int?> height,
      Value<int?> durationMs,
      Value<int> refCount,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$MediaAssetsTableUpdateCompanionBuilder =
    MediaAssetsCompanion Function({
      Value<String> id,
      Value<String> sha256,
      Value<String> kind,
      Value<String> mime,
      Value<String> relativePath,
      Value<int> bytes,
      Value<int?> width,
      Value<int?> height,
      Value<int?> durationMs,
      Value<int> refCount,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $$MediaAssetsTableReferences
    extends BaseReferences<_$AppDatabase, $MediaAssetsTable, MediaAssetRow> {
  $$MediaAssetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$NoteMediaTable, List<NoteMediaRow>>
  _noteMediaRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.noteMedia,
    aliasName: 'media_assets__id__note_media__media_id',
  );

  $$NoteMediaTableProcessedTableManager get noteMediaRefs {
    final manager = $$NoteMediaTableTableManager(
      $_db,
      $_db.noteMedia,
    ).filter((f) => f.mediaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_noteMediaRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MediaAssetsTableFilterComposer
    extends Composer<_$AppDatabase, $MediaAssetsTable> {
  $$MediaAssetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get refCount => $composableBuilder(
    column: $table.refCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> noteMediaRefs(
    Expression<bool> Function($$NoteMediaTableFilterComposer f) f,
  ) {
    final $$NoteMediaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteMedia,
      getReferencedColumn: (t) => t.mediaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteMediaTableFilterComposer(
            $db: $db,
            $table: $db.noteMedia,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MediaAssetsTableOrderingComposer
    extends Composer<_$AppDatabase, $MediaAssetsTable> {
  $$MediaAssetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get refCount => $composableBuilder(
    column: $table.refCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MediaAssetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MediaAssetsTable> {
  $$MediaAssetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get mime =>
      $composableBuilder(column: $table.mime, builder: (column) => column);

  GeneratedColumn<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get refCount =>
      $composableBuilder(column: $table.refCount, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> noteMediaRefs<T extends Object>(
    Expression<T> Function($$NoteMediaTableAnnotationComposer a) f,
  ) {
    final $$NoteMediaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteMedia,
      getReferencedColumn: (t) => t.mediaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteMediaTableAnnotationComposer(
            $db: $db,
            $table: $db.noteMedia,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MediaAssetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MediaAssetsTable,
          MediaAssetRow,
          $$MediaAssetsTableFilterComposer,
          $$MediaAssetsTableOrderingComposer,
          $$MediaAssetsTableAnnotationComposer,
          $$MediaAssetsTableCreateCompanionBuilder,
          $$MediaAssetsTableUpdateCompanionBuilder,
          (MediaAssetRow, $$MediaAssetsTableReferences),
          MediaAssetRow,
          PrefetchHooks Function({bool noteMediaRefs})
        > {
  $$MediaAssetsTableTableManager(_$AppDatabase db, $MediaAssetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MediaAssetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MediaAssetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MediaAssetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> mime = const Value.absent(),
                Value<String> relativePath = const Value.absent(),
                Value<int> bytes = const Value.absent(),
                Value<int?> width = const Value.absent(),
                Value<int?> height = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int> refCount = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaAssetsCompanion(
                id: id,
                sha256: sha256,
                kind: kind,
                mime: mime,
                relativePath: relativePath,
                bytes: bytes,
                width: width,
                height: height,
                durationMs: durationMs,
                refCount: refCount,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sha256,
                required String kind,
                required String mime,
                required String relativePath,
                required int bytes,
                Value<int?> width = const Value.absent(),
                Value<int?> height = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int> refCount = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => MediaAssetsCompanion.insert(
                id: id,
                sha256: sha256,
                kind: kind,
                mime: mime,
                relativePath: relativePath,
                bytes: bytes,
                width: width,
                height: height,
                durationMs: durationMs,
                refCount: refCount,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MediaAssetsTable, MediaAssetRow>(table),
                  $$MediaAssetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({noteMediaRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (noteMediaRefs) db.noteMedia],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (noteMediaRefs)
                    await $_getPrefetchedDataByColumns<
                      MediaAssetRow,
                      $MediaAssetsTable,
                      NoteMediaRow,
                      $NoteMediaTable
                    >(
                      currentTable: table,
                      referencedTable: $$MediaAssetsTableReferences
                          ._noteMediaRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$MediaAssetsTableReferences(
                            db,
                            table,
                            p0,
                          ).noteMediaRefs,
                      currentColumn: 'id',
                      referencedColumn: 'media_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MediaAssetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MediaAssetsTable,
      MediaAssetRow,
      $$MediaAssetsTableFilterComposer,
      $$MediaAssetsTableOrderingComposer,
      $$MediaAssetsTableAnnotationComposer,
      $$MediaAssetsTableCreateCompanionBuilder,
      $$MediaAssetsTableUpdateCompanionBuilder,
      (MediaAssetRow, $$MediaAssetsTableReferences),
      MediaAssetRow,
      PrefetchHooks Function({bool noteMediaRefs})
    >;
typedef $$NoteMediaTableCreateCompanionBuilder = NoteMediaCompanion Function({
  required String noteId,
  required String mediaId,
  required String role,
  required int createdAt,
  Value<int> rowid,
});
typedef $$NoteMediaTableUpdateCompanionBuilder = NoteMediaCompanion Function({
  Value<String> noteId,
  Value<String> mediaId,
  Value<String> role,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $$NoteMediaTableReferences
    extends BaseReferences<_$AppDatabase, $NoteMediaTable, NoteMediaRow> {
  $$NoteMediaTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $NotesTable _noteIdTable(_$AppDatabase db) =>
      db.notes.createAlias('note_media__note_id__notes__id');

  $$NotesTableProcessedTableManager get noteId {
    final $_column = $_itemColumn<String>('note_id')!;

    final manager = $$NotesTableTableManager(
      $_db,
      $_db.notes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_noteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MediaAssetsTable _mediaIdTable(_$AppDatabase db) =>
      db.mediaAssets.createAlias('note_media__media_id__media_assets__id');

  $$MediaAssetsTableProcessedTableManager get mediaId {
    final $_column = $_itemColumn<String>('media_id')!;

    final manager = $$MediaAssetsTableTableManager(
      $_db,
      $_db.mediaAssets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_mediaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$NoteMediaTableFilterComposer
    extends Composer<_$AppDatabase, $NoteMediaTable> {
  $$NoteMediaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$NotesTableFilterComposer get noteId {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MediaAssetsTableFilterComposer get mediaId {
    final $$MediaAssetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaAssets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaAssetsTableFilterComposer(
            $db: $db,
            $table: $db.mediaAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteMediaTableOrderingComposer
    extends Composer<_$AppDatabase, $NoteMediaTable> {
  $$NoteMediaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$NotesTableOrderingComposer get noteId {
    final $$NotesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableOrderingComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MediaAssetsTableOrderingComposer get mediaId {
    final $$MediaAssetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaAssets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaAssetsTableOrderingComposer(
            $db: $db,
            $table: $db.mediaAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteMediaTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoteMediaTable> {
  $$NoteMediaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$NotesTableAnnotationComposer get noteId {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MediaAssetsTableAnnotationComposer get mediaId {
    final $$MediaAssetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaAssets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaAssetsTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteMediaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NoteMediaTable,
          NoteMediaRow,
          $$NoteMediaTableFilterComposer,
          $$NoteMediaTableOrderingComposer,
          $$NoteMediaTableAnnotationComposer,
          $$NoteMediaTableCreateCompanionBuilder,
          $$NoteMediaTableUpdateCompanionBuilder,
          (NoteMediaRow, $$NoteMediaTableReferences),
          NoteMediaRow,
          PrefetchHooks Function({bool noteId, bool mediaId})
        > {
  $$NoteMediaTableTableManager(_$AppDatabase db, $NoteMediaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteMediaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteMediaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteMediaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> noteId = const Value.absent(),
                Value<String> mediaId = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteMediaCompanion(
                noteId: noteId,
                mediaId: mediaId,
                role: role,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String noteId,
                required String mediaId,
                required String role,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => NoteMediaCompanion.insert(
                noteId: noteId,
                mediaId: mediaId,
                role: role,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoteMediaTable, NoteMediaRow>(table),
                  $$NoteMediaTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({noteId = false, mediaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (noteId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.noteId,
                        referencedTable: $$NoteMediaTableReferences
                            ._noteIdTable(db),
                        referencedColumn: $$NoteMediaTableReferences
                            ._noteIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (mediaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.mediaId,
                        referencedTable: $$NoteMediaTableReferences
                            ._mediaIdTable(db),
                        referencedColumn: $$NoteMediaTableReferences
                            ._mediaIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$NoteMediaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NoteMediaTable,
      NoteMediaRow,
      $$NoteMediaTableFilterComposer,
      $$NoteMediaTableOrderingComposer,
      $$NoteMediaTableAnnotationComposer,
      $$NoteMediaTableCreateCompanionBuilder,
      $$NoteMediaTableUpdateCompanionBuilder,
      (NoteMediaRow, $$NoteMediaTableReferences),
      NoteMediaRow,
      PrefetchHooks Function({bool noteId, bool mediaId})
    >;
typedef $$MediaJobsTableCreateCompanionBuilder = MediaJobsCompanion Function({
  required String id,
  Value<String?> noteId,
  required String kind,
  Value<String> status,
  Value<double> progress,
  Value<int> attempts,
  Value<String?> error,
  required String payloadJson,
  required int createdAt,
  Value<int?> startedAt,
  Value<int?> finishedAt,
  Value<int> rowid,
});
typedef $$MediaJobsTableUpdateCompanionBuilder = MediaJobsCompanion Function({
  Value<String> id,
  Value<String?> noteId,
  Value<String> kind,
  Value<String> status,
  Value<double> progress,
  Value<int> attempts,
  Value<String?> error,
  Value<String> payloadJson,
  Value<int> createdAt,
  Value<int?> startedAt,
  Value<int?> finishedAt,
  Value<int> rowid,
});

final class $$MediaJobsTableReferences
    extends BaseReferences<_$AppDatabase, $MediaJobsTable, MediaJobRow> {
  $$MediaJobsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $NotesTable _noteIdTable(_$AppDatabase db) =>
      db.notes.createAlias('media_jobs__note_id__notes__id');

  $$NotesTableProcessedTableManager? get noteId {
    final $_column = $_itemColumn<String>('note_id');
    if ($_column == null) return null;
    final manager = $$NotesTableTableManager(
      $_db,
      $_db.notes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_noteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MediaJobsTableFilterComposer
    extends Composer<_$AppDatabase, $MediaJobsTable> {
  $$MediaJobsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$NotesTableFilterComposer get noteId {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaJobsTableOrderingComposer
    extends Composer<_$AppDatabase, $MediaJobsTable> {
  $$MediaJobsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$NotesTableOrderingComposer get noteId {
    final $$NotesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableOrderingComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaJobsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MediaJobsTable> {
  $$MediaJobsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => column,
  );

  $$NotesTableAnnotationComposer get noteId {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaJobsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MediaJobsTable,
          MediaJobRow,
          $$MediaJobsTableFilterComposer,
          $$MediaJobsTableOrderingComposer,
          $$MediaJobsTableAnnotationComposer,
          $$MediaJobsTableCreateCompanionBuilder,
          $$MediaJobsTableUpdateCompanionBuilder,
          (MediaJobRow, $$MediaJobsTableReferences),
          MediaJobRow,
          PrefetchHooks Function({bool noteId})
        > {
  $$MediaJobsTableTableManager(_$AppDatabase db, $MediaJobsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MediaJobsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MediaJobsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MediaJobsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> noteId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> error = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int?> startedAt = const Value.absent(),
                Value<int?> finishedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaJobsCompanion(
                id: id,
                noteId: noteId,
                kind: kind,
                status: status,
                progress: progress,
                attempts: attempts,
                error: error,
                payloadJson: payloadJson,
                createdAt: createdAt,
                startedAt: startedAt,
                finishedAt: finishedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> noteId = const Value.absent(),
                required String kind,
                Value<String> status = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> error = const Value.absent(),
                required String payloadJson,
                required int createdAt,
                Value<int?> startedAt = const Value.absent(),
                Value<int?> finishedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaJobsCompanion.insert(
                id: id,
                noteId: noteId,
                kind: kind,
                status: status,
                progress: progress,
                attempts: attempts,
                error: error,
                payloadJson: payloadJson,
                createdAt: createdAt,
                startedAt: startedAt,
                finishedAt: finishedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MediaJobsTable, MediaJobRow>(table),
                  $$MediaJobsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({noteId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (noteId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.noteId,
                        referencedTable: $$MediaJobsTableReferences
                            ._noteIdTable(db),
                        referencedColumn: $$MediaJobsTableReferences
                            ._noteIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MediaJobsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MediaJobsTable,
      MediaJobRow,
      $$MediaJobsTableFilterComposer,
      $$MediaJobsTableOrderingComposer,
      $$MediaJobsTableAnnotationComposer,
      $$MediaJobsTableCreateCompanionBuilder,
      $$MediaJobsTableUpdateCompanionBuilder,
      (MediaJobRow, $$MediaJobsTableReferences),
      MediaJobRow,
      PrefetchHooks Function({bool noteId})
    >;
typedef $$SavedFiltersTableCreateCompanionBuilder =
    SavedFiltersCompanion Function({
      required String id,
      required String name,
      required String queryJson,
      Value<int> sortOrder,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$SavedFiltersTableUpdateCompanionBuilder =
    SavedFiltersCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> queryJson,
      Value<int> sortOrder,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$SavedFiltersTableFilterComposer
    extends Composer<_$AppDatabase, $SavedFiltersTable> {
  $$SavedFiltersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get queryJson => $composableBuilder(
    column: $table.queryJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedFiltersTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedFiltersTable> {
  $$SavedFiltersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get queryJson => $composableBuilder(
    column: $table.queryJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedFiltersTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedFiltersTable> {
  $$SavedFiltersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get queryJson =>
      $composableBuilder(column: $table.queryJson, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SavedFiltersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedFiltersTable,
          SavedFilterRow,
          $$SavedFiltersTableFilterComposer,
          $$SavedFiltersTableOrderingComposer,
          $$SavedFiltersTableAnnotationComposer,
          $$SavedFiltersTableCreateCompanionBuilder,
          $$SavedFiltersTableUpdateCompanionBuilder,
          (
            SavedFilterRow,
            BaseReferences<_$AppDatabase, $SavedFiltersTable, SavedFilterRow>,
          ),
          SavedFilterRow,
          PrefetchHooks Function()
        > {
  $$SavedFiltersTableTableManager(_$AppDatabase db, $SavedFiltersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedFiltersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedFiltersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedFiltersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> queryJson = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedFiltersCompanion(
                id: id,
                name: name,
                queryJson: queryJson,
                sortOrder: sortOrder,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String queryJson,
                Value<int> sortOrder = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => SavedFiltersCompanion.insert(
                id: id,
                name: name,
                queryJson: queryJson,
                sortOrder: sortOrder,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedFiltersTable, SavedFilterRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SavedFiltersTable,
                    SavedFilterRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedFiltersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedFiltersTable,
      SavedFilterRow,
      $$SavedFiltersTableFilterComposer,
      $$SavedFiltersTableOrderingComposer,
      $$SavedFiltersTableAnnotationComposer,
      $$SavedFiltersTableCreateCompanionBuilder,
      $$SavedFiltersTableUpdateCompanionBuilder,
      (
        SavedFilterRow,
        BaseReferences<_$AppDatabase, $SavedFiltersTable, SavedFilterRow>,
      ),
      SavedFilterRow,
      PrefetchHooks Function()
    >;
typedef $$AiProfilesTableCreateCompanionBuilder = AiProfilesCompanion Function({
  required String id,
  required String name,
  required String provider,
  required String baseUrl,
  required String model,
  Value<String?> keyRef,
  Value<String?> paramsJson,
  Value<bool> enabled,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$AiProfilesTableUpdateCompanionBuilder = AiProfilesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> provider,
  Value<String> baseUrl,
  Value<String> model,
  Value<String?> keyRef,
  Value<String?> paramsJson,
  Value<bool> enabled,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $$AiProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $AiProfilesTable> {
  $$AiProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baseUrl => $composableBuilder(
    column: $table.baseUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keyRef => $composableBuilder(
    column: $table.keyRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paramsJson => $composableBuilder(
    column: $table.paramsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AiProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $AiProfilesTable> {
  $$AiProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseUrl => $composableBuilder(
    column: $table.baseUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keyRef => $composableBuilder(
    column: $table.keyRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paramsJson => $composableBuilder(
    column: $table.paramsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AiProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AiProfilesTable> {
  $$AiProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get provider =>
      $composableBuilder(column: $table.provider, builder: (column) => column);

  GeneratedColumn<String> get baseUrl =>
      $composableBuilder(column: $table.baseUrl, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<String> get keyRef =>
      $composableBuilder(column: $table.keyRef, builder: (column) => column);

  GeneratedColumn<String> get paramsJson => $composableBuilder(
    column: $table.paramsJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AiProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AiProfilesTable,
          AiProfileRow,
          $$AiProfilesTableFilterComposer,
          $$AiProfilesTableOrderingComposer,
          $$AiProfilesTableAnnotationComposer,
          $$AiProfilesTableCreateCompanionBuilder,
          $$AiProfilesTableUpdateCompanionBuilder,
          (
            AiProfileRow,
            BaseReferences<_$AppDatabase, $AiProfilesTable, AiProfileRow>,
          ),
          AiProfileRow,
          PrefetchHooks Function()
        > {
  $$AiProfilesTableTableManager(_$AppDatabase db, $AiProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AiProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AiProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AiProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> provider = const Value.absent(),
                Value<String> baseUrl = const Value.absent(),
                Value<String> model = const Value.absent(),
                Value<String?> keyRef = const Value.absent(),
                Value<String?> paramsJson = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AiProfilesCompanion(
                id: id,
                name: name,
                provider: provider,
                baseUrl: baseUrl,
                model: model,
                keyRef: keyRef,
                paramsJson: paramsJson,
                enabled: enabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String provider,
                required String baseUrl,
                required String model,
                Value<String?> keyRef = const Value.absent(),
                Value<String?> paramsJson = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AiProfilesCompanion.insert(
                id: id,
                name: name,
                provider: provider,
                baseUrl: baseUrl,
                model: model,
                keyRef: keyRef,
                paramsJson: paramsJson,
                enabled: enabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AiProfilesTable, AiProfileRow>(table),
                  BaseReferences<_$AppDatabase, $AiProfilesTable, AiProfileRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AiProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AiProfilesTable,
      AiProfileRow,
      $$AiProfilesTableFilterComposer,
      $$AiProfilesTableOrderingComposer,
      $$AiProfilesTableAnnotationComposer,
      $$AiProfilesTableCreateCompanionBuilder,
      $$AiProfilesTableUpdateCompanionBuilder,
      (
        AiProfileRow,
        BaseReferences<_$AppDatabase, $AiProfilesTable, AiProfileRow>,
      ),
      AiProfileRow,
      PrefetchHooks Function()
    >;
typedef $$AiThreadsTableCreateCompanionBuilder = AiThreadsCompanion Function({
  required String id,
  Value<String?> episodeId,
  Value<int?> lineId,
  Value<String?> action,
  Value<String?> title,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$AiThreadsTableUpdateCompanionBuilder = AiThreadsCompanion Function({
  Value<String> id,
  Value<String?> episodeId,
  Value<int?> lineId,
  Value<String?> action,
  Value<String?> title,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $$AiThreadsTableReferences
    extends BaseReferences<_$AppDatabase, $AiThreadsTable, AiThreadRow> {
  $$AiThreadsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LibraryEpisodesTable _episodeIdTable(_$AppDatabase db) => db
      .libraryEpisodes
      .createAlias('ai_threads__episode_id__library_episodes__id');

  $$LibraryEpisodesTableProcessedTableManager? get episodeId {
    final $_column = $_itemColumn<String>('episode_id');
    if ($_column == null) return null;
    final manager = $$LibraryEpisodesTableTableManager(
      $_db,
      $_db.libraryEpisodes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_episodeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SubtitleLinesTable _lineIdTable(_$AppDatabase db) =>
      db.subtitleLines.createAlias('ai_threads__line_id__subtitle_lines__id');

  $$SubtitleLinesTableProcessedTableManager? get lineId {
    final $_column = $_itemColumn<int>('line_id');
    if ($_column == null) return null;
    final manager = $$SubtitleLinesTableTableManager(
      $_db,
      $_db.subtitleLines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AiMessagesTable, List<AiMessageRow>>
  _aiMessagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.aiMessages,
    aliasName: 'ai_threads__id__ai_messages__thread_id',
  );

  $$AiMessagesTableProcessedTableManager get aiMessagesRefs {
    final manager = $$AiMessagesTableTableManager(
      $_db,
      $_db.aiMessages,
    ).filter((f) => f.threadId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_aiMessagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AiThreadsTableFilterComposer
    extends Composer<_$AppDatabase, $AiThreadsTable> {
  $$AiThreadsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$LibraryEpisodesTableFilterComposer get episodeId {
    final $$LibraryEpisodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.episodeId,
      referencedTable: $db.libraryEpisodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryEpisodesTableFilterComposer(
            $db: $db,
            $table: $db.libraryEpisodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SubtitleLinesTableFilterComposer get lineId {
    final $$SubtitleLinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lineId,
      referencedTable: $db.subtitleLines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubtitleLinesTableFilterComposer(
            $db: $db,
            $table: $db.subtitleLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> aiMessagesRefs(
    Expression<bool> Function($$AiMessagesTableFilterComposer f) f,
  ) {
    final $$AiMessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.aiMessages,
      getReferencedColumn: (t) => t.threadId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AiMessagesTableFilterComposer(
            $db: $db,
            $table: $db.aiMessages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AiThreadsTableOrderingComposer
    extends Composer<_$AppDatabase, $AiThreadsTable> {
  $$AiThreadsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$LibraryEpisodesTableOrderingComposer get episodeId {
    final $$LibraryEpisodesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.episodeId,
      referencedTable: $db.libraryEpisodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryEpisodesTableOrderingComposer(
            $db: $db,
            $table: $db.libraryEpisodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SubtitleLinesTableOrderingComposer get lineId {
    final $$SubtitleLinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lineId,
      referencedTable: $db.subtitleLines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubtitleLinesTableOrderingComposer(
            $db: $db,
            $table: $db.subtitleLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AiThreadsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AiThreadsTable> {
  $$AiThreadsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$LibraryEpisodesTableAnnotationComposer get episodeId {
    final $$LibraryEpisodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.episodeId,
      referencedTable: $db.libraryEpisodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryEpisodesTableAnnotationComposer(
            $db: $db,
            $table: $db.libraryEpisodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SubtitleLinesTableAnnotationComposer get lineId {
    final $$SubtitleLinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lineId,
      referencedTable: $db.subtitleLines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubtitleLinesTableAnnotationComposer(
            $db: $db,
            $table: $db.subtitleLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> aiMessagesRefs<T extends Object>(
    Expression<T> Function($$AiMessagesTableAnnotationComposer a) f,
  ) {
    final $$AiMessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.aiMessages,
      getReferencedColumn: (t) => t.threadId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AiMessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.aiMessages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AiThreadsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AiThreadsTable,
          AiThreadRow,
          $$AiThreadsTableFilterComposer,
          $$AiThreadsTableOrderingComposer,
          $$AiThreadsTableAnnotationComposer,
          $$AiThreadsTableCreateCompanionBuilder,
          $$AiThreadsTableUpdateCompanionBuilder,
          (AiThreadRow, $$AiThreadsTableReferences),
          AiThreadRow,
          PrefetchHooks Function({
            bool episodeId,
            bool lineId,
            bool aiMessagesRefs,
          })
        > {
  $$AiThreadsTableTableManager(_$AppDatabase db, $AiThreadsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AiThreadsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AiThreadsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AiThreadsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> episodeId = const Value.absent(),
                Value<int?> lineId = const Value.absent(),
                Value<String?> action = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AiThreadsCompanion(
                id: id,
                episodeId: episodeId,
                lineId: lineId,
                action: action,
                title: title,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> episodeId = const Value.absent(),
                Value<int?> lineId = const Value.absent(),
                Value<String?> action = const Value.absent(),
                Value<String?> title = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AiThreadsCompanion.insert(
                id: id,
                episodeId: episodeId,
                lineId: lineId,
                action: action,
                title: title,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AiThreadsTable, AiThreadRow>(table),
                  $$AiThreadsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({episodeId = false, lineId = false, aiMessagesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (aiMessagesRefs) db.aiMessages],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (episodeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.episodeId,
                            referencedTable: $$AiThreadsTableReferences
                                ._episodeIdTable(db),
                            referencedColumn: $$AiThreadsTableReferences
                                ._episodeIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (lineId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.lineId,
                            referencedTable: $$AiThreadsTableReferences
                                ._lineIdTable(db),
                            referencedColumn: $$AiThreadsTableReferences
                                ._lineIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (aiMessagesRefs)
                        await $_getPrefetchedDataByColumns<
                          AiThreadRow,
                          $AiThreadsTable,
                          AiMessageRow,
                          $AiMessagesTable
                        >(
                          currentTable: table,
                          referencedTable: $$AiThreadsTableReferences
                              ._aiMessagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AiThreadsTableReferences(
                                db,
                                table,
                                p0,
                              ).aiMessagesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'thread_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AiThreadsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AiThreadsTable,
      AiThreadRow,
      $$AiThreadsTableFilterComposer,
      $$AiThreadsTableOrderingComposer,
      $$AiThreadsTableAnnotationComposer,
      $$AiThreadsTableCreateCompanionBuilder,
      $$AiThreadsTableUpdateCompanionBuilder,
      (AiThreadRow, $$AiThreadsTableReferences),
      AiThreadRow,
      PrefetchHooks Function({bool episodeId, bool lineId, bool aiMessagesRefs})
    >;
typedef $$AiMessagesTableCreateCompanionBuilder = AiMessagesCompanion Function({
  required String id,
  required String threadId,
  required String role,
  required String content,
  Value<String?> model,
  Value<String?> usageJson,
  required int createdAt,
  Value<int> rowid,
});
typedef $$AiMessagesTableUpdateCompanionBuilder = AiMessagesCompanion Function({
  Value<String> id,
  Value<String> threadId,
  Value<String> role,
  Value<String> content,
  Value<String?> model,
  Value<String?> usageJson,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $$AiMessagesTableReferences
    extends BaseReferences<_$AppDatabase, $AiMessagesTable, AiMessageRow> {
  $$AiMessagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AiThreadsTable _threadIdTable(_$AppDatabase db) =>
      db.aiThreads.createAlias('ai_messages__thread_id__ai_threads__id');

  $$AiThreadsTableProcessedTableManager get threadId {
    final $_column = $_itemColumn<String>('thread_id')!;

    final manager = $$AiThreadsTableTableManager(
      $_db,
      $_db.aiThreads,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_threadIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AiMessagesTableFilterComposer
    extends Composer<_$AppDatabase, $AiMessagesTable> {
  $$AiMessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usageJson => $composableBuilder(
    column: $table.usageJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AiThreadsTableFilterComposer get threadId {
    final $$AiThreadsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.threadId,
      referencedTable: $db.aiThreads,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AiThreadsTableFilterComposer(
            $db: $db,
            $table: $db.aiThreads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AiMessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $AiMessagesTable> {
  $$AiMessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usageJson => $composableBuilder(
    column: $table.usageJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AiThreadsTableOrderingComposer get threadId {
    final $$AiThreadsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.threadId,
      referencedTable: $db.aiThreads,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AiThreadsTableOrderingComposer(
            $db: $db,
            $table: $db.aiThreads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AiMessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AiMessagesTable> {
  $$AiMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<String> get usageJson =>
      $composableBuilder(column: $table.usageJson, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$AiThreadsTableAnnotationComposer get threadId {
    final $$AiThreadsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.threadId,
      referencedTable: $db.aiThreads,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AiThreadsTableAnnotationComposer(
            $db: $db,
            $table: $db.aiThreads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AiMessagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AiMessagesTable,
          AiMessageRow,
          $$AiMessagesTableFilterComposer,
          $$AiMessagesTableOrderingComposer,
          $$AiMessagesTableAnnotationComposer,
          $$AiMessagesTableCreateCompanionBuilder,
          $$AiMessagesTableUpdateCompanionBuilder,
          (AiMessageRow, $$AiMessagesTableReferences),
          AiMessageRow,
          PrefetchHooks Function({bool threadId})
        > {
  $$AiMessagesTableTableManager(_$AppDatabase db, $AiMessagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AiMessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AiMessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AiMessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> threadId = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String?> model = const Value.absent(),
                Value<String?> usageJson = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AiMessagesCompanion(
                id: id,
                threadId: threadId,
                role: role,
                content: content,
                model: model,
                usageJson: usageJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String threadId,
                required String role,
                required String content,
                Value<String?> model = const Value.absent(),
                Value<String?> usageJson = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => AiMessagesCompanion.insert(
                id: id,
                threadId: threadId,
                role: role,
                content: content,
                model: model,
                usageJson: usageJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AiMessagesTable, AiMessageRow>(table),
                  $$AiMessagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({threadId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (threadId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.threadId,
                        referencedTable: $$AiMessagesTableReferences
                            ._threadIdTable(db),
                        referencedColumn: $$AiMessagesTableReferences
                            ._threadIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AiMessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AiMessagesTable,
      AiMessageRow,
      $$AiMessagesTableFilterComposer,
      $$AiMessagesTableOrderingComposer,
      $$AiMessagesTableAnnotationComposer,
      $$AiMessagesTableCreateCompanionBuilder,
      $$AiMessagesTableUpdateCompanionBuilder,
      (AiMessageRow, $$AiMessagesTableReferences),
      AiMessageRow,
      PrefetchHooks Function({bool threadId})
    >;
typedef $$AiCacheTableCreateCompanionBuilder = AiCacheCompanion Function({
  required String cacheKey,
  required String response,
  required int createdAt,
  Value<int?> expiresAt,
  Value<int> rowid,
});
typedef $$AiCacheTableUpdateCompanionBuilder = AiCacheCompanion Function({
  Value<String> cacheKey,
  Value<String> response,
  Value<int> createdAt,
  Value<int?> expiresAt,
  Value<int> rowid,
});

class $$AiCacheTableFilterComposer
    extends Composer<_$AppDatabase, $AiCacheTable> {
  $$AiCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get response => $composableBuilder(
    column: $table.response,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AiCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $AiCacheTable> {
  $$AiCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get response => $composableBuilder(
    column: $table.response,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AiCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $AiCacheTable> {
  $$AiCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cacheKey =>
      $composableBuilder(column: $table.cacheKey, builder: (column) => column);

  GeneratedColumn<String> get response =>
      $composableBuilder(column: $table.response, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);
}

class $$AiCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AiCacheTable,
          AiCacheRow,
          $$AiCacheTableFilterComposer,
          $$AiCacheTableOrderingComposer,
          $$AiCacheTableAnnotationComposer,
          $$AiCacheTableCreateCompanionBuilder,
          $$AiCacheTableUpdateCompanionBuilder,
          (
            AiCacheRow,
            BaseReferences<_$AppDatabase, $AiCacheTable, AiCacheRow>,
          ),
          AiCacheRow,
          PrefetchHooks Function()
        > {
  $$AiCacheTableTableManager(_$AppDatabase db, $AiCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AiCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AiCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AiCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> cacheKey = const Value.absent(),
                Value<String> response = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int?> expiresAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AiCacheCompanion(
                cacheKey: cacheKey,
                response: response,
                createdAt: createdAt,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cacheKey,
                required String response,
                required int createdAt,
                Value<int?> expiresAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AiCacheCompanion.insert(
                cacheKey: cacheKey,
                response: response,
                createdAt: createdAt,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AiCacheTable, AiCacheRow>(table),
                  BaseReferences<_$AppDatabase, $AiCacheTable, AiCacheRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AiCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AiCacheTable,
      AiCacheRow,
      $$AiCacheTableFilterComposer,
      $$AiCacheTableOrderingComposer,
      $$AiCacheTableAnnotationComposer,
      $$AiCacheTableCreateCompanionBuilder,
      $$AiCacheTableUpdateCompanionBuilder,
      (AiCacheRow, BaseReferences<_$AppDatabase, $AiCacheTable, AiCacheRow>),
      AiCacheRow,
      PrefetchHooks Function()
    >;
typedef $$WordNotesTableCreateCompanionBuilder = WordNotesCompanion Function({
  required String id,
  required String expression,
  Value<String?> reading,
  Value<String?> dictionarySource,
  Value<String?> title,
  required String body,
  Value<String> origin,
  Value<String?> aiAction,
  Value<String?> aiProfileId,
  Value<String?> aiContext,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$WordNotesTableUpdateCompanionBuilder = WordNotesCompanion Function({
  Value<String> id,
  Value<String> expression,
  Value<String?> reading,
  Value<String?> dictionarySource,
  Value<String?> title,
  Value<String> body,
  Value<String> origin,
  Value<String?> aiAction,
  Value<String?> aiProfileId,
  Value<String?> aiContext,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $$WordNotesTableFilterComposer
    extends Composer<_$AppDatabase, $WordNotesTable> {
  $$WordNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dictionarySource => $composableBuilder(
    column: $table.dictionarySource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiAction => $composableBuilder(
    column: $table.aiAction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiProfileId => $composableBuilder(
    column: $table.aiProfileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiContext => $composableBuilder(
    column: $table.aiContext,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WordNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $WordNotesTable> {
  $$WordNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dictionarySource => $composableBuilder(
    column: $table.dictionarySource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiAction => $composableBuilder(
    column: $table.aiAction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiProfileId => $composableBuilder(
    column: $table.aiProfileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiContext => $composableBuilder(
    column: $table.aiContext,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WordNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordNotesTable> {
  $$WordNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reading =>
      $composableBuilder(column: $table.reading, builder: (column) => column);

  GeneratedColumn<String> get dictionarySource => $composableBuilder(
    column: $table.dictionarySource,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get aiAction =>
      $composableBuilder(column: $table.aiAction, builder: (column) => column);

  GeneratedColumn<String> get aiProfileId => $composableBuilder(
    column: $table.aiProfileId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiContext =>
      $composableBuilder(column: $table.aiContext, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$WordNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WordNotesTable,
          WordNoteRow,
          $$WordNotesTableFilterComposer,
          $$WordNotesTableOrderingComposer,
          $$WordNotesTableAnnotationComposer,
          $$WordNotesTableCreateCompanionBuilder,
          $$WordNotesTableUpdateCompanionBuilder,
          (
            WordNoteRow,
            BaseReferences<_$AppDatabase, $WordNotesTable, WordNoteRow>,
          ),
          WordNoteRow,
          PrefetchHooks Function()
        > {
  $$WordNotesTableTableManager(_$AppDatabase db, $WordNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> expression = const Value.absent(),
                Value<String?> reading = const Value.absent(),
                Value<String?> dictionarySource = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String?> aiAction = const Value.absent(),
                Value<String?> aiProfileId = const Value.absent(),
                Value<String?> aiContext = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordNotesCompanion(
                id: id,
                expression: expression,
                reading: reading,
                dictionarySource: dictionarySource,
                title: title,
                body: body,
                origin: origin,
                aiAction: aiAction,
                aiProfileId: aiProfileId,
                aiContext: aiContext,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String expression,
                Value<String?> reading = const Value.absent(),
                Value<String?> dictionarySource = const Value.absent(),
                Value<String?> title = const Value.absent(),
                required String body,
                Value<String> origin = const Value.absent(),
                Value<String?> aiAction = const Value.absent(),
                Value<String?> aiProfileId = const Value.absent(),
                Value<String?> aiContext = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => WordNotesCompanion.insert(
                id: id,
                expression: expression,
                reading: reading,
                dictionarySource: dictionarySource,
                title: title,
                body: body,
                origin: origin,
                aiAction: aiAction,
                aiProfileId: aiProfileId,
                aiContext: aiContext,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordNotesTable, WordNoteRow>(table),
                  BaseReferences<_$AppDatabase, $WordNotesTable, WordNoteRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WordNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WordNotesTable,
      WordNoteRow,
      $$WordNotesTableFilterComposer,
      $$WordNotesTableOrderingComposer,
      $$WordNotesTableAnnotationComposer,
      $$WordNotesTableCreateCompanionBuilder,
      $$WordNotesTableUpdateCompanionBuilder,
      (
        WordNoteRow,
        BaseReferences<_$AppDatabase, $WordNotesTable, WordNoteRow>,
      ),
      WordNoteRow,
      PrefetchHooks Function()
    >;
typedef $$AchievementsTableCreateCompanionBuilder =
    AchievementsCompanion Function({
      required String id,
      required String key,
      required String titleKey,
      required String descriptionKey,
      required String category,
      required int target,
      Value<String?> icon,
      Value<int> coinReward,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$AchievementsTableUpdateCompanionBuilder =
    AchievementsCompanion Function({
      Value<String> id,
      Value<String> key,
      Value<String> titleKey,
      Value<String> descriptionKey,
      Value<String> category,
      Value<int> target,
      Value<String?> icon,
      Value<int> coinReward,
      Value<int> sortOrder,
      Value<int> rowid,
    });

final class $$AchievementsTableReferences
    extends BaseReferences<_$AppDatabase, $AchievementsTable, AchievementRow> {
  $$AchievementsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$UserAchievementsTable, List<UserAchievementRow>>
  _userAchievementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.userAchievements,
    aliasName: 'achievements__id__user_achievements__achievement_id',
  );

  $$UserAchievementsTableProcessedTableManager get userAchievementsRefs {
    final manager = $$UserAchievementsTableTableManager(
      $_db,
      $_db.userAchievements,
    ).filter((f) => f.achievementId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _userAchievementsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AchievementsTableFilterComposer
    extends Composer<_$AppDatabase, $AchievementsTable> {
  $$AchievementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleKey => $composableBuilder(
    column: $table.titleKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descriptionKey => $composableBuilder(
    column: $table.descriptionKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get coinReward => $composableBuilder(
    column: $table.coinReward,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> userAchievementsRefs(
    Expression<bool> Function($$UserAchievementsTableFilterComposer f) f,
  ) {
    final $$UserAchievementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userAchievements,
      getReferencedColumn: (t) => t.achievementId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAchievementsTableFilterComposer(
            $db: $db,
            $table: $db.userAchievements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AchievementsTableOrderingComposer
    extends Composer<_$AppDatabase, $AchievementsTable> {
  $$AchievementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleKey => $composableBuilder(
    column: $table.titleKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descriptionKey => $composableBuilder(
    column: $table.descriptionKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get coinReward => $composableBuilder(
    column: $table.coinReward,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AchievementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AchievementsTable> {
  $$AchievementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get titleKey =>
      $composableBuilder(column: $table.titleKey, builder: (column) => column);

  GeneratedColumn<String> get descriptionKey => $composableBuilder(
    column: $table.descriptionKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<int> get coinReward => $composableBuilder(
    column: $table.coinReward,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  Expression<T> userAchievementsRefs<T extends Object>(
    Expression<T> Function($$UserAchievementsTableAnnotationComposer a) f,
  ) {
    final $$UserAchievementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userAchievements,
      getReferencedColumn: (t) => t.achievementId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAchievementsTableAnnotationComposer(
            $db: $db,
            $table: $db.userAchievements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AchievementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AchievementsTable,
          AchievementRow,
          $$AchievementsTableFilterComposer,
          $$AchievementsTableOrderingComposer,
          $$AchievementsTableAnnotationComposer,
          $$AchievementsTableCreateCompanionBuilder,
          $$AchievementsTableUpdateCompanionBuilder,
          (AchievementRow, $$AchievementsTableReferences),
          AchievementRow,
          PrefetchHooks Function({bool userAchievementsRefs})
        > {
  $$AchievementsTableTableManager(_$AppDatabase db, $AchievementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AchievementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AchievementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AchievementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String> titleKey = const Value.absent(),
                Value<String> descriptionKey = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int> target = const Value.absent(),
                Value<String?> icon = const Value.absent(),
                Value<int> coinReward = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AchievementsCompanion(
                id: id,
                key: key,
                titleKey: titleKey,
                descriptionKey: descriptionKey,
                category: category,
                target: target,
                icon: icon,
                coinReward: coinReward,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String key,
                required String titleKey,
                required String descriptionKey,
                required String category,
                required int target,
                Value<String?> icon = const Value.absent(),
                Value<int> coinReward = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AchievementsCompanion.insert(
                id: id,
                key: key,
                titleKey: titleKey,
                descriptionKey: descriptionKey,
                category: category,
                target: target,
                icon: icon,
                coinReward: coinReward,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AchievementsTable, AchievementRow>(table),
                  $$AchievementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userAchievementsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (userAchievementsRefs) db.userAchievements,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (userAchievementsRefs)
                    await $_getPrefetchedDataByColumns<
                      AchievementRow,
                      $AchievementsTable,
                      UserAchievementRow,
                      $UserAchievementsTable
                    >(
                      currentTable: table,
                      referencedTable: $$AchievementsTableReferences
                          ._userAchievementsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$AchievementsTableReferences(
                            db,
                            table,
                            p0,
                          ).userAchievementsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'achievement_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$AchievementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AchievementsTable,
      AchievementRow,
      $$AchievementsTableFilterComposer,
      $$AchievementsTableOrderingComposer,
      $$AchievementsTableAnnotationComposer,
      $$AchievementsTableCreateCompanionBuilder,
      $$AchievementsTableUpdateCompanionBuilder,
      (AchievementRow, $$AchievementsTableReferences),
      AchievementRow,
      PrefetchHooks Function({bool userAchievementsRefs})
    >;
typedef $$UserAchievementsTableCreateCompanionBuilder =
    UserAchievementsCompanion Function({
      required String achievementId,
      Value<int> progress,
      Value<int?> unlockedAt,
      Value<bool> seen,
      Value<int> rowid,
    });
typedef $$UserAchievementsTableUpdateCompanionBuilder =
    UserAchievementsCompanion Function({
      Value<String> achievementId,
      Value<int> progress,
      Value<int?> unlockedAt,
      Value<bool> seen,
      Value<int> rowid,
    });

final class $$UserAchievementsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $UserAchievementsTable,
          UserAchievementRow
        > {
  $$UserAchievementsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AchievementsTable _achievementIdTable(_$AppDatabase db) => db
      .achievements
      .createAlias('user_achievements__achievement_id__achievements__id');

  $$AchievementsTableProcessedTableManager get achievementId {
    final $_column = $_itemColumn<String>('achievement_id')!;

    final manager = $$AchievementsTableTableManager(
      $_db,
      $_db.achievements,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_achievementIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UserAchievementsTableFilterComposer
    extends Composer<_$AppDatabase, $UserAchievementsTable> {
  $$UserAchievementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get seen => $composableBuilder(
    column: $table.seen,
    builder: (column) => ColumnFilters(column),
  );

  $$AchievementsTableFilterComposer get achievementId {
    final $$AchievementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.achievementId,
      referencedTable: $db.achievements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AchievementsTableFilterComposer(
            $db: $db,
            $table: $db.achievements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserAchievementsTableOrderingComposer
    extends Composer<_$AppDatabase, $UserAchievementsTable> {
  $$UserAchievementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get seen => $composableBuilder(
    column: $table.seen,
    builder: (column) => ColumnOrderings(column),
  );

  $$AchievementsTableOrderingComposer get achievementId {
    final $$AchievementsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.achievementId,
      referencedTable: $db.achievements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AchievementsTableOrderingComposer(
            $db: $db,
            $table: $db.achievements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserAchievementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserAchievementsTable> {
  $$UserAchievementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<int> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get seen =>
      $composableBuilder(column: $table.seen, builder: (column) => column);

  $$AchievementsTableAnnotationComposer get achievementId {
    final $$AchievementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.achievementId,
      referencedTable: $db.achievements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AchievementsTableAnnotationComposer(
            $db: $db,
            $table: $db.achievements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserAchievementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserAchievementsTable,
          UserAchievementRow,
          $$UserAchievementsTableFilterComposer,
          $$UserAchievementsTableOrderingComposer,
          $$UserAchievementsTableAnnotationComposer,
          $$UserAchievementsTableCreateCompanionBuilder,
          $$UserAchievementsTableUpdateCompanionBuilder,
          (UserAchievementRow, $$UserAchievementsTableReferences),
          UserAchievementRow,
          PrefetchHooks Function({bool achievementId})
        > {
  $$UserAchievementsTableTableManager(
    _$AppDatabase db,
    $UserAchievementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserAchievementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserAchievementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserAchievementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> achievementId = const Value.absent(),
                Value<int> progress = const Value.absent(),
                Value<int?> unlockedAt = const Value.absent(),
                Value<bool> seen = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserAchievementsCompanion(
                achievementId: achievementId,
                progress: progress,
                unlockedAt: unlockedAt,
                seen: seen,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String achievementId,
                Value<int> progress = const Value.absent(),
                Value<int?> unlockedAt = const Value.absent(),
                Value<bool> seen = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserAchievementsCompanion.insert(
                achievementId: achievementId,
                progress: progress,
                unlockedAt: unlockedAt,
                seen: seen,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserAchievementsTable, UserAchievementRow>(
                    table,
                  ),
                  $$UserAchievementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({achievementId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (achievementId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.achievementId,
                        referencedTable: $$UserAchievementsTableReferences
                            ._achievementIdTable(db),
                        referencedColumn: $$UserAchievementsTableReferences
                            ._achievementIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$UserAchievementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserAchievementsTable,
      UserAchievementRow,
      $$UserAchievementsTableFilterComposer,
      $$UserAchievementsTableOrderingComposer,
      $$UserAchievementsTableAnnotationComposer,
      $$UserAchievementsTableCreateCompanionBuilder,
      $$UserAchievementsTableUpdateCompanionBuilder,
      (UserAchievementRow, $$UserAchievementsTableReferences),
      UserAchievementRow,
      PrefetchHooks Function({bool achievementId})
    >;
typedef $$CoinLedgerTableCreateCompanionBuilder = CoinLedgerCompanion Function({
  required String id,
  required int amount,
  required String reason,
  Value<String?> refId,
  required int createdAt,
  Value<int> rowid,
});
typedef $$CoinLedgerTableUpdateCompanionBuilder = CoinLedgerCompanion Function({
  Value<String> id,
  Value<int> amount,
  Value<String> reason,
  Value<String?> refId,
  Value<int> createdAt,
  Value<int> rowid,
});

class $$CoinLedgerTableFilterComposer
    extends Composer<_$AppDatabase, $CoinLedgerTable> {
  $$CoinLedgerTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refId => $composableBuilder(
    column: $table.refId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CoinLedgerTableOrderingComposer
    extends Composer<_$AppDatabase, $CoinLedgerTable> {
  $$CoinLedgerTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refId => $composableBuilder(
    column: $table.refId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CoinLedgerTableAnnotationComposer
    extends Composer<_$AppDatabase, $CoinLedgerTable> {
  $$CoinLedgerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get refId =>
      $composableBuilder(column: $table.refId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CoinLedgerTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CoinLedgerTable,
          CoinLedgerRow,
          $$CoinLedgerTableFilterComposer,
          $$CoinLedgerTableOrderingComposer,
          $$CoinLedgerTableAnnotationComposer,
          $$CoinLedgerTableCreateCompanionBuilder,
          $$CoinLedgerTableUpdateCompanionBuilder,
          (
            CoinLedgerRow,
            BaseReferences<_$AppDatabase, $CoinLedgerTable, CoinLedgerRow>,
          ),
          CoinLedgerRow,
          PrefetchHooks Function()
        > {
  $$CoinLedgerTableTableManager(_$AppDatabase db, $CoinLedgerTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CoinLedgerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CoinLedgerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CoinLedgerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<String?> refId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CoinLedgerCompanion(
                id: id,
                amount: amount,
                reason: reason,
                refId: refId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int amount,
                required String reason,
                Value<String?> refId = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CoinLedgerCompanion.insert(
                id: id,
                amount: amount,
                reason: reason,
                refId: refId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CoinLedgerTable, CoinLedgerRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CoinLedgerTable,
                    CoinLedgerRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CoinLedgerTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CoinLedgerTable,
      CoinLedgerRow,
      $$CoinLedgerTableFilterComposer,
      $$CoinLedgerTableOrderingComposer,
      $$CoinLedgerTableAnnotationComposer,
      $$CoinLedgerTableCreateCompanionBuilder,
      $$CoinLedgerTableUpdateCompanionBuilder,
      (
        CoinLedgerRow,
        BaseReferences<_$AppDatabase, $CoinLedgerTable, CoinLedgerRow>,
      ),
      CoinLedgerRow,
      PrefetchHooks Function()
    >;
typedef $$ShopItemsTableCreateCompanionBuilder = ShopItemsCompanion Function({
  required String id,
  required String key,
  required String titleKey,
  required String descriptionKey,
  required String kind,
  required int price,
  required String assetPath,
  Value<int> sortOrder,
  Value<String> metadataJson,
  Value<int> rowid,
});
typedef $$ShopItemsTableUpdateCompanionBuilder = ShopItemsCompanion Function({
  Value<String> id,
  Value<String> key,
  Value<String> titleKey,
  Value<String> descriptionKey,
  Value<String> kind,
  Value<int> price,
  Value<String> assetPath,
  Value<int> sortOrder,
  Value<String> metadataJson,
  Value<int> rowid,
});

final class $$ShopItemsTableReferences
    extends BaseReferences<_$AppDatabase, $ShopItemsTable, ShopItemRow> {
  $$ShopItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$InventoryTable, List<InventoryRow>>
  _inventoryRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.inventory,
    aliasName: 'shop_items__id__inventory__item_id',
  );

  $$InventoryTableProcessedTableManager get inventoryRefs {
    final manager = $$InventoryTableTableManager(
      $_db,
      $_db.inventory,
    ).filter((f) => f.itemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_inventoryRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ShopItemsTableFilterComposer
    extends Composer<_$AppDatabase, $ShopItemsTable> {
  $$ShopItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleKey => $composableBuilder(
    column: $table.titleKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descriptionKey => $composableBuilder(
    column: $table.descriptionKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assetPath => $composableBuilder(
    column: $table.assetPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> inventoryRefs(
    Expression<bool> Function($$InventoryTableFilterComposer f) f,
  ) {
    final $$InventoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inventory,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoryTableFilterComposer(
            $db: $db,
            $table: $db.inventory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ShopItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ShopItemsTable> {
  $$ShopItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleKey => $composableBuilder(
    column: $table.titleKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descriptionKey => $composableBuilder(
    column: $table.descriptionKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assetPath => $composableBuilder(
    column: $table.assetPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ShopItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ShopItemsTable> {
  $$ShopItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get titleKey =>
      $composableBuilder(column: $table.titleKey, builder: (column) => column);

  GeneratedColumn<String> get descriptionKey => $composableBuilder(
    column: $table.descriptionKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<String> get assetPath =>
      $composableBuilder(column: $table.assetPath, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => column,
  );

  Expression<T> inventoryRefs<T extends Object>(
    Expression<T> Function($$InventoryTableAnnotationComposer a) f,
  ) {
    final $$InventoryTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inventory,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoryTableAnnotationComposer(
            $db: $db,
            $table: $db.inventory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ShopItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ShopItemsTable,
          ShopItemRow,
          $$ShopItemsTableFilterComposer,
          $$ShopItemsTableOrderingComposer,
          $$ShopItemsTableAnnotationComposer,
          $$ShopItemsTableCreateCompanionBuilder,
          $$ShopItemsTableUpdateCompanionBuilder,
          (ShopItemRow, $$ShopItemsTableReferences),
          ShopItemRow,
          PrefetchHooks Function({bool inventoryRefs})
        > {
  $$ShopItemsTableTableManager(_$AppDatabase db, $ShopItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShopItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShopItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShopItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String> titleKey = const Value.absent(),
                Value<String> descriptionKey = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> price = const Value.absent(),
                Value<String> assetPath = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> metadataJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShopItemsCompanion(
                id: id,
                key: key,
                titleKey: titleKey,
                descriptionKey: descriptionKey,
                kind: kind,
                price: price,
                assetPath: assetPath,
                sortOrder: sortOrder,
                metadataJson: metadataJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String key,
                required String titleKey,
                required String descriptionKey,
                required String kind,
                required int price,
                required String assetPath,
                Value<int> sortOrder = const Value.absent(),
                Value<String> metadataJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShopItemsCompanion.insert(
                id: id,
                key: key,
                titleKey: titleKey,
                descriptionKey: descriptionKey,
                kind: kind,
                price: price,
                assetPath: assetPath,
                sortOrder: sortOrder,
                metadataJson: metadataJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShopItemsTable, ShopItemRow>(table),
                  $$ShopItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({inventoryRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (inventoryRefs) db.inventory],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (inventoryRefs)
                    await $_getPrefetchedDataByColumns<
                      ShopItemRow,
                      $ShopItemsTable,
                      InventoryRow,
                      $InventoryTable
                    >(
                      currentTable: table,
                      referencedTable: $$ShopItemsTableReferences
                          ._inventoryRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ShopItemsTableReferences(
                            db,
                            table,
                            p0,
                          ).inventoryRefs,
                      currentColumn: 'id',
                      referencedColumn: 'item_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ShopItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ShopItemsTable,
      ShopItemRow,
      $$ShopItemsTableFilterComposer,
      $$ShopItemsTableOrderingComposer,
      $$ShopItemsTableAnnotationComposer,
      $$ShopItemsTableCreateCompanionBuilder,
      $$ShopItemsTableUpdateCompanionBuilder,
      (ShopItemRow, $$ShopItemsTableReferences),
      ShopItemRow,
      PrefetchHooks Function({bool inventoryRefs})
    >;
typedef $$InventoryTableCreateCompanionBuilder = InventoryCompanion Function({
  required String itemId,
  required int acquiredAt,
  Value<bool> equipped,
  Value<int> rowid,
});
typedef $$InventoryTableUpdateCompanionBuilder = InventoryCompanion Function({
  Value<String> itemId,
  Value<int> acquiredAt,
  Value<bool> equipped,
  Value<int> rowid,
});

final class $$InventoryTableReferences
    extends BaseReferences<_$AppDatabase, $InventoryTable, InventoryRow> {
  $$InventoryTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ShopItemsTable _itemIdTable(_$AppDatabase db) =>
      db.shopItems.createAlias('inventory__item_id__shop_items__id');

  $$ShopItemsTableProcessedTableManager get itemId {
    final $_column = $_itemColumn<String>('item_id')!;

    final manager = $$ShopItemsTableTableManager(
      $_db,
      $_db.shopItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InventoryTableFilterComposer
    extends Composer<_$AppDatabase, $InventoryTable> {
  $$InventoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get acquiredAt => $composableBuilder(
    column: $table.acquiredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get equipped => $composableBuilder(
    column: $table.equipped,
    builder: (column) => ColumnFilters(column),
  );

  $$ShopItemsTableFilterComposer get itemId {
    final $$ShopItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.shopItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopItemsTableFilterComposer(
            $db: $db,
            $table: $db.shopItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryTableOrderingComposer
    extends Composer<_$AppDatabase, $InventoryTable> {
  $$InventoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get acquiredAt => $composableBuilder(
    column: $table.acquiredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get equipped => $composableBuilder(
    column: $table.equipped,
    builder: (column) => ColumnOrderings(column),
  );

  $$ShopItemsTableOrderingComposer get itemId {
    final $$ShopItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.shopItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopItemsTableOrderingComposer(
            $db: $db,
            $table: $db.shopItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $InventoryTable> {
  $$InventoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get acquiredAt => $composableBuilder(
    column: $table.acquiredAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get equipped =>
      $composableBuilder(column: $table.equipped, builder: (column) => column);

  $$ShopItemsTableAnnotationComposer get itemId {
    final $$ShopItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.shopItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.shopItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InventoryTable,
          InventoryRow,
          $$InventoryTableFilterComposer,
          $$InventoryTableOrderingComposer,
          $$InventoryTableAnnotationComposer,
          $$InventoryTableCreateCompanionBuilder,
          $$InventoryTableUpdateCompanionBuilder,
          (InventoryRow, $$InventoryTableReferences),
          InventoryRow,
          PrefetchHooks Function({bool itemId})
        > {
  $$InventoryTableTableManager(_$AppDatabase db, $InventoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InventoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InventoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InventoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> itemId = const Value.absent(),
                Value<int> acquiredAt = const Value.absent(),
                Value<bool> equipped = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InventoryCompanion(
                itemId: itemId,
                acquiredAt: acquiredAt,
                equipped: equipped,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String itemId,
                required int acquiredAt,
                Value<bool> equipped = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InventoryCompanion.insert(
                itemId: itemId,
                acquiredAt: acquiredAt,
                equipped: equipped,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InventoryTable, InventoryRow>(table),
                  $$InventoryTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({itemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (itemId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.itemId,
                        referencedTable: $$InventoryTableReferences
                            ._itemIdTable(db),
                        referencedColumn: $$InventoryTableReferences
                            ._itemIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$InventoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InventoryTable,
      InventoryRow,
      $$InventoryTableFilterComposer,
      $$InventoryTableOrderingComposer,
      $$InventoryTableAnnotationComposer,
      $$InventoryTableCreateCompanionBuilder,
      $$InventoryTableUpdateCompanionBuilder,
      (InventoryRow, $$InventoryTableReferences),
      InventoryRow,
      PrefetchHooks Function({bool itemId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$LibraryShowsTableTableManager get libraryShows =>
      $$LibraryShowsTableTableManager(_db, _db.libraryShows);
  $$LibraryEpisodesTableTableManager get libraryEpisodes =>
      $$LibraryEpisodesTableTableManager(_db, _db.libraryEpisodes);
  $$SubtitleTracksTableTableManager get subtitleTracks =>
      $$SubtitleTracksTableTableManager(_db, _db.subtitleTracks);
  $$SubtitleLinesTableTableManager get subtitleLines =>
      $$SubtitleLinesTableTableManager(_db, _db.subtitleLines);
  $$DictionarySourcesTableTableManager get dictionarySources =>
      $$DictionarySourcesTableTableManager(_db, _db.dictionarySources);
  $$DictTermsTableTableManager get dictTerms =>
      $$DictTermsTableTableManager(_db, _db.dictTerms);
  $$DictKanjiTableTableManager get dictKanji =>
      $$DictKanjiTableTableManager(_db, _db.dictKanji);
  $$KnownWordsTableTableManager get knownWords =>
      $$KnownWordsTableTableManager(_db, _db.knownWords);
  $$DeckOptionsTableTableManager get deckOptions =>
      $$DeckOptionsTableTableManager(_db, _db.deckOptions);
  $$DecksTableTableManager get decks =>
      $$DecksTableTableManager(_db, _db.decks);
  $$TagsTableTableManager get tags => $$TagsTableTableManager(_db, _db.tags);
  $$NotesTableTableManager get notes =>
      $$NotesTableTableManager(_db, _db.notes);
  $$NoteTagsTableTableManager get noteTags =>
      $$NoteTagsTableTableManager(_db, _db.noteTags);
  $$CardsTableTableManager get cards =>
      $$CardsTableTableManager(_db, _db.cards);
  $$ReviewsTableTableManager get reviews =>
      $$ReviewsTableTableManager(_db, _db.reviews);
  $$MediaAssetsTableTableManager get mediaAssets =>
      $$MediaAssetsTableTableManager(_db, _db.mediaAssets);
  $$NoteMediaTableTableManager get noteMedia =>
      $$NoteMediaTableTableManager(_db, _db.noteMedia);
  $$MediaJobsTableTableManager get mediaJobs =>
      $$MediaJobsTableTableManager(_db, _db.mediaJobs);
  $$SavedFiltersTableTableManager get savedFilters =>
      $$SavedFiltersTableTableManager(_db, _db.savedFilters);
  $$AiProfilesTableTableManager get aiProfiles =>
      $$AiProfilesTableTableManager(_db, _db.aiProfiles);
  $$AiThreadsTableTableManager get aiThreads =>
      $$AiThreadsTableTableManager(_db, _db.aiThreads);
  $$AiMessagesTableTableManager get aiMessages =>
      $$AiMessagesTableTableManager(_db, _db.aiMessages);
  $$AiCacheTableTableManager get aiCache =>
      $$AiCacheTableTableManager(_db, _db.aiCache);
  $$WordNotesTableTableManager get wordNotes =>
      $$WordNotesTableTableManager(_db, _db.wordNotes);
  $$AchievementsTableTableManager get achievements =>
      $$AchievementsTableTableManager(_db, _db.achievements);
  $$UserAchievementsTableTableManager get userAchievements =>
      $$UserAchievementsTableTableManager(_db, _db.userAchievements);
  $$CoinLedgerTableTableManager get coinLedger =>
      $$CoinLedgerTableTableManager(_db, _db.coinLedger);
  $$ShopItemsTableTableManager get shopItems =>
      $$ShopItemsTableTableManager(_db, _db.shopItems);
  $$InventoryTableTableManager get inventory =>
      $$InventoryTableTableManager(_db, _db.inventory);
}

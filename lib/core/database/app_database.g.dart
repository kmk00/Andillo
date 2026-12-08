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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    showId,
    number,
    title,
    videoPath,
    videoHash,
    durationMs,
    lastPositionMs,
    watchedMs,
    finished,
    addedAt,
    updatedAt,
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
  final int? durationMs;
  final int lastPositionMs;
  final int watchedMs;
  final bool finished;
  final int addedAt;
  final int updatedAt;
  const LibraryEpisodeRow({
    required this.id,
    required this.showId,
    this.number,
    this.title,
    required this.videoPath,
    this.videoHash,
    this.durationMs,
    required this.lastPositionMs,
    required this.watchedMs,
    required this.finished,
    required this.addedAt,
    required this.updatedAt,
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
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    map['last_position_ms'] = Variable<int>(lastPositionMs);
    map['watched_ms'] = Variable<int>(watchedMs);
    map['finished'] = Variable<bool>(finished);
    map['added_at'] = Variable<int>(addedAt);
    map['updated_at'] = Variable<int>(updatedAt);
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
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      lastPositionMs: Value(lastPositionMs),
      watchedMs: Value(watchedMs),
      finished: Value(finished),
      addedAt: Value(addedAt),
      updatedAt: Value(updatedAt),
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
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      lastPositionMs: serializer.fromJson<int>(json['lastPositionMs']),
      watchedMs: serializer.fromJson<int>(json['watchedMs']),
      finished: serializer.fromJson<bool>(json['finished']),
      addedAt: serializer.fromJson<int>(json['addedAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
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
      'durationMs': serializer.toJson<int?>(durationMs),
      'lastPositionMs': serializer.toJson<int>(lastPositionMs),
      'watchedMs': serializer.toJson<int>(watchedMs),
      'finished': serializer.toJson<bool>(finished),
      'addedAt': serializer.toJson<int>(addedAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  LibraryEpisodeRow copyWith({
    String? id,
    String? showId,
    Value<double?> number = const Value.absent(),
    Value<String?> title = const Value.absent(),
    String? videoPath,
    Value<String?> videoHash = const Value.absent(),
    Value<int?> durationMs = const Value.absent(),
    int? lastPositionMs,
    int? watchedMs,
    bool? finished,
    int? addedAt,
    int? updatedAt,
  }) => LibraryEpisodeRow(
    id: id ?? this.id,
    showId: showId ?? this.showId,
    number: number.present ? number.value : this.number,
    title: title.present ? title.value : this.title,
    videoPath: videoPath ?? this.videoPath,
    videoHash: videoHash.present ? videoHash.value : this.videoHash,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    lastPositionMs: lastPositionMs ?? this.lastPositionMs,
    watchedMs: watchedMs ?? this.watchedMs,
    finished: finished ?? this.finished,
    addedAt: addedAt ?? this.addedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LibraryEpisodeRow copyWithCompanion(LibraryEpisodesCompanion data) {
    return LibraryEpisodeRow(
      id: data.id.present ? data.id.value : this.id,
      showId: data.showId.present ? data.showId.value : this.showId,
      number: data.number.present ? data.number.value : this.number,
      title: data.title.present ? data.title.value : this.title,
      videoPath: data.videoPath.present ? data.videoPath.value : this.videoPath,
      videoHash: data.videoHash.present ? data.videoHash.value : this.videoHash,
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
          ..write('durationMs: $durationMs, ')
          ..write('lastPositionMs: $lastPositionMs, ')
          ..write('watchedMs: $watchedMs, ')
          ..write('finished: $finished, ')
          ..write('addedAt: $addedAt, ')
          ..write('updatedAt: $updatedAt')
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
    durationMs,
    lastPositionMs,
    watchedMs,
    finished,
    addedAt,
    updatedAt,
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
          other.durationMs == this.durationMs &&
          other.lastPositionMs == this.lastPositionMs &&
          other.watchedMs == this.watchedMs &&
          other.finished == this.finished &&
          other.addedAt == this.addedAt &&
          other.updatedAt == this.updatedAt);
}

class LibraryEpisodesCompanion extends UpdateCompanion<LibraryEpisodeRow> {
  final Value<String> id;
  final Value<String> showId;
  final Value<double?> number;
  final Value<String?> title;
  final Value<String> videoPath;
  final Value<String?> videoHash;
  final Value<int?> durationMs;
  final Value<int> lastPositionMs;
  final Value<int> watchedMs;
  final Value<bool> finished;
  final Value<int> addedAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const LibraryEpisodesCompanion({
    this.id = const Value.absent(),
    this.showId = const Value.absent(),
    this.number = const Value.absent(),
    this.title = const Value.absent(),
    this.videoPath = const Value.absent(),
    this.videoHash = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.lastPositionMs = const Value.absent(),
    this.watchedMs = const Value.absent(),
    this.finished = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LibraryEpisodesCompanion.insert({
    required String id,
    required String showId,
    this.number = const Value.absent(),
    this.title = const Value.absent(),
    required String videoPath,
    this.videoHash = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.lastPositionMs = const Value.absent(),
    this.watchedMs = const Value.absent(),
    this.finished = const Value.absent(),
    required int addedAt,
    required int updatedAt,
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
    Expression<int>? durationMs,
    Expression<int>? lastPositionMs,
    Expression<int>? watchedMs,
    Expression<bool>? finished,
    Expression<int>? addedAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (showId != null) 'show_id': showId,
      if (number != null) 'number': number,
      if (title != null) 'title': title,
      if (videoPath != null) 'video_path': videoPath,
      if (videoHash != null) 'video_hash': videoHash,
      if (durationMs != null) 'duration_ms': durationMs,
      if (lastPositionMs != null) 'last_position_ms': lastPositionMs,
      if (watchedMs != null) 'watched_ms': watchedMs,
      if (finished != null) 'finished': finished,
      if (addedAt != null) 'added_at': addedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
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
    Value<int?>? durationMs,
    Value<int>? lastPositionMs,
    Value<int>? watchedMs,
    Value<bool>? finished,
    Value<int>? addedAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return LibraryEpisodesCompanion(
      id: id ?? this.id,
      showId: showId ?? this.showId,
      number: number ?? this.number,
      title: title ?? this.title,
      videoPath: videoPath ?? this.videoPath,
      videoHash: videoHash ?? this.videoHash,
      durationMs: durationMs ?? this.durationMs,
      lastPositionMs: lastPositionMs ?? this.lastPositionMs,
      watchedMs: watchedMs ?? this.watchedMs,
      finished: finished ?? this.finished,
      addedAt: addedAt ?? this.addedAt,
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
          ..write('durationMs: $durationMs, ')
          ..write('lastPositionMs: $lastPositionMs, ')
          ..write('watchedMs: $watchedMs, ')
          ..write('finished: $finished, ')
          ..write('addedAt: $addedAt, ')
          ..write('updatedAt: $updatedAt, ')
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
    idxLibraryShowsAnilist,
    idxLibraryEpisodesShow,
    idxLibraryEpisodesShowNumber,
    idxSubtitleTracksEpisode,
    idxSubtitleLinesTrackStart,
    idxSubtitleLinesTrackLine,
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
          PrefetchHooks Function({bool libraryEpisodesRefs})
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
          prefetchHooksCallback: ({libraryEpisodesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (libraryEpisodesRefs) db.libraryEpisodes,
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
      PrefetchHooks Function({bool libraryEpisodesRefs})
    >;
typedef $$LibraryEpisodesTableCreateCompanionBuilder =
    LibraryEpisodesCompanion Function({
      required String id,
      required String showId,
      Value<double?> number,
      Value<String?> title,
      required String videoPath,
      Value<String?> videoHash,
      Value<int?> durationMs,
      Value<int> lastPositionMs,
      Value<int> watchedMs,
      Value<bool> finished,
      required int addedAt,
      required int updatedAt,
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
      Value<int?> durationMs,
      Value<int> lastPositionMs,
      Value<int> watchedMs,
      Value<bool> finished,
      Value<int> addedAt,
      Value<int> updatedAt,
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
          PrefetchHooks Function({bool showId, bool subtitleTracksRefs})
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
                Value<int?> durationMs = const Value.absent(),
                Value<int> lastPositionMs = const Value.absent(),
                Value<int> watchedMs = const Value.absent(),
                Value<bool> finished = const Value.absent(),
                Value<int> addedAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LibraryEpisodesCompanion(
                id: id,
                showId: showId,
                number: number,
                title: title,
                videoPath: videoPath,
                videoHash: videoHash,
                durationMs: durationMs,
                lastPositionMs: lastPositionMs,
                watchedMs: watchedMs,
                finished: finished,
                addedAt: addedAt,
                updatedAt: updatedAt,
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
                Value<int?> durationMs = const Value.absent(),
                Value<int> lastPositionMs = const Value.absent(),
                Value<int> watchedMs = const Value.absent(),
                Value<bool> finished = const Value.absent(),
                required int addedAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => LibraryEpisodesCompanion.insert(
                id: id,
                showId: showId,
                number: number,
                title: title,
                videoPath: videoPath,
                videoHash: videoHash,
                durationMs: durationMs,
                lastPositionMs: lastPositionMs,
                watchedMs: watchedMs,
                finished: finished,
                addedAt: addedAt,
                updatedAt: updatedAt,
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
              ({showId = false, subtitleTracksRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (subtitleTracksRefs) db.subtitleTracks,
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
      PrefetchHooks Function({bool showId, bool subtitleTracksRefs})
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
          PrefetchHooks Function({bool trackId})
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
          prefetchHooksCallback: ({trackId = false}) {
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
                return [];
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
      PrefetchHooks Function({bool trackId})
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
}

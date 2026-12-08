import 'dart:convert';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/secret_store.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/ai/domain/ai_models.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final Provider<AiProfileRepository> aiProfileRepositoryProvider =
    Provider<AiProfileRepository>(
      (ref) => AiProfileRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(secretStoreProvider),
        ref.watch(settingsRepositoryProvider),
      ),
    );

const _activeProfileKey = 'ai.activeProfileId';

class AiProfileRepository {
  AiProfileRepository(this._db, this._secrets, this._settings, {Uuid? uuid})
    : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final SecretStore _secrets;
  final SettingsRepository _settings;
  final Uuid _uuid;

  Future<List<AiProfile>> list() async {
    final rows = await (_db.select(
      _db.aiProfiles,
    )..orderBy([(table) => OrderingTerm.asc(table.createdAt)])).get();
    return rows.map(_fromRow).toList(growable: false);
  }

  Future<AiProfile?> get(String id) async {
    final row = await (_db.select(
      _db.aiProfiles,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
    return row == null ? null : _fromRow(row);
  }

  Future<AiProfile?> activeProfile() async {
    final activeId = await _settings.getString(_activeProfileKey);
    if (activeId != null) {
      final profile = await get(activeId);
      if (profile != null && profile.enabled) {
        return profile;
      }
    }
    final profiles = await list();
    final enabled = profiles.where((profile) => profile.enabled).toList();
    return enabled.isEmpty ? null : enabled.first;
  }

  Future<void> setActive(String id) =>
      _settings.setString(_activeProfileKey, id);

  Future<AiProfile> save({
    required String name,
    required AiProvider provider,
    required String baseUrl,
    required String model,
    String? id,
    Map<String, dynamic> params = const {},
    bool enabled = true,
  }) async {
    final cleanName = name.trim();
    final cleanBase = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final cleanModel = model.trim();
    if (cleanName.isEmpty || cleanBase.isEmpty || cleanModel.isEmpty) {
      throw ArgumentError('AI profile name, base URL and model are required');
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    final profileId = id ?? _uuid.v4();
    final existing = id == null ? null : await get(id);
    final keyRef = existing?.keyRef ?? 'ai.profile.$profileId';
    if (existing == null) {
      await _db
          .into(_db.aiProfiles)
          .insert(
            AiProfilesCompanion.insert(
              id: profileId,
              name: cleanName,
              provider: provider.value,
              baseUrl: cleanBase,
              model: cleanModel,
              keyRef: Value(keyRef),
              paramsJson: Value(jsonEncode(params)),
              enabled: Value(enabled),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await setActive(profileId);
    } else {
      await (_db.update(
        _db.aiProfiles,
      )..where((table) => table.id.equals(profileId))).write(
        AiProfilesCompanion(
          name: Value(cleanName),
          provider: Value(provider.value),
          baseUrl: Value(cleanBase),
          model: Value(cleanModel),
          paramsJson: Value(jsonEncode(params)),
          enabled: Value(enabled),
          updatedAt: Value(now),
        ),
      );
    }
    return (await get(profileId))!;
  }

  Future<void> delete(String id) async {
    final profile = await get(id);
    await (_db.delete(
      _db.aiProfiles,
    )..where((table) => table.id.equals(id))).go();
    if (profile?.keyRef != null) {
      await _secrets.delete(profile!.keyRef!);
    }
    final active = await _settings.getString(_activeProfileKey);
    if (active == id) {
      await _settings.remove(_activeProfileKey);
    }
  }

  Future<String?> readKey(AiProfile profile) {
    final keyRef = profile.keyRef;
    return keyRef == null ? Future.value() : _secrets.read(keyRef);
  }

  Future<bool> hasKey(AiProfile profile) async {
    final key = await readKey(profile);
    return key != null && key.isNotEmpty;
  }

  Future<void> saveKey(AiProfile profile, String key) async {
    final keyRef = profile.keyRef ?? 'ai.profile.${profile.id}';
    final clean = key.trim();
    if (clean.isEmpty) {
      await _secrets.delete(keyRef);
      return;
    }
    await _secrets.write(keyRef, clean);
  }

  AiProfile _fromRow(AiProfileRow row) {
    return AiProfile(
      id: row.id,
      name: row.name,
      provider: AiProvider.fromValue(row.provider),
      baseUrl: row.baseUrl,
      model: row.model,
      keyRef: row.keyRef,
      params: parseAiParams(row.paramsJson),
      enabled: row.enabled,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt),
    );
  }
}

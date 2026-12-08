import 'dart:convert';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/ai/domain/ai_models.dart';
import 'package:andillo/features/ai/domain/prompt_builder.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final Provider<AiConversationRepository> aiConversationRepositoryProvider =
    Provider<AiConversationRepository>(
      (ref) => AiConversationRepository(ref.watch(appDatabaseProvider)),
    );

class AiConversationRepository {
  AiConversationRepository(this._db, {Uuid? uuid})
    : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  Future<String> ensureThread({
    required AiAction action,
    String? episodeId,
    int? lineId,
    String? title,
  }) async {
    final rows =
        await (_db.select(_db.aiThreads)..where((table) {
              var query = table.action.equals(action.value);
              if (lineId == null) {
                query = query & table.lineId.isNull();
              } else {
                query = query & table.lineId.equals(lineId);
              }
              if (episodeId == null) {
                query = query & table.episodeId.isNull();
              } else {
                query = query & table.episodeId.equals(episodeId);
              }
              return query;
            }))
            .get();
    if (rows.isNotEmpty) {
      return rows.first.id;
    }
    final id = _uuid.v4();
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db
        .into(_db.aiThreads)
        .insert(
          AiThreadsCompanion.insert(
            id: id,
            episodeId: Value(episodeId),
            lineId: Value(lineId),
            action: Value(action.value),
            title: Value(title),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return id;
  }

  Future<List<AiMessage>> messages(String threadId) async {
    final rows =
        await (_db.select(_db.aiMessages)
              ..where((table) => table.threadId.equals(threadId))
              ..orderBy([(table) => OrderingTerm.asc(table.createdAt)]))
            .get();
    return rows
        .map((row) => AiMessage(role: row.role, content: row.content))
        .toList(growable: false);
  }

  Future<void> append({
    required String threadId,
    required String role,
    required String content,
    String? model,
    Map<String, dynamic>? usage,
  }) async {
    await _db
        .into(_db.aiMessages)
        .insert(
          AiMessagesCompanion.insert(
            id: _uuid.v4(),
            threadId: threadId,
            role: role,
            content: content,
            model: Value(model),
            usageJson: Value(usage == null ? null : jsonEncode(usage)),
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );
    await (_db.update(
      _db.aiThreads,
    )..where((table) => table.id.equals(threadId))).write(
      AiThreadsCompanion(
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  String cacheKey({
    required AiProfile profile,
    required AiAction action,
    required AiContext context,
  }) {
    final payload = jsonEncode({
      'provider': profile.provider.value,
      'model': profile.model,
      'baseUrl': profile.baseUrl,
      'action': action.value,
      'locale': context.locale,
      'context': context.toJson(),
      'promptVersion': aiPromptVersion,
    });
    return sha256.convert(utf8.encode(payload)).toString();
  }

  Future<String?> getCached(String key, {DateTime? now}) async {
    final row = await (_db.select(
      _db.aiCache,
    )..where((table) => table.cacheKey.equals(key))).getSingleOrNull();
    if (row == null) {
      return null;
    }
    final current = (now ?? DateTime.now()).millisecondsSinceEpoch;
    if (row.expiresAt != null && row.expiresAt! < current) {
      await (_db.delete(
        _db.aiCache,
      )..where((table) => table.cacheKey.equals(key))).go();
      return null;
    }
    return row.response;
  }

  Future<void> putCached(
    String key,
    String response, {
    Duration ttl = const Duration(days: 30),
  }) async {
    final now = DateTime.now();
    await _db
        .into(_db.aiCache)
        .insertOnConflictUpdate(
          AiCacheCompanion.insert(
            cacheKey: key,
            response: response,
            createdAt: now.millisecondsSinceEpoch,
            expiresAt: Value(now.add(ttl).millisecondsSinceEpoch),
          ),
        );
  }

  Future<void> clearCache() async {
    await _db.delete(_db.aiCache).go();
  }

  Future<void> clearHistory() async {
    await _db.delete(_db.aiMessages).go();
    await _db.delete(_db.aiThreads).go();
  }
}

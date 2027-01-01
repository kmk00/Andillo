import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/dictionary/models.dart';
import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

class DictionaryImportCancelled implements Exception {
  const DictionaryImportCancelled();
}

class YomitanImporter {
  YomitanImporter(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  Future<DictionarySource> importZip(
    File file, {
    bool replaceExisting = true,
    void Function(double progress, String message)? onProgress,
    bool Function()? isCancelled,
  }) async {
    if (!file.existsSync()) {
      throw FileSystemException('Dictionary ZIP not found', file.path);
    }

    final bytes = await file.readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);
    final indexFile = _entry(archive, 'index.json');
    final index = jsonDecode(
      utf8.decode(indexFile.content as List<int>),
    ) as Map<String, dynamic>;

    final format = index['format'];
    if (format != 3) {
      throw FormatException('Unsupported Yomitan format: $format');
    }
    final title = index['title'];
    if (title is! String || title.trim().isEmpty) {
      throw const FormatException('Dictionary title is missing');
    }

    final termBanks = _banks(archive, 'term_bank');
    final kanjiBanks = _banks(archive, 'kanji_bank');
    final metaBanks = _banks(archive, 'meta_bank');
    if (termBanks.isEmpty && kanjiBanks.isEmpty) {
      throw const FormatException('No term or kanji banks found');
    }

    final now = DateTime.now();
    final sourceId = _uuid.v4();
    final revision = index['revision'];
    final meta = <String, dynamic>{
      'attribution': index['attribution'],
      'description': index['description'],
      'frequencyMode': index['frequencyMode'],
      'tagMeta': index['tagMeta'],
      'author': index['author'],
      'url': index['url'],
    };

    var termCount = 0;
    var kanjiCount = 0;
    final totalSteps = termBanks.length + kanjiBanks.length + metaBanks.length;
    var completed = 0;

    void report(String message) {
      onProgress?.call(totalSteps == 0 ? 1 : completed / totalSteps, message);
    }

    await _db.transaction(() async {
      if (replaceExisting) {
        await (_db.delete(
          _db.dictionarySources,
        )..where((table) => table.name.equals(title))).go();
      }

      final allSources = await _db.select(_db.dictionarySources).get();
      final priority = allSources.isEmpty
          ? 0
          : allSources
                    .map((row) => row.priority)
                    .reduce((a, b) => a > b ? a : b) +
                1;

      await _db
          .into(_db.dictionarySources)
          .insert(
            DictionarySourcesCompanion.insert(
              id: sourceId,
              name: title,
              formatVersion: format as int,
              revision: Value(revision is String ? revision : null),
              priority: Value(priority),
              enabled: const Value(true),
              importedAt: now.millisecondsSinceEpoch,
              metaJson: Value(jsonEncode(meta)),
            ),
          );

      for (final bank in termBanks) {
        _checkCancelled(isCancelled);
        final terms = _decodeList(bank);
        final companions = <DictTermsCompanion>[];
        for (final term in terms) {
          if (term is! List || term.length < 6) {
            continue;
          }
          final expression = term[0];
          final reading = term[1];
          if (expression is! String || expression.isEmpty) {
            continue;
          }
          companions.add(
            DictTermsCompanion.insert(
              sourceId: sourceId,
              expression: expression,
              reading: Value(reading is String ? reading : null),
              definitionTags: Value(_csv(term[2])),
              rules: Value(_csv(term[3])),
              score: Value(term[4] is int ? term[4] as int : 0),
              glossaryJson: jsonEncode(term[5]),
              sequence: Value(
                term.length > 6 && term[6] is int ? term[6] as int : null,
              ),
              termTags: Value(term.length > 7 ? _csv(term[7]) : null),
            ),
          );
        }
        for (var index = 0; index < companions.length; index += 750) {
          final end = (index + 750).clamp(0, companions.length);
          await _db.batch((batch) {
            batch.insertAll(_db.dictTerms, companions.sublist(index, end));
          });
        }
        termCount += companions.length;
        completed++;
        report('Terms: $termCount');
      }

      for (final bank in kanjiBanks) {
        _checkCancelled(isCancelled);
        final kanji = _decodeList(bank);
        final companions = <DictKanjiCompanion>[];
        for (final entry in kanji) {
          if (entry is! List || entry.length < 5 || entry[0] is! String) {
            continue;
          }
          companions.add(
            DictKanjiCompanion.insert(
              sourceId: sourceId,
              character: entry[0] as String,
              onyomiJson: Value(jsonEncode(_split(entry[1]))),
              kunyomiJson: Value(jsonEncode(_split(entry[2]))),
              tags: Value(_csv(entry[3])),
              meaningsJson: Value(jsonEncode(_split(entry[4]))),
              statsJson: Value(entry.length > 5 ? jsonEncode(entry[5]) : null),
            ),
          );
        }
        if (companions.isNotEmpty) {
          await _db.batch((batch) {
            batch.insertAll(
              _db.dictKanji,
              companions,
              mode: InsertMode.insertOrIgnore,
            );
          });
        }
        kanjiCount += companions.length;
        completed++;
        report('Kanji: $kanjiCount');
      }

      for (final bank in metaBanks) {
        _checkCancelled(isCancelled);
        final decoded = jsonDecode(utf8.decode(bank.content as List<int>));
        if (decoded is Map) {
          for (final entry in decoded.entries) {
            final expression = entry.key.toString().split('|').first;
            final items = entry.value;
            if (items is! List) {
              continue;
            }
            String? frequency;
            String? pitch;
            for (final item in items) {
              if (item is! Map) {
                continue;
              }
              final mode = item['mode'];
              final data = item['data'];
              if (mode == 'freq' && data != null) {
                frequency = jsonEncode(data);
              } else if (mode == 'pitch' && data != null) {
                pitch = jsonEncode(data);
              }
            }
            if (frequency == null && pitch == null) {
              continue;
            }
            await (_db.update(_db.dictTerms)..where(
                  (table) =>
                      table.sourceId.equals(sourceId) &
                      table.expression.equals(expression),
                ))
                .write(
                  DictTermsCompanion(
                    frequencyJson: Value(frequency),
                    pitchJson: Value(pitch),
                  ),
                );
          }
        }
        completed++;
        report('Metadata');
      }

      await (_db.update(
        _db.dictionarySources,
      )..where((table) => table.id.equals(sourceId))).write(
        DictionarySourcesCompanion(
          termCount: Value(termCount),
          kanjiCount: Value(kanjiCount),
        ),
      );
    });

    return DictionarySource(
      id: sourceId,
      name: title,
      formatVersion: format as int,
      revision: revision is String ? revision : null,
      priority: 0,
      enabled: true,
      termCount: termCount,
      kanjiCount: kanjiCount,
      importedAt: now,
      attribution: index['attribution'] is String
          ? index['attribution'] as String
          : null,
      description: index['description'] is String
          ? index['description'] as String
          : null,
      frequencyMode: index['frequencyMode'] is String
          ? index['frequencyMode'] as String
          : null,
      metadata: meta,
    );
  }

  /// Imports a dictionary in a background isolate with its own database
  /// connection. Only available when the app uses a file-backed database.
  static Future<DictionarySource> importInBackground({
    required String databasePath,
    required String zipPath,
    bool replaceExisting = true,
    void Function(double progress, String message)? onProgress,
    bool Function()? isCancelled,
  }) async {
    final progressPort = ReceivePort();
    final completer = Completer<DictionarySource>();
    Isolate? isolate;
    Timer? poll;
    SendPort? cancelPort;
    var cancelSent = false;

    Future<void> finish() async {
      poll?.cancel();
      progressPort.close();
      isolate?.kill(priority: Isolate.immediate);
    }

    progressPort.listen((message) {
      if (completer.isCompleted || message is! Map) {
        return;
      }
      final type = message['type'];
      if (type == 'ready') {
        final port = message['cancelPort'];
        if (port is SendPort) {
          cancelPort = port;
        }
        return;
      }
      if (type == 'progress') {
        final progress = message['progress'];
        final text = message['message'];
        onProgress?.call(
          progress is num ? progress.toDouble() : 0,
          text is String ? text : '',
        );
        return;
      }
      if (type == 'done') {
        final source = message['source'];
        if (source is Map) {
          completer.complete(_sourceFromMap(source));
        } else {
          completer.completeError(
            const FormatException('Dictionary import returned no source'),
          );
        }
        return;
      }
      if (type == 'cancelled') {
        completer.completeError(const DictionaryImportCancelled());
        return;
      }
      completer.completeError(
        StateError('${message['message'] ?? 'Dictionary import failed'}'),
      );
    });

    isolate = await Isolate.spawn(
      _importWorker,
      _ImportRequest(
        databasePath: databasePath,
        zipPath: zipPath,
        replaceExisting: replaceExisting,
        progressPort: progressPort.sendPort,
      ),
    );

    poll = Timer.periodic(const Duration(milliseconds: 150), (_) {
      if (cancelSent || completer.isCompleted) {
        return;
      }
      final port = cancelPort;
      if (port != null && (isCancelled?.call() ?? false)) {
        cancelSent = true;
        port.send(null);
      }
    });

    try {
      return await completer.future;
    } finally {
      await finish();
    }
  }

  static Future<void> _importWorker(_ImportRequest request) async {
    var cancelled = false;
    final cancelPort = ReceivePort();
    final subscription = cancelPort.listen((_) => cancelled = true);
    request.progressPort.send({
      'type': 'ready',
      'cancelPort': cancelPort.sendPort,
    });
    final db = AppDatabase.open(request.databasePath);
    Map<String, Object?> message;
    try {
      final source = await YomitanImporter(db).importZip(
        File(request.zipPath),
        replaceExisting: request.replaceExisting,
        onProgress: (progress, text) {
          request.progressPort.send({
            'type': 'progress',
            'progress': progress,
            'message': text,
          });
        },
        isCancelled: () => cancelled,
      );
      message = {'type': 'done', 'source': _sourceToMap(source)};
    } on DictionaryImportCancelled {
      message = {'type': 'cancelled'};
    } on Object catch (error) {
      message = {'type': 'error', 'message': '$error'};
    } finally {
      await db.close();
      await subscription.cancel();
      cancelPort.close();
    }
    request.progressPort.send(message);
  }

  static Map<String, Object?> _sourceToMap(DictionarySource source) {
    return {
      'id': source.id,
      'name': source.name,
      'formatVersion': source.formatVersion,
      'revision': source.revision,
      'priority': source.priority,
      'enabled': source.enabled,
      'termCount': source.termCount,
      'kanjiCount': source.kanjiCount,
      'importedAt': source.importedAt.millisecondsSinceEpoch,
      'attribution': source.attribution,
      'description': source.description,
      'frequencyMode': source.frequencyMode,
    };
  }

  static DictionarySource _sourceFromMap(Map<dynamic, dynamic> map) {
    return DictionarySource(
      id: '${map['id']}',
      name: '${map['name']}',
      formatVersion: map['formatVersion'] is int
          ? map['formatVersion'] as int
          : 0,
      revision: map['revision'] as String?,
      priority: map['priority'] is int ? map['priority'] as int : 0,
      enabled: map['enabled'] as bool? ?? true,
      termCount: map['termCount'] is int ? map['termCount'] as int : 0,
      kanjiCount: map['kanjiCount'] is int ? map['kanjiCount'] as int : 0,
      importedAt: DateTime.fromMillisecondsSinceEpoch(
        map['importedAt'] is int ? map['importedAt'] as int : 0,
      ),
      attribution: map['attribution'] as String?,
      description: map['description'] as String?,
      frequencyMode: map['frequencyMode'] as String?,
    );
  }

  static ArchiveFile _entry(Archive archive, String name) {
    for (final file in archive.files) {
      if (file.name == name) {
        return file;
      }
    }
    throw FormatException('Missing dictionary file: $name');
  }

  static List<ArchiveFile> _banks(Archive archive, String prefix) {
    final pattern = RegExp('^${prefix}_(\\d+)\\.json\$');
    final files =
        archive.files
            .where((file) => pattern.hasMatch(file.name))
            .toList(growable: false)
          ..sort((a, b) {
            final aIndex = int.parse(pattern.firstMatch(a.name)!.group(1)!);
            final bIndex = int.parse(pattern.firstMatch(b.name)!.group(1)!);
            return aIndex.compareTo(bIndex);
          });
    return files;
  }

  static List<dynamic> _decodeList(ArchiveFile file) {
    final decoded = jsonDecode(utf8.decode(file.content as List<int>));
    if (decoded is! List) {
      throw FormatException('Expected JSON array in ${file.name}');
    }
    return decoded;
  }

  static String? _csv(Object? value) {
    if (value is String) {
      return value.isEmpty ? null : value;
    }
    if (value is List) {
      final joined = value.whereType<String>().join(',');
      return joined.isEmpty ? null : joined;
    }
    return null;
  }

  static List<String> _split(Object? value) {
    if (value is String) {
      return value
          .split(',')
          .map((part) => part.trim())
          .where((part) => part.isNotEmpty)
          .toList(growable: false);
    }
    if (value is List) {
      return value.whereType<String>().toList(growable: false);
    }
    return const [];
  }

  static void _checkCancelled(bool Function()? isCancelled) {
    if (isCancelled?.call() ?? false) {
      throw const DictionaryImportCancelled();
    }
  }
}

class _ImportRequest {
  const _ImportRequest({
    required this.databasePath,
    required this.zipPath,
    required this.replaceExisting,
    required this.progressPort,
  });

  final String databasePath;
  final String zipPath;
  final bool replaceExisting;
  final SendPort progressPort;
}

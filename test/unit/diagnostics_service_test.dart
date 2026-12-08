import 'dart:convert';
import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/features/settings/data/diagnostics_service.dart';
import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('checks database integrity', () async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final report = await DiagnosticsService(database, null).checkIntegrity();
    expect(report.ok, isTrue);
    expect(report.integrity, ['ok']);
    expect(report.foreignKeys, isEmpty);
    expect(report.summary, contains('passed'));
  });

  test(
    'exports an opt-in diagnostic bundle without database contents',
    () async {
      final database = AppDatabase.memory();
      final directory = await Directory.systemTemp.createTemp('andillo-diag-');
      addTearDown(() async {
        await database.close();
        if (directory.existsSync()) {
          await directory.delete(recursive: true);
        }
      });
      final databaseFile = File('${directory.path}/andillo.sqlite');
      final logs = Directory('${directory.path}/logs')
        ..createSync(recursive: true);
      File('${logs.path}/andillo.log').writeAsStringSync('hello log\n');

      final service = DiagnosticsService(database, databaseFile);
      final output = File('${directory.path}/diagnostics.zip');
      await service.exportBundle(output);
      expect(output.existsSync(), isTrue);

      final archive = ZipDecoder().decodeBytes(await output.readAsBytes());
      expect(archive.find('manifest.json'), isNotNull);
      expect(archive.find('diagnostics.txt'), isNotNull);
      expect(archive.find('integrity.txt'), isNotNull);
      expect(archive.find('logs/andillo.log'), isNotNull);
      expect(archive.find('andillo.sqlite'), isNull);
      expect(archive.find('collection.anki2'), isNull);

      final manifest = jsonDecode(
        utf8.decode(archive.find('manifest.json')!.content),
      ) as Map<String, dynamic>;
      expect(manifest['schemaVersion'], database.schemaVersion);
      expect(manifest['privacy'], contains('No database'));
    },
  );
}

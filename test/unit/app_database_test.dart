import 'package:andillo/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('creates P0 and P1 tables', () async {
    final database = AppDatabase.memory();
    addTearDown(database.close);

    final rows = await database.customSelect('''
SELECT name FROM sqlite_master
WHERE type = 'table'
  AND name IN (
    'app_settings',
    'library_shows',
    'library_episodes',
    'subtitle_tracks',
    'subtitle_lines'
  )
ORDER BY name
''').get();

    expect(database.schemaVersion, 2);
    expect(rows.map((row) => row.read<String>('name')), [
      'app_settings',
      'library_episodes',
      'library_shows',
      'subtitle_lines',
      'subtitle_tracks',
    ]);
  });
}

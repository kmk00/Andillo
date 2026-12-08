import 'package:andillo/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('creates the app_settings table', () async {
    final database = AppDatabase.memory();
    addTearDown(database.close);

    final rows = await database.customSelect('''
SELECT name FROM sqlite_master
WHERE type = 'table' AND name = 'app_settings'
''').get();

    expect(rows, hasLength(1));
    expect(database.schemaVersion, 1);
  });
}

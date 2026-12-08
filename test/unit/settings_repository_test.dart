import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late SettingsRepository settings;

  setUp(() {
    database = AppDatabase.memory();
    settings = SettingsRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('stores and reads strings', () async {
    await settings.setString('locale', 'pl');

    expect(await settings.getString('locale'), 'pl');
    expect(await settings.getString('missing'), isNull);
  });

  test('stores typed values', () async {
    await settings.setBool('enabled', value: true);
    await settings.setInt('count', value: 42);
    await settings.setDouble('retention', value: 0.9);

    expect(await settings.getBool('enabled'), isTrue);
    expect(await settings.getBool('missing'), isFalse);
    expect(await settings.getBool('missing', defaultValue: true), isTrue);
    expect(await settings.getInt('count'), 42);
    expect(await settings.getDouble('retention'), closeTo(0.9, 0.0001));
  });

  test('stores JSON objects', () async {
    await settings.setJson('subtitleStyle', {
      'fontSize': 42,
      'color': '#ffffff',
    });

    expect(await settings.getJson('subtitleStyle'), {
      'fontSize': 42,
      'color': '#ffffff',
    });
  });

  test('removes keys and returns all values', () async {
    await settings.setString('a', '1');
    await settings.setString('b', '2');

    expect(await settings.getAll(), {'a': '1', 'b': '2'});

    await settings.remove('a');
    expect(await settings.getString('a'), isNull);
    expect(await settings.getAll(), {'b': '2'});
  });

  test('persists across repository instances', () async {
    await settings.setString('locale', 'en');

    final reopened = SettingsRepository(database);
    expect(await reopened.getString('locale'), 'en');
  });
}

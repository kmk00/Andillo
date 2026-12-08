import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('EN and PL ARB files expose the same keys', () {
    final en = jsonDecode(
      File('lib/app/l10n/app_en.arb').readAsStringSync(),
    ) as Map<String, dynamic>;
    final pl = jsonDecode(
      File('lib/app/l10n/app_pl.arb').readAsStringSync(),
    ) as Map<String, dynamic>;
    final enKeys = en.keys.where((key) => !key.startsWith('@')).toSet();
    final plKeys = pl.keys.where((key) => !key.startsWith('@')).toSet();
    expect(plKeys.difference(enKeys), isEmpty);
    expect(enKeys.difference(plKeys), isEmpty);
  });

  test('all English translations have metadata', () {
    final en = jsonDecode(
      File('lib/app/l10n/app_en.arb').readAsStringSync(),
    ) as Map<String, dynamic>;
    final missing = en.keys
        .where((key) => !key.startsWith('@') && !en.containsKey('@$key'))
        .toList();
    expect(missing, isEmpty);
  });
}

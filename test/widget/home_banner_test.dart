import 'dart:io';

import 'package:andillo/app/app.dart';
import 'package:andillo/app/locale_provider.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/shared/background/banner_backdrop.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('home renders a banner from the library', (tester) async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    await SettingsRepository(database)
        .setBool('onboarding.completed', value: true);
    final banner = File('assets/images/app_icon.png').absolute;
    await LibraryRepository(database).upsertShow(
      Show(
        id: 'show-1',
        title: 'Test show',
        bannerPath: banner.path,
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          initialLocaleProvider.overrideWithValue(const Locale('en')),
        ],
        child: const AndilloApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(BannerBackdrop.backdropKey), findsOneWidget);
  });
}

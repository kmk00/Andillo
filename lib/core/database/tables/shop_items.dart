import 'package:drift/drift.dart';

/// Cosmetic shop catalogue. Everything here is mascot art, a frame or a
/// background; nothing changes study gameplay.
@DataClassName('ShopItemRow')
class ShopItems extends Table {
  TextColumn get id => text()();

  TextColumn get key => text().unique()();

  TextColumn get titleKey => text()();

  TextColumn get descriptionKey => text()();

  TextColumn get kind => text()();

  IntColumn get price => integer()();

  TextColumn get assetPath => text()();

  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  TextColumn get metadataJson => text().withDefault(const Constant('{}'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

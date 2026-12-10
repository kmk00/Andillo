import 'package:andillo/core/database/tables/shop_items.dart';
import 'package:drift/drift.dart';

/// Owned shop items. Equipping is tracked per item; only one item of each kind
/// is equipped at a time (enforced by the repository).
@DataClassName('InventoryRow')
@TableIndex(name: 'idx_inventory_equipped', columns: {#equipped})
class Inventory extends Table {
  TextColumn get itemId =>
      text().references(ShopItems, #id, onDelete: KeyAction.cascade)();

  IntColumn get acquiredAt => integer()();

  BoolColumn get equipped => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {itemId};
}

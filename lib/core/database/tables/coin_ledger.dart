import 'package:drift/drift.dart';

/// Append-only coin ledger. The wallet balance is `SUM(amount)`.
///
/// `refId` is a unique event key (for example `daily-goal:2026-01-02`) and is
/// used to make awarding idempotent. Multiple null refIds are allowed.
@DataClassName('CoinLedgerRow')
@TableIndex(name: 'idx_coin_ledger_created', columns: {#createdAt})
@TableIndex(name: 'idx_coin_ledger_ref', columns: {#refId}, unique: true)
class CoinLedger extends Table {
  TextColumn get id => text()();

  IntColumn get amount => integer()();

  TextColumn get reason => text()();

  TextColumn get refId => text().nullable()();

  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

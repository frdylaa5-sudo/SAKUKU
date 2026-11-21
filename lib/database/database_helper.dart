import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';

import '../models/transaction_model.dart';
import '../models/user_settings.dart';

part 'database_helper.g.dart';

// ======================================================
// TRANSACTIONS TABLE
// ======================================================

class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get type => text().customConstraint(
        "NOT NULL CHECK (type IN ('income', 'expense'))",
      )();

  IntColumn get amount => integer().customConstraint(
        'NOT NULL CHECK (amount > 0)',
      )();
  TextColumn get category => text()();

  TextColumn get description => text().nullable()();

  TextColumn get transactionDate => text()();

  TextColumn get createdAt => text()();

  List<Set<Column>> get indexes => [
        {transactionDate},
        {type},
      ];
}
// ======================================================
// USER SETTINGS TABLE
// ======================================================

class UserSettingsTable extends Table {
  IntColumn get id => integer().named('id').withDefault(const Constant(1))();

  TextColumn get userName => text().named('user_name')();

  IntColumn get monthlyBudget =>
      integer().named('monthly_budget').withDefault(const Constant(0))();

  TextColumn get nextAllowanceDate =>
      text().named('next_allowance_date').nullable()();

  TextColumn get themeMode =>
      text().named('theme_mode').withDefault(const Constant('light'))();

  @override
  Set<Column> get primaryKey => {id};
}

// ======================================================
// DATABASE HELPER
// ======================================================

@DriftDatabase(
  tables: [
    Transactions,
    UserSettingsTable,
  ],
)
class DatabaseHelper extends _$DatabaseHelper {
  // Singleton
  DatabaseHelper._privateConstructor()
      : super(
          driftDatabase(
            name: 'aturuang_db',
            web: DriftWebOptions(
              sqlite3Wasm: Uri.parse('sqlite3.wasm'),
              driftWorker: Uri.parse('drift_worker.js'),
            ),
          ),
        );

  @visibleForTesting
  DatabaseHelper.forTesting(super.executor);

  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  @override
  int get schemaVersion => 1;

  // ====================================================
  // INITIALIZATION
  // ====================================================

  Future<void> init() async {
    await customSelect('SELECT 1').get();
  }

  // ====================================================
  // TRANSACTION CRUD
  // ====================================================

  // INSERT
  Future<int> insertTransaction(
    TransactionModel transaction,
  ) async {
    return into(transactions).insert(
      TransactionsCompanion.insert(
        type: transaction.type,
        amount: transaction.amount,
        category: transaction.category,
        description: Value(transaction.description),
        transactionDate: transaction.transactionDate,
        createdAt: transaction.createdAt ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  // GET ALL
  Future<List<TransactionModel>> getAllTransactions() async {
    final rows = await (select(transactions)
          ..orderBy([
            (t) => OrderingTerm(
                  expression: t.transactionDate,
                  mode: OrderingMode.desc,
                ),
          ]))
        .get();

    return rows.map(_rowToModel).toList();
  }

  // GET BY ID
  Future<TransactionModel?> getTransactionById(int id) async {
    final row = await (select(transactions)..where((t) => t.id.equals(id)))
        .getSingleOrNull();

    if (row == null) return null;

    return _rowToModel(row);
  }

  // UPDATE
  Future<int> updateTransaction(
    TransactionModel transaction,
  ) async {
    if (transaction.id == null) {
      throw ArgumentError('Transaction ID tidak boleh kosong');
    }

    return (update(transactions)..where((t) => t.id.equals(transaction.id!)))
        .write(
      TransactionsCompanion(
        type: Value(transaction.type),
        amount: Value(transaction.amount),
        category: Value(transaction.category),
        description: Value(transaction.description),
        transactionDate: Value(transaction.transactionDate),
      ),
    );
  }

  // DELETE BY ID
  Future<int> deleteTransaction(int id) async {
    return (delete(transactions)..where((t) => t.id.equals(id))).go();
  }

  // DELETE ALL
  Future<int> deleteAllTransactions() async {
    return delete(transactions).go();
  }

  // ====================================================
  // TRANSACTION AGGREGATIONS
  // ====================================================

  Future<int> _getTotalByType(String type) async {
    final result = await customSelect(
      'SELECT COALESCE(SUM(amount), 0) AS total '
      'FROM transactions WHERE type = ?',
      variables: [
        Variable.withString(type),
      ],
    ).getSingle();

    return result.read<int>('total');
  }

  // TOTAL INCOME
  Future<int> getTotalIncome() async {
    return _getTotalByType('income');
  }

  // TOTAL EXPENSE
  Future<int> getTotalExpense() async {
    return _getTotalByType('expense');
  }

  // BALANCE
  Future<int> getBalance() async {
    final income = await getTotalIncome();
    final expense = await getTotalExpense();

    return income - expense;
  }

  // GET BY TYPE
  Future<List<TransactionModel>> getTransactionsByType(
    String type,
  ) async {
    if (!['income', 'expense'].contains(type)) {
      throw ArgumentError('Jenis transaksi tidak valid');
    }

    final rows = await (select(transactions)
          ..where((t) => t.type.equals(type))
          ..orderBy([
            (t) => OrderingTerm(
                  expression: t.transactionDate,
                  mode: OrderingMode.desc,
                ),
          ]))
        .get();

    return rows.map(_rowToModel).toList();
  }

  // GET BY DATE RANGE
  Future<List<TransactionModel>> getTransactionsByDateRange(
    String start,
    String end,
  ) async {
    if (start.compareTo(end) > 0) {
      throw ArgumentError('Tanggal awal melebihi tanggal akhir');
    }

    final rows = await (select(transactions)
          ..where(
            (t) => t.transactionDate.isBetweenValues(start, end),
          )
          ..orderBy([
            (t) => OrderingTerm(
                  expression: t.transactionDate,
                  mode: OrderingMode.desc,
                ),
          ]))
        .get();

    return rows.map(_rowToModel).toList();
  }

  // ====================================================
  // USER SETTINGS
  // ====================================================

  // SAVE SETTINGS
  Future<int> saveUserSettings(
    UserSettings settings,
  ) async {
    return into(userSettingsTable).insert(
      UserSettingsTableCompanion.insert(
        id: const Value(1),
        userName: settings.userName,
        monthlyBudget: Value(settings.monthlyBudget),
        nextAllowanceDate: Value(settings.nextAllowanceDate),
        themeMode: Value(settings.themeMode),
      ),
      mode: InsertMode.insertOrReplace,
    );
  }

  // GET SETTINGS
  Future<UserSettings> getUserSettings() async {
    final row = await (select(userSettingsTable)..where((u) => u.id.equals(1)))
        .getSingleOrNull();

    if (row == null) {
      final defaultSettings = UserSettings(
        id: 1,
        userName: 'User',
        monthlyBudget: 0,
        themeMode: 'light',
        nextAllowanceDate: null,
      );

      await saveUserSettings(defaultSettings);

      return defaultSettings;
    }

    return UserSettings(
      id: row.id,
      userName: row.userName,
      monthlyBudget: row.monthlyBudget,
      nextAllowanceDate: row.nextAllowanceDate,
      themeMode: row.themeMode,
    );
  }

  // ====================================================
  // MODEL CONVERTER
  // ====================================================

  TransactionModel _rowToModel(Transaction row) {
    return TransactionModel(
      id: row.id,
      type: row.type,
      amount: row.amount,
      category: row.category,
      description: row.description ?? '',
      transactionDate: row.transactionDate,
      createdAt: row.createdAt,
    );
  }
}

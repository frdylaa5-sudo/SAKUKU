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
// SAVINGS GOALS TABLE
// ======================================================

class SavingsGoals extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get title => text()();

  IntColumn get targetAmount => integer()();

  IntColumn get savedAmount => integer().withDefault(const Constant(0))();

  TextColumn get createdAt => text()();
}

// ======================================================
// DATABASE HELPER
// ======================================================

@DriftDatabase(
  tables: [
    Transactions,
    UserSettingsTable,
    SavingsGoals,
  ],
)
class DatabaseHelper extends _$DatabaseHelper {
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
  int get schemaVersion => 2;

  // ====================================================
  // DATABASE MIGRATION
  // ====================================================

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.createTable(savingsGoals);
          }
        },
      );

  // ====================================================
  // INITIALIZATION
  // ====================================================

  Future<void> init() async {
    await customSelect('SELECT 1').get();
  }

  // ====================================================
  // TRANSACTION CRUD
  // ====================================================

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

  Future<TransactionModel?> getTransactionById(int id) async {
    final row = await (select(transactions)..where((t) => t.id.equals(id)))
        .getSingleOrNull();

    if (row == null) return null;

    return _rowToModel(row);
  }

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

  Future<int> deleteTransaction(int id) async {
    return (delete(transactions)..where((t) => t.id.equals(id))).go();
  }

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
      variables: [Variable.withString(type)],
    ).getSingle();

    return result.read<int>('total');
  }

  Future<int> getTotalIncome() async {
    return _getTotalByType('income');
  }

  Future<int> getTotalExpense() async {
    return _getTotalByType('expense');
  }

  Future<int> getBalance() async {
    final income = await getTotalIncome();
    final expense = await getTotalExpense();

    return income - expense;
  }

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
  // SAVINGS GOALS CRUD
  // ====================================================

  // TAMBAH TARGET
  Future<int> insertSavingsGoal({
    required String title,
    required int targetAmount,
    int savedAmount = 0,
  }) async {
    if (title.trim().isEmpty || targetAmount <= 0) {
      throw ArgumentError('Nama dan nominal target harus valid.');
    }

    if (savedAmount < 0 || savedAmount > targetAmount) {
      throw ArgumentError('Nominal tabungan tidak valid.');
    }

    return into(savingsGoals).insert(
      SavingsGoalsCompanion.insert(
        title: title.trim(),
        targetAmount: targetAmount,
        savedAmount: Value(savedAmount),
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
  }

  // AMBIL SEMUA TARGET
  Future<List<SavingsGoal>> getAllSavingsGoals() async {
    return (select(savingsGoals)
          ..orderBy([
            (t) => OrderingTerm(
                  expression: t.id,
                  mode: OrderingMode.desc,
                ),
          ]))
        .get();
  }

  // TAMBAH TABUNGAN
  Future<int> addSavingsAmount({
    required int id,
    required int amount,
  }) async {
    if (amount <= 0) {
      throw ArgumentError('Nominal tabungan harus lebih dari nol.');
    }

    final goal = await (select(savingsGoals)..where((t) => t.id.equals(id)))
        .getSingleOrNull();

    if (goal == null) {
      throw ArgumentError('Target tabungan tidak ditemukan.');
    }

    if (goal.savedAmount + amount > goal.targetAmount) {
      throw ArgumentError('Nominal melebihi sisa target tabungan.');
    }

    return (update(savingsGoals)..where((t) => t.id.equals(id))).write(
      SavingsGoalsCompanion(
        savedAmount: Value(goal.savedAmount + amount),
      ),
    );
  }

  // HAPUS TARGET
  Future<int> deleteSavingsGoal(int id) async {
    return (delete(savingsGoals)..where((t) => t.id.equals(id))).go();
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

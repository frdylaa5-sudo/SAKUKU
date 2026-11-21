import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:atur_uang/database/database_helper.dart';
import 'package:atur_uang/models/transaction_model.dart';
import 'package:atur_uang/models/user_settings.dart';

void main() {
  late DatabaseHelper dbHelper;

  setUp(() async {
    dbHelper = DatabaseHelper.forTesting(
      NativeDatabase.memory(),
    );

    await dbHelper.init();
  });

  tearDown(() async {
    await dbHelper.close();
  });

  test('Insert and retrieve transaction', () async {
    final tx = TransactionModel(
      type: 'income',
      amount: 500000,
      category: 'Scholarship',
      description: 'Monthly scholarship',
      transactionDate: '2023-09-01',
    );

    final id = await dbHelper.insertTransaction(tx);

    expect(id, greaterThan(0));

    final fetched = await dbHelper.getTransactionById(id);

    expect(fetched, isNotNull);
    expect(fetched!.type, 'income');
    expect(fetched.amount, 500000);
  });

  test('Aggregate calculations', () async {
    await dbHelper.insertTransaction(
      TransactionModel(
        type: 'income',
        amount: 500000,
        category: 'Scholarship',
        description: 'Monthly scholarship',
        transactionDate: '2023-09-01',
      ),
    );

    await dbHelper.insertTransaction(
      TransactionModel(
        type: 'expense',
        amount: 200000,
        category: 'Food',
        description: 'Lunch',
        transactionDate: '2023-09-02',
      ),
    );

    final income = await dbHelper.getTotalIncome();
    final expense = await dbHelper.getTotalExpense();
    final balance = await dbHelper.getBalance();

    expect(income, 500000);
    expect(expense, 200000);
    expect(balance, 300000);
  });

  test('User settings CRUD', () async {
    final settings = UserSettings(
      id: 1,
      userName: 'TestUser',
      monthlyBudget: 1000000,
      themeMode: 'light',
    );

    await dbHelper.saveUserSettings(settings);

    final fetched = await dbHelper.getUserSettings();

    expect(fetched.userName, 'TestUser');
    expect(fetched.monthlyBudget, 1000000);

    final updated = UserSettings(
      id: fetched.id,
      userName: 'UpdatedUser',
      monthlyBudget: 2000000,
      themeMode: 'dark',
    );

    await dbHelper.saveUserSettings(updated);

    final updatedSettings = await dbHelper.getUserSettings();

    expect(updatedSettings.userName, 'UpdatedUser');
    expect(updatedSettings.monthlyBudget, 2000000);
    expect(updatedSettings.themeMode, 'dark');
  });
}

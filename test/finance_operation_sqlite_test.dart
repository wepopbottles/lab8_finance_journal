import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lab8_financial_journal/finance_calculator.dart';
import 'package:lab8_financial_journal/finance_database.dart';
import 'package:lab8_financial_journal/finance_operation.dart';
import 'package:lab8_financial_journal/finance_repository.dart';
import 'package:lab8_financial_journal/finance_state.dart';

Future<String> sqlite(File database, String sql) async {
  final result = await Process.run('sqlite3', ['-json', database.path, sql]);
  if (result.exitCode != 0) {
    throw StateError('sqlite3 failed: ${result.stderr}');
  }
  return result.stdout as String;
}

class _FixtureRepository extends FinanceRepository {
  _FixtureRepository(this.operations) : super(FinanceDatabase.instance);

  final List<FinanceOperation> operations;

  @override
  Future<List<FinanceOperation>> getOperations() async => operations;
}

void main() {
  late List<Map<String, dynamic>> rows;
  late List<FinanceOperation> operations;
  late FinanceState state;
  late _FixtureRepository repository;

  setUpAll(() async {
    final temp = await Directory.systemTemp.createTemp('finance-v1-test-');
    addTearDown(() => temp.delete(recursive: true));
    final database = File('${temp.path}/finance_journal.db');
    await sqlite(database, '''
      PRAGMA user_version = 1;
      CREATE TABLE operations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        description TEXT NOT NULL,
        date TEXT NOT NULL
      );
      INSERT INTO operations VALUES
        (1, 'Доход', 1200.50, 'Зарплата', 'Аванс', '2026-11-01T09:00:00.000'),
        (2, 'Расход', 125.25, 'Продукты', 'Чек', '2026-11-02T09:00:00.000'),
        (3, 'Расход', 74.75, 'Продукты', '', '2026-11-03T09:00:00.000'),
        (4, 'Расход', 60, 'Транспорт', '', '2026-11-04T09:00:00.000'),
        (5, 'Доход', 500, 'Зарплата', '', '2026-10-01T09:00:00.000');
    ''');
    final json = await sqlite(
      database,
      'SELECT * FROM operations ORDER BY id;',
    );
    rows = (jsonDecode(json) as List).cast<Map<String, dynamic>>();
    operations = rows.map(FinanceOperation.fromMap).toList();
  });

  setUp(() async {
    repository = _FixtureRepository(List.of(operations));
    state = FinanceState(repository)..changeMonth(DateTime(2026, 11));
    await state.loadOperations();
  });

  tearDown(() => state.dispose());

  test('reads a legacy income row and writes the same SQLite values', () {
    expect(operations.first.toMap(), rows.first);
  });

  test('reads a legacy expense row and writes the same SQLite values', () {
    expect(operations[1].toMap(), rows[1]);
  });

  test('totals income for the selected month', () {
    expect(state.totalIncome, 1200.50);
  });

  test('totals expenses for the selected month', () {
    expect(state.totalExpense, 260);
  });

  test('calculates the selected month balance', () {
    expect(state.balance, 940.50);
  });

  test('groups only expenses by category', () {
    expect(state.expenseByCategory, {'Продукты': 200, 'Транспорт': 60});
  });

  test('category filter applies to totals and balance', () {
    state.changeCategory('Продукты');

    expect(state.totalIncome, 0);
    expect(state.totalExpense, 200);
    expect(state.balance, -200);
  });

  test('loaded operations are protected from external changes', () {
    expect(state.operations, operations);
    expect(state.operations.clear, throwsUnsupportedError);

    repository.operations.clear();
    expect(state.operations, operations);
    expect(state.balance, 940.50);
  });

  test('empty operation list has a zero balance', () {
    expect(FinanceCalculator.balance([]), 0);
  });
}

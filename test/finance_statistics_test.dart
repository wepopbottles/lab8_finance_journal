import 'package:flutter_test/flutter_test.dart';
import 'package:lab8_financial_journal/finance_database.dart';
import 'package:lab8_financial_journal/finance_operation.dart';
import 'package:lab8_financial_journal/finance_repository.dart';
import 'package:lab8_financial_journal/finance_state.dart';

class _Repository extends FinanceRepository {
  _Repository(this.records) : super(FinanceDatabase.instance);

  final List<FinanceOperation> records;

  @override
  Future<List<FinanceOperation>> getOperations() async => records;
}

FinanceOperation _operation(
  int id,
  DateTime date,
  double amount, {
  String category = 'Еда',
  OperationType type = OperationType.expense,
}) => FinanceOperation(
  id: id,
  type: type,
  amount: amount,
  category: category,
  description: '',
  date: date,
);

void main() {
  late FinanceState state;

  setUp(() async {
    state = FinanceState(
      _Repository([
        _operation(1, DateTime(2026, 1, 1), 10),
        _operation(2, DateTime(2026, 1, 31, 23, 59, 59), 20),
        _operation(3, DateTime(2025, 1, 15), 999),
        _operation(4, DateTime(2026, 2, 1), 999),
        _operation(5, DateTime(2026, 1, 3), 100, type: OperationType.income),
        _operation(6, DateTime(2026, 1, 3, 10), 15, category: 'Транспорт'),
        _operation(7, DateTime(2026, 1, 8), 5),
        _operation(8, DateTime(2026, 1, 20), 8),
      ]),
    );
    state.changeMonth(DateTime(2026, 1));
    await state.loadOperations();
  });

  tearDown(() => state.dispose());

  test('includes both boundaries of the selected month only', () {
    expect(state.filteredOperations.map((item) => item.id), [1, 2, 5, 6, 7, 8]);
  });

  test('changing month switches the selected year and month', () {
    state.changeMonth(DateTime(2025, 1));
    expect(state.filteredOperations.map((item) => item.id), [3]);
  });

  test('category combines with the month filter', () {
    state.changeCategory('Транспорт');
    expect(state.filteredOperations.map((item) => item.id), [6]);
  });

  test('clearing category restores both categories', () {
    state.changeCategory('Транспорт');
    state.changeCategory(null);
    expect(state.filteredOperations.map((item) => item.id), [1, 2, 5, 6, 7, 8]);
  });

  test('income excludes expenses even within the same category', () {
    state.changeCategory('Еда');
    expect(state.totalIncome, 100);
  });

  test('expense total excludes income and respects category', () {
    state.changeCategory('Еда');
    expect(state.totalExpense, 43);
  });

  test('balance can be negative for an expense-only selection', () {
    state.changeCategory('Транспорт');
    expect(state.balance, -15);
  });

  test('groups expenses and ignores income from the same category', () {
    expect(state.expenseByCategory, {'Еда': 43, 'Транспорт': 15});
  });

  test('empty selection has zero totals and no expense groups', () {
    state.changeCategory('Без операций');
    expect([state.totalIncome, state.totalExpense, state.balance], [0, 0, 0]);
    expect(state.expenseByCategory, isEmpty);
    expect(state.recentOperations, isEmpty);
  });

  test('recent operations are the newest five without reordering storage', () {
    expect(state.recentOperations.map((item) => item.id), [2, 8, 7, 6, 5]);
    expect(state.operations.map((item) => item.id), [1, 2, 3, 4, 5, 6, 7, 8]);
  });
}

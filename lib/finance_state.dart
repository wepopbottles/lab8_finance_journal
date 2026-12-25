import 'package:flutter/material.dart';

import 'currency_preferences.dart';
import 'finance_categories.dart';
import 'finance_operation.dart';
import 'finance_repository.dart';
import 'finance_selection.dart';
import 'finance_calculator.dart';

class FinanceState extends ChangeNotifier {
  final FinanceRepository repository;
  final _currencyPreferences = const CurrencyPreferences();

  FinanceState(this.repository);

  List<FinanceOperation> _operations = const [];

  List<FinanceOperation> get operations => _operations;

  bool isLoading = false;
  String? error;

  String? selectedCategory;

  DateTime selectedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  );

  List<String> get categories => financeCategories;

  Future<void> loadOperations() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      _operations = List.unmodifiable(await repository.getOperations());
    } catch (e) {
      error = e.toString();
    }

    isLoading = false;
    notifyListeners();
  }

  double get totalIncome {
    return FinanceCalculator.sumByType(
      filteredOperations,
      OperationType.income,
    );
  }

  double get totalExpense {
    return FinanceCalculator.sumByType(
      filteredOperations,
      OperationType.expense,
    );
  }

  double get balance {
    return FinanceCalculator.balance(
      filteredOperations,
    );
  }

  List<FinanceOperation> get filteredOperations => selectFinanceOperations(
        _operations,
        month: selectedMonth,
        category: selectedCategory,
      );

  List<FinanceOperation> get recentOperations =>
      selectRecentFinanceOperations(filteredOperations);

  Map<String, double> get expenseByCategory =>
      FinanceCalculator.expenseByCategory(filteredOperations);

  void changeCategory(String? category) {
    selectedCategory = category;
    notifyListeners();
  }

  void changeMonth(DateTime month) {
    selectedMonth = DateTime(
      month.year,
      month.month,
    );

    notifyListeners();
  }

  Future<void> saveCurrency(String currency) async {
    await _currencyPreferences.save(currency);
    notifyListeners();
  }

  Future<String> getCurrency() => _currencyPreferences.load();

  Future<void> addOperation(FinanceOperation operation) =>
      _writeAndReload(() => repository.addOperation(operation));

  Future<void> updateOperation(FinanceOperation operation) =>
      _writeAndReload(() => repository.updateOperation(operation));

  Future<void> deleteOperation(int id) =>
      _writeAndReload(() => repository.deleteOperation(id));

  Future<void> _writeAndReload(Future<void> Function() write) async {
    await write();
    await loadOperations();
  }
}

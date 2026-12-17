import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'finance_operation.dart';
import 'finance_repository.dart';
import 'finance_calculator.dart';

class FinanceState extends ChangeNotifier {
  final FinanceRepository repository;

  FinanceState(this.repository);

  List<FinanceOperation> operations = [];

  bool isLoading = false;
  String? error;

  String selectedCategory = 'Все категории';

  DateTime selectedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  );

  final List<String> categories = [
    'Все категории',
    'Продукты',
    'Транспорт',
    'Дом',
    'Зарплата',
    'Покупки',
    'Развлечения',
    'Здоровье',
    'Другое',
  ];

  Future<void> loadOperations() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      operations = await repository.getOperations();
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

  List<FinanceOperation> get filteredOperations {
    return operations.where((item) {
      final sameMonth =
          item.date.year == selectedMonth.year &&
          item.date.month == selectedMonth.month;

      final sameCategory =
          selectedCategory == 'Все категории' ||
          item.category == selectedCategory;

      return sameMonth && sameCategory;
    }).toList();
  }

  List<FinanceOperation> get recentOperations {
    final list = List<FinanceOperation>.from(
      filteredOperations,
    );

    list.sort(
      (a, b) => b.date.compareTo(a.date),
    );

    return list.take(5).toList();
  }

  Map<String, double> get expenseByCategory {
    final result = <String, double>{};

    for (final item in filteredOperations) {
      if (item.type == OperationType.expense) {
        result[item.category] =
            (result[item.category] ?? 0) + item.amount;
      }
    }

    return result;
  }

  void changeCategory(String category) {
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
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('currency', currency);

    notifyListeners();
  }

  Future<String> getCurrency() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString('currency') ?? '₽';
  }

  Future<void> addOperation(
    FinanceOperation operation,
  ) async {
    await repository.addOperation(operation);
    await loadOperations();
  }

  Future<void> updateOperation(
    FinanceOperation operation,
  ) async {
    await repository.updateOperation(operation);
    await loadOperations();
  }

  Future<void> deleteOperation(int id) async {
    await repository.deleteOperation(id);
    await loadOperations();
  }
}

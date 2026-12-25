import 'finance_operation.dart';

class FinanceCalculator {
  static double sumByType(
    List<FinanceOperation> operations,
    OperationType type,
  ) {
    return operations.where((operation) => operation.type == type).fold(
          0.0,
          (sum, operation) => sum + operation.amount,
        );
  }

  static double balance(
    List<FinanceOperation> operations,
  ) {
    return sumByType(operations, OperationType.income) -
        sumByType(operations, OperationType.expense);
  }

  static Map<String, double> expenseByCategory(
    List<FinanceOperation> operations,
  ) {
    final result = <String, double>{};
    for (final operation in operations) {
      if (operation.type == OperationType.expense) {
        result[operation.category] =
            (result[operation.category] ?? 0) + operation.amount;
      }
    }
    return result;
  }
}

import 'finance_operation.dart';

class FinanceCalculator {
  static double sumByType(
    List<FinanceOperation> operations,
    String type,
  ) {
    return operations
        .where((operation) => operation.type == type)
        .fold(
          0.0,
          (sum, operation) => sum + operation.amount,
        );
  }

  static double balance(
    List<FinanceOperation> operations,
  ) {
    return sumByType(operations, 'Доход') -
        sumByType(operations, 'Расход');
  }
}

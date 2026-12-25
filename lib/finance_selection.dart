import 'finance_operation.dart';

const _recentOperationLimit = 5;

List<FinanceOperation> selectFinanceOperations(
  Iterable<FinanceOperation> operations, {
  required DateTime month,
  required String? category,
}) {
  return operations.where((operation) {
    final sameMonth =
        operation.date.year == month.year &&
        operation.date.month == month.month;
    return sameMonth && (category == null || operation.category == category);
  }).toList();
}

List<FinanceOperation> selectRecentFinanceOperations(
  Iterable<FinanceOperation> operations,
) {
  final sorted = operations.toList()
    ..sort((first, second) => second.date.compareTo(first.date));
  return sorted.take(_recentOperationLimit).toList();
}

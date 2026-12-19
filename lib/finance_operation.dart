enum OperationType {
  income('Доход', 'Доход'),
  expense('Расход', 'Расход');

  const OperationType(this.storageValue, this.label);

  final String storageValue;
  final String label;

  static OperationType fromStorage(String value) {
    for (final type in values) {
      if (type.storageValue == value) return type;
    }
    throw FormatException('Неизвестный тип операции', value);
  }
}

class FinanceOperation {
  final int? id;
  final OperationType type;
  final double amount;
  final String category;
  final String description;
  final DateTime date;

  FinanceOperation({
    this.id,
    required this.type,
    required this.amount,
    required this.category,
    required this.description,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.storageValue,
      'amount': amount,
      'category': category,
      'description': description,
      'date': date.toIso8601String(),
    };
  }

  factory FinanceOperation.fromMap(Map<String, dynamic> map) {
    return FinanceOperation(
      id: map['id'] as int?,
      type: OperationType.fromStorage(map['type'] as String),
      amount: (map['amount'] as num).toDouble(),
      category: map['category'] as String,
      description: map['description'] as String,
      date: DateTime.parse(map['date'] as String),
    );
  }
}

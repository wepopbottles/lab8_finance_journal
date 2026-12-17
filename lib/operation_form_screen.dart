import 'package:flutter/material.dart';

import 'finance_operation.dart';

class OperationFormScreen extends StatefulWidget {
  final FinanceOperation? operation;
  final String currency;

  const OperationFormScreen({
    super.key,
    this.operation,
    required this.currency,
  });

  @override
  State<OperationFormScreen> createState() =>
      _OperationFormScreenState();
}

class _OperationFormScreenState
    extends State<OperationFormScreen> {
  final amountController = TextEditingController();
  final descriptionController = TextEditingController();

  OperationType type = OperationType.expense;
  String category = 'Продукты';
  DateTime date = DateTime.now();

  final categories = [
    'Продукты',
    'Транспорт',
    'Дом',
    'Зарплата',
    'Покупки',
    'Развлечения',
    'Здоровье',
    'Другое',
  ];

  @override
  void initState() {
    super.initState();

    final operation = widget.operation;

    if (operation != null) {
      type = operation.type;
      category = operation.category;
      date = operation.date;

      amountController.text =
          operation.amount.toString();

      descriptionController.text =
          operation.description;
    }
  }

  @override
  void dispose() {
    amountController.dispose();
    descriptionController.dispose();

    super.dispose();
  }

  Future<void> chooseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        date = picked;
      });
    }
  }

  void save() {
    final amount = double.tryParse(
      amountController.text.replaceAll(',', '.'),
    );

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Введите сумму больше нуля'),
        ),
      );

      return;
    }

    final operation = FinanceOperation(
      id: widget.operation?.id,
      type: type,
      amount: amount,
      category: category,
      description: descriptionController.text.trim(),
      date: date,
    );

    Navigator.pop(context, operation);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.operation != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing
              ? 'Изменить операцию'
              : 'Новая операция',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<OperationType>(
            segments: [
              ButtonSegment(
                value: OperationType.expense,
                label: Text(OperationType.expense.label),
              ),
              ButtonSegment(
                value: OperationType.income,
                label: Text(OperationType.income.label),
              ),
            ],
            selected: {type},
            onSelectionChanged: (value) {
              setState(() {
                type = value.first;

                if (type == OperationType.income) {
                  category = 'Зарплата';
                } else {
                  category = 'Продукты';
                }
              });
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: amountController,
            keyboardType:
                const TextInputType.numberWithOptions(
              decimal: true,
            ),
            decoration: InputDecoration(
              labelText: 'Сумма',
              prefixText: '${widget.currency} ',
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: category,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Категория',
              border: OutlineInputBorder(),
            ),
            items: categories.map((item) {
              return DropdownMenuItem(
                value: item,
                child: Text(item),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  category = value;
                });
              }
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: descriptionController,
            decoration: const InputDecoration(
              labelText: 'Описание',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Дата операции'),
            subtitle: Text(
              '${date.day}.${date.month}.${date.year}',
            ),
            trailing: const Icon(Icons.calendar_month),
            onTap: chooseDate,
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: save,
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }
}

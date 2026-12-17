import 'dart:io';

import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'finance_database.dart';
import 'finance_operation.dart';
import 'finance_repository.dart';
import 'finance_state.dart';
import 'operation_form_screen.dart';
import 'statistics_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late FinanceState state;

  String currency = '₽';

  @override
  void initState() {
    super.initState();

    state = FinanceState(
      FinanceRepository(FinanceDatabase.instance),
    );

    state.loadOperations();
    loadCurrency();
  }

  Future<void> loadCurrency() async {
    final savedCurrency = await state.getCurrency();

    if (mounted) {
      setState(() {
        currency = savedCurrency;
      });
    }
  }

  @override
  void dispose() {
    state.dispose();
    super.dispose();
  }

  String money(double value) {
    return '${NumberFormat('#,##0.00', 'ru').format(value)} $currency';
  }

  Future<void> openForm([
    FinanceOperation? operation,
  ]) async {
    final result = await Navigator.push<FinanceOperation>(
      context,
      MaterialPageRoute(
        builder: (context) {
          return OperationFormScreen(
            currency: currency,
            operation: operation,
          );
        },
      ),
    );

    if (result != null) {
      if (operation == null) {
        await state.addOperation(result);
      } else {
        await state.updateOperation(result);
      }
    }
  }

  Future<void> exportCsv() async {
    final rows = <List<dynamic>>[
      [
        'Дата',
        'Тип',
        'Сумма',
        'Категория',
        'Описание',
      ],
      ...state.operations.map((item) => [
            DateFormat('dd.MM.yyyy').format(item.date),
            item.type.label,
            item.amount,
            item.category,
            item.description,
          ]),
    ];

    final csvText =
        const ListToCsvConverter().convert(rows);

    final directory = await getTemporaryDirectory();

    final file = File(
      '${directory.path}/finance_journal.csv',
    );

    await file.writeAsString('\uFEFF$csvText');

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Мой финансовый журнал',
    );
  }

  Future<void> chooseMonth() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: state.selectedMonth,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Выберите месяц',
    );

    if (picked != null) {
      state.changeMonth(picked);
    }
  }

  Future<void> chooseCurrency() async {
    final selected =
        await showModalBottomSheet<String>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: ['₽', '\$', '€'].map((item) {
              return ListTile(
                title: Text(item),
                onTap: () {
                  Navigator.pop(context, item);
                },
              );
            }).toList(),
          ),
        );
      },
    );

    if (selected != null) {
      setState(() {
        currency = selected;
      });

      await state.saveCurrency(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Финансовый журнал'),
            actions: [
              IconButton(
                tooltip: 'Экспорт CSV',
                onPressed: exportCsv,
                icon: const Icon(
                  Icons.file_download_outlined,
                ),
              ),
              IconButton(
                tooltip: 'Валюта',
                onPressed: chooseCurrency,
                icon: const Icon(
                  Icons.currency_exchange,
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => openForm(),
            child: const Icon(Icons.add),
          ),
          body: state.isLoading
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : state.error != null
                  ? Center(
                      child: Text(
                        'Не удалось загрузить данные\n'
                        '${state.error}',
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        monthSelector(),
                        const SizedBox(height: 12),
                        balanceCard(),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: totalCard(
                                'Доходы',
                                state.totalIncome,
                                Colors.green,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: totalCard(
                                'Расходы',
                                state.totalExpense,
                                Colors.red,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Последние операции',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) {
                                      return StatisticsScreen(
                                        state: state,
                                        currency: currency,
                                      );
                                    },
                                  ),
                                );
                              },
                              child: const Text('Статистика'),
                            ),
                          ],
                        ),
                        categoryFilter(),
                        const SizedBox(height: 8),
                        if (state.recentOperations.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(
                              child: Text(
                                'Операций пока нет',
                              ),
                            ),
                          )
                        else
                          ...state.recentOperations.map(
                            operationTile,
                          ),
                      ],
                    ),
        );
      },
    );
  }

  Widget monthSelector() {
    return OutlinedButton.icon(
      onPressed: chooseMonth,
      icon: const Icon(Icons.calendar_month),
      label: Text(
        DateFormat('MMMM yyyy', 'ru')
            .format(state.selectedMonth),
      ),
    );
  }

  Widget balanceCard() {
    return Card(
      color: const Color(0xFFE2F0E5),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Баланс за выбранный месяц',
            ),
            const SizedBox(height: 8),
            Text(
              money(state.balance),
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget totalCard(
    String title,
    double value,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title),
            const SizedBox(height: 6),
            Text(
              money(value),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget categoryFilter() {
    return DropdownButtonFormField<String>(
      value: state.selectedCategory,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Фильтр по категории',
        border: OutlineInputBorder(),
      ),
      items: state.categories.map((item) {
        return DropdownMenuItem(
          value: item,
          child: Text(item),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          state.changeCategory(value);
        }
      },
    );
  }

  Widget operationTile(
    FinanceOperation operation,
  ) {
    final isIncome = operation.type == OperationType.income;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isIncome
              ? Colors.green.shade100
              : Colors.red.shade100,
          child: Icon(
            isIncome
                ? Icons.arrow_downward
                : Icons.arrow_upward,
            color: isIncome
                ? Colors.green
                : Colors.red,
          ),
        ),
        title: Text(
          operation.description.isEmpty
              ? operation.category
              : operation.description,
        ),
        subtitle: Text(
          '${operation.category} • '
          '${DateFormat('dd.MM.yyyy').format(operation.date)}',
        ),
        trailing: Text(
          '${isIncome ? '+' : '-'}${money(operation.amount)}',
          style: TextStyle(
            color: isIncome
                ? Colors.green
                : Colors.red,
            fontWeight: FontWeight.w600,
          ),
        ),
        onTap: () => openForm(operation),
        onLongPress: () async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: const Text(
                  'Удалить операцию?',
                ),
                content: const Text(
                  'Эту операцию нельзя будет восстановить.',
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context, false);
                    },
                    child: const Text('Отмена'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context, true);
                    },
                    child: const Text('Удалить'),
                  ),
                ],
              );
            },
          );

          if (confirm == true && operation.id != null) {
            await state.deleteOperation(
              operation.id!,
            );
          }
        },
      ),
    );
  }
}

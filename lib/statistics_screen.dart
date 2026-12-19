import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'finance_state.dart';

class StatisticsScreen extends StatelessWidget {
  final FinanceState state;
  final String currency;

  const StatisticsScreen({
    super.key,
    required this.state,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Статистика'),
      ),
      body: AnimatedBuilder(
        animation: state,
        builder: (context, child) {
          final currentExpenses =
              state.expenseByCategory;

          final currentTotal = state.totalExpense;

          if (currentExpenses.isEmpty) {
            return const Center(
              child: Text(
                'За этот месяц расходов пока нет',
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Text('Расходы за месяц'),
                      const SizedBox(height: 8),
                      Text(
                        '${NumberFormat('#,##0.00', 'ru').format(currentTotal)} $currency',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'По категориям',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              ...currentExpenses.entries.map((entry) {
                final percent = currentTotal == 0
                    ? 0.0
                    : entry.value / currentTotal;

                return Card(
                  child: ListTile(
                    title: Text(entry.key),
                    subtitle: LinearProgressIndicator(
                      value: percent,
                    ),
                    trailing: Text(
                      '${NumberFormat('#,##0.00', 'ru').format(entry.value)} $currency',
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

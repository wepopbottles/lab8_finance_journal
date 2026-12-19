import 'dart:io';

import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import 'finance_operation.dart';

Future<File> prepareFinanceCsv(Iterable<FinanceOperation> operations) async {
  final rows = <List<dynamic>>[
    ['Дата', 'Тип', 'Сумма', 'Категория', 'Описание'],
    ...operations.map(
      (item) => [
        DateFormat('dd.MM.yyyy').format(item.date),
        item.type.storageValue,
        item.amount,
        item.category,
        item.description,
      ],
    ),
  ];

  final csvText = const ListToCsvConverter().convert(rows);

  final directory = await getTemporaryDirectory();

  final file = File('${directory.path}/finance_journal.csv');

  return file.writeAsString('\uFEFF$csvText');
}

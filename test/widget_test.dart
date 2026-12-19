import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lab8_financial_journal/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

void main() {
  testWidgets('category filter can return to all operations', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    databaseFactory = databaseFactorySqflitePlugin;
    addTearDown(() => databaseFactory = null);
    await tester.binding.setSurfaceSize(const Size(500, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await initializeDateFormatting('ru');
    const channel = MethodChannel('com.tekartik.sqflite');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'getDatabasesPath':
          return '/test';
        case 'openDatabase':
          return {'id': 1};
        case 'execute':
          return null;
        case 'query':
          final sql = (call.arguments as Map)['sql'] as String;
          if (sql.toLowerCase().contains('user_version')) {
            return [
              {'user_version': 1},
            ];
          }
          return [
            {
              'id': 1,
              'type': 'Расход',
              'amount': 120.0,
              'category': 'Продукты',
              'description': 'Покупка продуктов',
              'date': DateTime.now().toIso8601String(),
            },
          ];
        default:
          throw UnsupportedError(call.method);
      }
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await tester.pumpWidget(const FinanceApp());
    await tester.pumpAndSettle();
    expect(find.text('Покупка продуктов'), findsOneWidget);

    await tester.tap(find.text('Все категории'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Транспорт').last);
    await tester.pumpAndSettle();
    expect(find.text('Покупка продуктов'), findsNothing);

    await tester.tap(find.text('Транспорт'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Все категории').last);
    await tester.pumpAndSettle();
    expect(find.text('Покупка продуктов'), findsOneWidget);
  });
}

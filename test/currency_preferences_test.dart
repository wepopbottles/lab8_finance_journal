import 'package:flutter_test/flutter_test.dart';
import 'package:lab8_financial_journal/finance_database.dart';
import 'package:lab8_financial_journal/finance_repository.dart';
import 'package:lab8_financial_journal/finance_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('currency keeps its existing key, string format and default', () async {
    SharedPreferences.setMockInitialValues({});
    final state = FinanceState(FinanceRepository(FinanceDatabase.instance));
    addTearDown(state.dispose);
    expect(await state.getCurrency(), '₽');

    SharedPreferences.setMockInitialValues({'currency': '€'});
    expect(await state.getCurrency(), '€');

    await state.saveCurrency(r'$');
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    expect(prefs.getString('currency'), r'$');
    expect(await state.getCurrency(), r'$');
  });
}

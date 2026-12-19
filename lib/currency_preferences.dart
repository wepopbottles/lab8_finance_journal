import 'package:shared_preferences/shared_preferences.dart';

class CurrencyPreferences {
  const CurrencyPreferences();

  static const _key = 'currency';

  Future<String> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key) ?? '₽';
  }

  Future<void> save(String currency) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, currency);
  }
}

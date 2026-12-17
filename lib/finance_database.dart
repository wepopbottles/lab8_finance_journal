
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class FinanceDatabase {
  static final FinanceDatabase instance =
      FinanceDatabase._();

  static Database? _database;

  FinanceDatabase._();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    final databasePath = await getDatabasesPath();
    final path = join(
      databasePath,
      'finance_journal.db',
    );

    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE operations (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            type TEXT NOT NULL,
            amount REAL NOT NULL,
            category TEXT NOT NULL,
            description TEXT NOT NULL,
            date TEXT NOT NULL
          )
        ''');
      },
    );

    return _database!;
  }
}

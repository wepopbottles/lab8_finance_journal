import 'finance_database.dart';
import 'finance_operation.dart';

class FinanceRepository {
  final FinanceDatabase database;

  FinanceRepository(this.database);

  Future<List<FinanceOperation>> getOperations() async {
    final db = await database.database;

    final rows = await db.query(
      'operations',
      orderBy: 'date DESC',
    );

    return rows.map(FinanceOperation.fromMap).toList();
  }

  Future<void> addOperation(
    FinanceOperation operation,
  ) async {
    final db = await database.database;

    await db.insert(
      'operations',
      operation.toMap(),
    );
  }

  Future<void> updateOperation(
    FinanceOperation operation,
  ) async {
    final db = await database.database;

    await db.update(
      'operations',
      operation.toMap(),
      where: 'id = ?',
      whereArgs: [operation.id],
    );
  }

  Future<void> deleteOperation(int id) async {
    final db = await database.database;

    await db.delete(
      'operations',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

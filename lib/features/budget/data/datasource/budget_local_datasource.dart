import 'package:sqflite/sqflite.dart';
import '../../../../core/database/database_helper.dart';
import '../models/budget_model.dart';

abstract class BudgetLocalDataSource {
  Future<List<BudgetModel>> getBudgets();
  Future<BudgetModel?> getBudgetByMonth(String month);
  Future<int> setBudget(BudgetModel budget);
  Future<void> deleteBudget(int id);
}

class BudgetLocalDataSourceImpl implements BudgetLocalDataSource {
  final DatabaseHelper dbHelper;

  BudgetLocalDataSourceImpl(this.dbHelper);

  @override
  Future<List<BudgetModel>> getBudgets() async {
    final db = await dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('budgets', orderBy: 'month DESC');
    return maps.map((map) => BudgetModel.fromMap(map)).toList();
  }

  @override
  Future<BudgetModel?> getBudgetByMonth(String month) async {
    final db = await dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'budgets',
      where: 'month = ?',
      whereArgs: [month],
    );
    if (maps.isEmpty) return null;
    return BudgetModel.fromMap(maps.first);
  }

  @override
  Future<int> setBudget(BudgetModel budget) async {
    final db = await dbHelper.database;
    return await db.insert(
      'budgets',
      budget.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteBudget(int id) async {
    final db = await dbHelper.database;
    await db.delete(
      'budgets',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

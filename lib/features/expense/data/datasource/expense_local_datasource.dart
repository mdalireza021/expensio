import '../../../../core/database/database_helper.dart';
import '../models/expense_model.dart';
import '../models/payment_method_model.dart';

abstract class ExpenseLocalDataSource {
  Future<List<ExpenseModel>> getExpenses({
    String? query,
    DateTime? startDate,
    DateTime? endDate,
    int? categoryId,
    int? paymentMethodId,
    String? sortBy,
  });
  Future<ExpenseModel> getExpenseById(int id);
  Future<int> addExpense(ExpenseModel expense);
  Future<void> updateExpense(ExpenseModel expense);
  Future<void> deleteExpense(int id);
  Future<List<PaymentMethodModel>> getPaymentMethods();
}

class ExpenseLocalDataSourceImpl implements ExpenseLocalDataSource {
  final DatabaseHelper dbHelper;

  ExpenseLocalDataSourceImpl(this.dbHelper);

  @override
  Future<List<ExpenseModel>> getExpenses({
    String? query,
    DateTime? startDate,
    DateTime? endDate,
    int? categoryId,
    int? paymentMethodId,
    String? sortBy,
  }) async {
    final db = await dbHelper.database;

    // Base query with joins to pull Category and PaymentMethod
    String sql = '''
      SELECT e.*, 
             c.name as category_name, c.icon_code as category_icon, c.color_value as category_color, c.is_default as category_default,
             p.name as payment_name, p.icon_code as payment_icon, p.color_value as payment_color, p.is_default as payment_default
      FROM expenses e
      INNER JOIN categories c ON e.category_id = c.id
      INNER JOIN payment_methods p ON e.payment_method_id = p.id
    ''';

    List<dynamic> whereArgs = [];
    List<String> whereClauses = [];

    // Filter by search query
    if (query != null && query.trim().isNotEmpty) {
      whereClauses.add('(e.title LIKE ? OR e.description LIKE ? OR c.name LIKE ? OR e.notes LIKE ?)');
      final likeQuery = '%${query.trim()}%';
      whereArgs.addAll([likeQuery, likeQuery, likeQuery, likeQuery]);
    }

    // Filter by date range
    if (startDate != null && endDate != null) {
      whereClauses.add('e.expense_date BETWEEN ? AND ?');
      whereArgs.add(startDate.toIso8601String());
      whereArgs.add(endDate.toIso8601String());
    } else if (startDate != null) {
      whereClauses.add('e.expense_date >= ?');
      whereArgs.add(startDate.toIso8601String());
    } else if (endDate != null) {
      whereClauses.add('e.expense_date <= ?');
      whereArgs.add(endDate.toIso8601String());
    }

    // Filter by Category
    if (categoryId != null) {
      whereClauses.add('e.category_id = ?');
      whereArgs.add(categoryId);
    }

    // Filter by Payment Method
    if (paymentMethodId != null) {
      whereClauses.add('e.payment_method_id = ?');
      whereArgs.add(paymentMethodId);
    }

    if (whereClauses.isNotEmpty) {
      sql += ' WHERE ${whereClauses.join(' AND ')}';
    }

    // Sorting
    String orderBy = 'ORDER BY e.expense_date DESC, e.id DESC'; // default
    if (sortBy != null) {
      switch (sortBy) {
        case 'date_asc':
          orderBy = 'ORDER BY e.expense_date ASC, e.id ASC';
          break;
        case 'date_desc':
          orderBy = 'ORDER BY e.expense_date DESC, e.id DESC';
          break;
        case 'amount_asc':
          orderBy = 'ORDER BY e.amount ASC';
          break;
        case 'amount_desc':
          orderBy = 'ORDER BY e.amount DESC';
          break;
        case 'title_asc':
          orderBy = 'ORDER BY e.title ASC';
          break;
        case 'title_desc':
          orderBy = 'ORDER BY e.title DESC';
          break;
      }
    }

    sql += ' $orderBy';

    final List<Map<String, dynamic>> maps = await db.rawQuery(sql, whereArgs);
    return maps.map((map) => ExpenseModel.fromJoinMap(map)).toList();
  }

  @override
  Future<ExpenseModel> getExpenseById(int id) async {
    final db = await dbHelper.database;
    final String sql = '''
      SELECT e.*, 
             c.name as category_name, c.icon_code as category_icon, c.color_value as category_color, c.is_default as category_default,
             p.name as payment_name, p.icon_code as payment_icon, p.color_value as payment_color, p.is_default as payment_default
      FROM expenses e
      INNER JOIN categories c ON e.category_id = c.id
      INNER JOIN payment_methods p ON e.payment_method_id = p.id
      WHERE e.id = ?
    ''';

    final List<Map<String, dynamic>> results = await db.rawQuery(sql, [id]);
    if (results.isEmpty) {
      throw Exception('Expense not found');
    }
    return ExpenseModel.fromJoinMap(results.first);
  }

  @override
  Future<int> addExpense(ExpenseModel expense) async {
    final db = await dbHelper.database;
    return await db.insert('expenses', expense.toMap());
  }

  @override
  Future<void> updateExpense(ExpenseModel expense) async {
    final db = await dbHelper.database;
    await db.update(
      'expenses',
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  @override
  Future<void> deleteExpense(int id) async {
    final db = await dbHelper.database;
    await db.delete(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<List<PaymentMethodModel>> getPaymentMethods() async {
    final db = await dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('payment_methods', orderBy: 'id ASC');
    return maps.map((map) => PaymentMethodModel.fromMap(map)).toList();
  }
}

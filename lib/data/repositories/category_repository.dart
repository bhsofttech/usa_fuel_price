import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../models/expense_category_model.dart';

class CategoryRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<ExpenseCategoryModel>> getAllCategories({String? searchQuery}) async {
    final db = await _dbHelper.database;
    String? where;
    List<dynamic>? whereArgs;

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      where = '${DatabaseTables.colCategoryName} LIKE ?';
      whereArgs = ['%${searchQuery.trim()}%'];
    }

    final maps = await db.query(
      DatabaseTables.expenseCategories,
      where: where,
      whereArgs: whereArgs,
      orderBy: '${DatabaseTables.colCategoryIsCustom} ASC, ${DatabaseTables.colCategoryName} ASC',
    );

    return maps.map((e) => ExpenseCategoryModel.fromMap(e)).toList();
  }

  Future<ExpenseCategoryModel?> getCategoryById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseTables.expenseCategories,
      where: '${DatabaseTables.colId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return ExpenseCategoryModel.fromMap(maps.first);
    }
    return null;
  }

  Future<bool> isCategoryNameTaken(String name, {String? excludeId}) async {
    final db = await _dbHelper.database;
    String where = 'LOWER(${DatabaseTables.colCategoryName}) = ?';
    List<dynamic> args = [name.trim().toLowerCase()];
    if (excludeId != null) {
      where += ' AND ${DatabaseTables.colId} != ?';
      args.add(excludeId);
    }
    final maps = await db.query(
      DatabaseTables.expenseCategories,
      where: where,
      whereArgs: args,
      limit: 1,
    );
    return maps.isNotEmpty;
  }

  Future<int> insertCategory(ExpenseCategoryModel category) async {
    final db = await _dbHelper.database;
    return await db.insert(
      DatabaseTables.expenseCategories,
      category.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> updateCategory(ExpenseCategoryModel category) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      // Update category table
      final res = await txn.update(
        DatabaseTables.expenseCategories,
        category.toMap(),
        where: '${DatabaseTables.colId} = ?',
        whereArgs: [category.id],
      );

      // Keep category_name synced in expenses table
      await txn.update(
        DatabaseTables.expenses,
        {'category_name': category.name},
        where: '${DatabaseTables.colCategoryId} = ?',
        whereArgs: [category.id],
      );

      return res;
    });
  }

  Future<int> getExpensesCountForCategory(String categoryId) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseTables.expenses} WHERE ${DatabaseTables.colCategoryId} = ?',
      [categoryId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> deleteCategory(String categoryId) async {
    final db = await _dbHelper.database;
    // Check if category is used
    final count = await getExpensesCountForCategory(categoryId);
    if (count > 0) {
      throw Exception('Cannot delete category: It is currently associated with $count expense record(s). Please reassign or delete those expenses first.');
    }

    return await db.delete(
      DatabaseTables.expenseCategories,
      where: '${DatabaseTables.colId} = ?',
      whereArgs: [categoryId],
    );
  }

  Future<Map<String, double>> getCategoryWiseTotals({String? vehicleId}) async {
    final db = await _dbHelper.database;
    String sql = '''
      SELECT category_name, SUM(${DatabaseTables.colAmount}) as total
      FROM ${DatabaseTables.expenses}
    ''';
    List<dynamic> args = [];
    if (vehicleId != null && vehicleId != 'all') {
      sql += ' WHERE ${DatabaseTables.colVehicleId} = ?';
      args.add(vehicleId);
    }
    sql += ' GROUP BY category_name ORDER BY total DESC';

    final result = await db.rawQuery(sql, args);
    final Map<String, double> map = {};
    for (final row in result) {
      final name = row['category_name'] as String? ?? 'Other';
      final total = (row['total'] as num?)?.toDouble() ?? 0.0;
      map[name] = total;
    }
    return map;
  }
}

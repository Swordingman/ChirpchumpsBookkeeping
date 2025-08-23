import 'package:sqflite/sqflite.dart';
import '../../repositories/transaction_repository.dart';
import '../../../domain/models/transaction.dart' as model;
import '../../repositories/category_repository.dart';
import '../../../domain/models/category.dart';

// 交易
class SQLiteTransactionDataSource implements TransactionRepository {
  // 使用一个私有变量来持有数据库实例
  final Database _db;
  SQLiteTransactionDataSource(this._db);

  @override
  Future<void> addTransaction(model.Transaction transaction) async {
    await _db.insert(
    'transactions', 
    transaction.toMap()
    );
  }

  @override
  Future<void> deleteTransaction(int id) async {
    await _db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<List<model.Transaction>> getAllTransactions() async {
    // 查询 transactions 表中的所有记录
    final List<Map<String, dynamic>> maps = await _db.query('transactions');

    // 将查询结果 (List<Map>) 转换为 List<Transaction>
    return List.generate(maps.length, (i) {
      return model.Transaction.fromMap(maps[i]);
    });
  }

  @override
  Future<void> updateTransaction(model.Transaction transaction) async {
    await _db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

    @override
  Future<bool> isCategoryInUse(int categoryId) async {
    final result = await _db.query(
      'transactions',
      where: 'categoryId = ?',
      whereArgs: [categoryId],
      limit: 1,
    );
    return result.isNotEmpty;
  }
}

// 分类
class SQLiteCategoryDataSource implements CategoryRepository {
  final Database _db;
  SQLiteCategoryDataSource(this._db);

  @override
  Future<int> addCategory(Category category) async {
    return await _db.insert('categories', category.toMap());
  }
  
  @override
  Future<List<Category>> getAllCategories() async {
    final maps = await _db.query('categories');
    return List.generate(maps.length, (i) => Category.fromMap(maps[i]));
  }

  @override
  Future<void> updateCategory(Category category) async {
    await _db.update(
      'categories', 
      category.toMap(), 
      where: 'id = ?', 
      whereArgs: [category.id]
    );
  }

  @override
  Future<void> deleteCategory(int id) async {
    await _db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }
}
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// 这个类将封装数据库初始化逻辑
class DatabaseHelper {
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // 这是我们唯一的、统一的数据库初始化方法
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'app_database.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // 一次性创建所有表
        await db.execute(
          'CREATE TABLE transactions(id INTEGER PRIMARY KEY AUTOINCREMENT, description TEXT, amount REAL, type TEXT, date TEXT, categoryId INTEGER)',
        );
        await db.execute(
          'CREATE TABLE categories(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, icon TEXT)',
        );
      },
    );
  }
}

// 创建一个全局的 FutureProvider，它会初始化数据库并提供 Database 实例
// Riverpod 会自动处理 Future 并缓存结果，确保 _initDatabase 只被调用一次
final databaseProvider = FutureProvider<Database>((ref) async {
  final dbHelper = DatabaseHelper();
  return await dbHelper.database;
});
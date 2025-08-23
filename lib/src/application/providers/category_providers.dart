import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/local/sqlite_transaction_datasource.dart';
import '../../data/repositories/category_repository.dart';
import '../../application/services/category_service.dart';
import '../../domain/models/category.dart';
import '../../data/datasources/local/database_provider.dart';
import 'transaction_providers.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return database.when(
    data: (db) => SQLiteCategoryDataSource(db),
    loading: () => throw UnimplementedError('Database is still loading'),
    error: (error, stack) => throw Exception('Failed to load database: $error'),
  );
});

final categoryServiceProvider = Provider.autoDispose<CategoryService>((ref) {
  final categoryRepo = ref.watch(categoryRepositoryProvider);
  final transactionRepo = ref.watch(transactionRepositoryProvider);
  return CategoryService(categoryRepo, transactionRepo);
});

final categoryListProvider = FutureProvider<List<Category>>((ref) {
  return ref.watch(categoryServiceProvider).getAllCategories();
});
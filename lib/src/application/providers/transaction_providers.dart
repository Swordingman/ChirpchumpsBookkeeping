import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/local/sqlite_transaction_datasource.dart';
import '../../data/repositories/transaction_repository.dart';
import '../../application/services/transaction_service.dart';
import '../../domain/models/transaction.dart';
import '../../data/datasources/local/database_provider.dart';

// 1. 提供数据仓库 (Repository) 的 Provider
//    这个 Provider 创建了 SQLiteDataSource 的实例，并将其作为 TransactionRepository 接口提供。
//    如果未来更换数据库 (比如 Hive)，只需修改这一个地方。
final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return database.when(
    data: (db) => SQLiteTransactionDataSource(db),
    loading: () => throw UnimplementedError('Database is still loading'),
    error: (error, stack) => throw Exception('Failed to load database: $error'),
  );
});

// 2. 提供服务 (Service) 的 Provider
//    这个 Provider 依赖于上面的 repository provider。
//    它会 "watch" repository 的变化，并创建 TransactionService 的实例。
final transactionServiceProvider = Provider<TransactionService>((ref) {
  final repository = ref.watch(transactionRepositoryProvider);
  return TransactionService(repository);
});

// 3. 提供账单列表数据的 Provider (非常重要)
//    这是一个 FutureProvider，它会异步地从 Service 获取所有的账单。
//    UI 层将直接监听这个 Provider 来获取并展示数据。
//    Riverpod 会自动处理加载中、成功、失败等状态。
final transactionListProvider = FutureProvider<List<Transaction>>((ref) {
  // 获取 transaction service
  final transactionService = ref.watch(transactionServiceProvider);
  // 调用服务中的方法来获取数据
  return transactionService.getAllTransactions();
});
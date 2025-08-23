import '../../domain/models/transaction.dart';

// 定义接口，让应用层依赖于抽象而非具体实现
abstract class TransactionRepository {
  Future<void> addTransaction(Transaction transaction);
  Future<void> updateTransaction(Transaction transaction);
  Future<void> deleteTransaction(int id);
  Future<List<Transaction>> getAllTransactions();
  Future<bool> isCategoryInUse(int categoryId);
}
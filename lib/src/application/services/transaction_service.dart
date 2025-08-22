import '../../data/repositories/transaction_repository.dart';
import '../../domain/models/transaction.dart';

class TransactionService {
  final TransactionRepository _repository;

  TransactionService(this._repository);

  // 获取所有账单
  Future<List<Transaction>> getAllTransactions() {
    return _repository.getAllTransactions();
  }

  // 创建新账单
  Future<void> createNewTransaction({
    required String description,
    required double amount,
    required TransactionType type,
    required DateTime date,
    required int categoryId,
  }) {
    final newTransaction = Transaction(
      description: description,
      amount: amount,
      type: type,
      date: date,
      categoryId: categoryId,
    );
    return _repository.addTransaction(newTransaction);
  }

  // ... 其他业务逻辑，如删除、更新、统计等
  Future<void> deleteTransaction(int id) {
    return _repository.deleteTransaction(id);
  }

    Future<void> updateTransaction(Transaction transaction) {
    // 逻辑很简单，直接调用仓库的更新方法
    // 确保传入的 transaction 对象包含有效的 id
    if (transaction.id == null) {
      throw Exception('Transaction ID cannot be null for an update');
    }
    return _repository.updateTransaction(transaction);
  }
}
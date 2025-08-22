import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/services/transaction_service.dart';
import '../../application/providers/transaction_providers.dart';

// 这个 Controller 负责处理列表上的操作，比如删除
class TransactionListController extends StateNotifier<AsyncValue<void>> {
  final TransactionService _transactionService;

  TransactionListController(this._transactionService) : super(const AsyncValue.data(null));

  // 删除方法返回一个 bool 值，以便 UI 层知道操作是否成功
  Future<bool> deleteTransaction(int id) async {
    state = const AsyncValue.loading();
    try {
      await _transactionService.deleteTransaction(id);
      state = const AsyncValue.data(null);
      return true; // 成功
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false; // 失败
    }
  }
}

// 为这个新的 Controller 创建 Provider
final transactionListControllerProvider =
    StateNotifierProvider<TransactionListController, AsyncValue<void>>((ref) {
  return TransactionListController(ref.watch(transactionServiceProvider));
});
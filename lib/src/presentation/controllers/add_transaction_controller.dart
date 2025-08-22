import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/services/transaction_service.dart';
import '../../domain/models/transaction.dart';
import '../../application/providers/transaction_providers.dart';

class AddTransactionController extends StateNotifier<AsyncValue<void>> {
  final TransactionService _transactionService;

  AddTransactionController(this._transactionService) : super(const AsyncValue.data(null));

  Future<void> addTransaction({
    required String description,
    required double amount,
    required TransactionType type,
    required DateTime date,
    required int categoryId,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _transactionService.createNewTransaction(
        description: description,
        amount: amount,
        type: type,
        date: date,
        categoryId: categoryId,
      );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateTransaction({
    required int id, // 更新时必须有 ID
    required String description,
    required double amount,
    required TransactionType type,
    required DateTime date,
    required int categoryId,
  }) async {
    state = const AsyncValue.loading();
    try {
      final transactionToUpdate = Transaction(
        id: id,
        description: description,
        amount: amount,
        type: type,
        date: date,
        categoryId: categoryId,
      );
      await _transactionService.updateTransaction(transactionToUpdate);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final addTransactionControllerProvider = StateNotifierProvider<AddTransactionController, AsyncValue<void>>((ref) {
  return AddTransactionController(ref.watch(transactionServiceProvider));
});
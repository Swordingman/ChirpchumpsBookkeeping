import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/providers/transaction_providers.dart';
import '../../application/providers/category_providers.dart';
import 'add_edit_page.dart';
import '../../domain/models/transaction.dart';
import '../controllers/transaction_list_controller.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsyncValue = ref.watch(transactionListProvider);

    // 监听删除操作的状态，以便在失败时显示提示
    ref.listen<AsyncValue<void>>(transactionListControllerProvider, (_, state) {
      if (state.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('删除记录失败： ${state.error}')),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('首页'),
      ),
      body: transactionsAsyncValue.when(
        data: (transactions) {
          if (transactions.isEmpty) {
            return const Center(child: Text('目前无任何交易记录，请添加交易'));
          }
          return ListView.builder(
            itemCount: transactions.length,
            itemBuilder: (context, index) {
              final tx = transactions[index];
              // 1. 使用 Dismissible Widget 包裹 ListTile
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                elevation: 4,
                child: Dismissible(
                // Key 是必须的，它让 Flutter 能够唯一地识别每个 Widget
                  key: ValueKey(tx.id),
                  direction: DismissDirection.endToStart, // 从右向左滑动
                  // 2. confirmDismiss 是一个更安全的回调
                  // 它会在 item 被真正移除前执行，允许我们执行异步操作并根据结果决定是否移除
                  confirmDismiss: (direction) async {
                    final success = await ref
                        .read(transactionListControllerProvider.notifier)
                        .deleteTransaction(tx.id!); // id 来自数据库，所以不会是 null

                    if (success) {
                      // 如果成功，刷新列表并显示一个确认信息
                      ref.invalidate(transactionListProvider);
                      ref.invalidate(categoryListProvider); // 刷新分类列表
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('交易记录已删除')),
                      );
                    }
                    return success; // 返回 true 则 item 会消失，返回 false 则会弹回
                  },
                  // 3. 这是滑动时 item 后面露出的背景
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  child: ListTile(
                    leading: Icon(
                      tx.type == TransactionType.income ? Icons.arrow_downward : Icons.arrow_upward,
                      color: tx.type == TransactionType.income ? Colors.green : Colors.red,
                    ),
                    onTap:() {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddEditPage(transaction: tx),
                        ),
                      );
                    },
                    title: Text(tx.description),
                    subtitle: Text(tx.date.toLocal().toString().split(' ')[0]),
                    trailing: Text(
                      '${tx.type == TransactionType.income ? '+' : '-'}${tx.amount.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: tx.type == TransactionType.income ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddEditPage()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
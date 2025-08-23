import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/providers/transaction_providers.dart';
import '../../application/providers/category_providers.dart';
import 'add_edit_page.dart';
import '../../domain/models/transaction.dart';
import '../controllers/transaction_list_controller.dart';
import '../../../presentation/theme/icon_registry.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsyncValue = ref.watch(transactionListProvider);
    final categoriesAsyncValue = ref.watch(categoryListProvider);

    ref.listen<AsyncValue<void>>(transactionListControllerProvider, (_, state) {
      if (state.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('删除记录失败： ${state.error}')),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '交易明细',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        elevation: 2,
      ),
      body: transactionsAsyncValue.when(
        data: (transactions) {
          if (transactions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.receipt_long, size: 80, color: Colors.grey),
                  SizedBox(height: 12),
                  Text(
                    '目前没有任何交易\n快去添加一笔吧 ~',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          // 计算收入 / 支出 / 结余
          final totalIncome = transactions
              .where((t) => t.type == TransactionType.income)
              .fold<double>(0, (sum, t) => sum + t.amount);
          final totalExpense = transactions
              .where((t) => t.type == TransactionType.expense)
              .fold<double>(0, (sum, t) => sum + t.amount);
          final balance = totalIncome - totalExpense;

          // 构建分类 Map
          final categories = categoriesAsyncValue.asData?.value ?? [];
          final categoryMap = {
            for (var c in categories) c.id: c,
          };

          return Column(
            children: [
              // 顶部统计卡片
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    _buildStatCard(
                      title: "收入",
                      value: "+${totalIncome.toStringAsFixed(2)}",
                      color: Colors.green,
                      icon: Icons.arrow_downward,
                    ),
                    const SizedBox(width: 12),
                    _buildStatCard(
                      title: "支出",
                      value: "-${totalExpense.toStringAsFixed(2)}",
                      color: Colors.red,
                      icon: Icons.arrow_upward,
                    ),
                    const SizedBox(width: 12),
                    _buildStatCard(
                      title: "结余",
                      value: balance.toStringAsFixed(2),
                      color: balance >= 0 ? Colors.blue : Colors.red,
                      icon: Icons.account_balance_wallet,
                    ),
                  ],
                ),
              ),

              // 交易列表
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    final tx = transactions[index];
                    final category = categoryMap[tx.categoryId];

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: Dismissible(
                        key: ValueKey(tx.id),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (direction) async {
                          final success = await ref
                              .read(transactionListControllerProvider.notifier)
                              .deleteTransaction(tx.id!);

                          if (success) {
                            ref.invalidate(transactionListProvider);
                            ref.invalidate(categoryListProvider);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('交易记录已删除')),
                            );
                          }
                          return success;
                        },
                        background: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Colors.redAccent, Colors.red],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Icon(Icons.delete, color: Colors.white, size: 28),
                              SizedBox(width: 8),
                              Text("删除", style: TextStyle(color: Colors.white)),
                            ],
                          ),
                        ),
                        child: Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ListTile(
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            leading: CircleAvatar(
                              backgroundColor: tx.type == TransactionType.income
                                  ? Colors.green.withOpacity(0.15)
                                  : Colors.red.withOpacity(0.15),
                              radius: 24,
                              child: Icon(
                                category != null
                                    ? _getIconFromName(category.icon)
                                    : (tx.type == TransactionType.income
                                        ? Icons.arrow_downward
                                        : Icons.arrow_upward),
                                color: tx.type == TransactionType.income
                                    ? Colors.green
                                    : Colors.red,
                                size: 26,
                              ),
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddEditPage(transaction: tx),
                                ),
                              );
                            },
                            title: Text(
                              tx.description,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Text(
                              "${category?.name ?? '未分类'} · ${tx.date.toLocal().toString().split(' ')[0]}",
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: tx.type == TransactionType.income
                                    ? Colors.green.withOpacity(0.1)
                                    : Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${tx.type == TransactionType.income ? '+' : '-'}${tx.amount.toStringAsFixed(2)}',
                                style: TextStyle(
                                  color: tx.type == TransactionType.income
                                      ? Colors.green
                                      : Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('错误: $err')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddEditPage()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('添加交易'),
      ),
    );
  }

  // 单个统计卡片
  Widget _buildStatCard({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.15),
              blurRadius: 6,
              offset: const Offset(2, 4),
            )
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 从分类名获取图标
  IconData _getIconFromName(String iconName) {
    return kIconMap[iconName] ?? Icons.category;
  }
}

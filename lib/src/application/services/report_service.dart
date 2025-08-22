import '../../domain/models/category.dart';
import '../../domain/models/transaction.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/repositories/transaction_repository.dart';

// 1. 定义一个数据模型来承载报表数据，这让数据传递更清晰
class CategorySpending {
  final Category category;
  final double totalAmount;

  CategorySpending({required this.category, required this.totalAmount});
}

// 2. 创建报表服务
class ReportService {
  final TransactionRepository _transactionRepo;
  final CategoryRepository _categoryRepo;

  ReportService(this._transactionRepo, this._categoryRepo);

  // 3. 实现核心的统计逻辑
  Future<List<CategorySpending>> getSpendingByCategory() async {
    // a. 并行获取所有需要的数据
    final allTransactionsFuture = _transactionRepo.getAllTransactions();
    final allCategoriesFuture = _categoryRepo.getAllCategories();

    final results = await Future.wait([allTransactionsFuture, allCategoriesFuture]);
    final allTransactions = results[0] as List<Transaction>;
    final allCategories = results[1] as List<Category>;

    // b. 按 categoryId 对支出进行分组和求和
    final Map<int, double> spendingMap = {};
    for (final tx in allTransactions) {
      if (tx.type == TransactionType.expense) {
        // 如果map中已有该分类，累加金额；否则，创建新条目
        spendingMap.update(tx.categoryId, (value) => value + tx.amount, ifAbsent: () => tx.amount);
      }
    }

    // c. 将统计结果与分类的详细信息（如名称）结合起来
    final List<CategorySpending> reportData = [];
    for (final category in allCategories) {
      if (spendingMap.containsKey(category.id)) {
        reportData.add(
          CategorySpending(
            category: category,
            totalAmount: spendingMap[category.id]!,
          ),
        );
      }
    }

    // d. （可选）按金额排序
    reportData.sort((a, b) => b.totalAmount.compareTo(a.totalAmount));
    
    return reportData;
  }
}
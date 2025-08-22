import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'category_providers.dart';
import 'transaction_providers.dart';
import '../../application/services/report_service.dart';

final reportServiceProvider = Provider.autoDispose<ReportService>((ref) {
  final transactionRepo = ref.watch(transactionRepositoryProvider);
  final categoryRepo = ref.watch(categoryRepositoryProvider);
  return ReportService(transactionRepo, categoryRepo);
});

final spendingReportProvider = FutureProvider.autoDispose<List<CategorySpending>>((ref) {
  final reportService = ref.watch(reportServiceProvider);
  return reportService.getSpendingByCategory();
});

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../application/providers/report_providers.dart';
import '../../application/services/report_service.dart';

class ReportsPage extends ConsumerStatefulWidget {
  const ReportsPage({super.key});

  @override
  ConsumerState<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends ConsumerState<ReportsPage> {
  // 2. 创建一个状态变量来保存当前触摸的块的索引
  int _touchedIndex = -1;

  // 定义一个本地的、绝对不会为空的颜色列表
  static const List<Color> _chartColors = [
    Colors.blue, Colors.red, Colors.green, Colors.orange, Colors.purple,
    Colors.yellow, Colors.cyan, Colors.pink, Colors.teal, Colors.amber,
  ];

  @override
  Widget build(BuildContext context) {
    // 3. 在 Stateful Widget 中，ref 是一个可以直接使用的成员变量
    final reportAsyncValue = ref.watch(spendingReportProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('消费报表'),
      ),
      body: reportAsyncValue.when(
        data: (reportData) {
          if (reportData.isEmpty) {
            return const Center(child: Text('目前无任何消费记录'));
          }

          final double totalSpending = reportData.fold(0, (sum, item) => sum + item.totalAmount);

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '总支出：￥${totalSpending.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 300,
                    child: PieChart(
                      PieChartData(
                        // 4. 将 pieTouchData 加回来
                        pieTouchData: PieTouchData(
                          touchCallback: (FlTouchEvent event, pieTouchResponse) {
                            // 5. 实现触摸回调的核心逻辑
                            setState(() {
                              if (!event.isInterestedForInteractions ||
                                  pieTouchResponse == null ||
                                  pieTouchResponse.touchedSection == null) {
                                _touchedIndex = -1; // 如果没有触摸到任何块，则重置
                                return;
                              }
                              // 获取被触摸的块的索引
                              _touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                            });
                          },
                        ),
                        sections: _generateChartSections(reportData, totalSpending),
                        centerSpaceRadius: 40,
                        sectionsSpace: 2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    '分类支出详情',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Divider(),
                  ...reportData.map((data) => ListTile(
                        leading: CircleAvatar(
                          // 使用与图表一致的颜色逻辑
                          backgroundColor: _chartColors[data.category.id! % _chartColors.length],
                          child: Text(
                            data.category.name.substring(0, 1),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Text(data.category.name),
                        trailing: Text(
                          '￥${data.totalAmount.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      )),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('加载报表时出错： $err')),
      ),
    );
  }

  List<PieChartSectionData> _generateChartSections(List<CategorySpending> data, double total) {
    if (total == 0) {
      return [];
    }

    return data.asMap().entries.map((entry) {
      final index = entry.key;
      final spending = entry.value;
      final percentage = (spending.totalAmount / total) * 100;

      // 6. 根据 _touchedIndex 判断当前块是否被选中
      final isTouched = (index == _touchedIndex);
      // 7. 如果被选中，半径变大，产生“弹出”效果；字体也变大
      final double radius = isTouched ? 120.0 : 100.0;
      final double fontSize = isTouched ? 20.0 : 16.0;

      return PieChartSectionData(
        color: _chartColors[index % _chartColors.length],
        value: spending.totalAmount,
        title: '${percentage.toStringAsFixed(1)}%',
        radius: radius, // 使用动态半径
        titleStyle: TextStyle(
          fontSize: fontSize, // 使用动态字体大小
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: const [Shadow(color: Colors.black, blurRadius: 2)],
        ),
      );
    }).toList();
  }
}
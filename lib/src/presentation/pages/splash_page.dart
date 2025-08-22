import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/local/database_provider.dart';
import '../../../main.dart';

class SplashPage extends ConsumerWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 监听 databaseProvider 的状态
    final dbAsyncValue = ref.watch(databaseProvider);

    // 使用 .when 来根据状态返回不同的 UI
    return dbAsyncValue.when(
      // 当数据库成功加载时，显示我们的主应用界面
      data: (_) => const MainShell(),
      
      // 当数据库正在加载时，显示一个全屏的加载指示器
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      ),

      // 当数据库加载失败时，显示一个错误界面
      // 在真实应用中，这里可以提供一个“重试”按钮
      error: (err, stack) => Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Failed to load database.'),
              Text('Error: $err'),
            ],
          ),
        ),
      ),
    );
  }
}
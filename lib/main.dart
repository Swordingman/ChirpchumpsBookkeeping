import 'package:chirpchumpsbookkeeping/src/presentation/pages/splash_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'dart:io' show Platform;
import 'src/presentation/pages/dashboard_page.dart';
import 'src/presentation/pages/categories_page.dart';
import 'src/presentation/pages/reports_page.dart';

void main() async {
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    // 初始化 FFI 数据库
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  WidgetsFlutterBinding.ensureInitialized();

  runApp(const ProviderScope(
    child: MyApp(),
  ));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '记账APP',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        // (可选) 定义一些统一的 UI 风格
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      // 3. 将应用的首页指向我们的导航中心 MainShell
      home: const SplashPage(),
    );
  }
}

// 4. 创建一个新的 Widget 作为我们应用的“外壳”或“导航中心”
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  // 5. 管理当前选中的页面索引
  int _selectedIndex = 0;

  // 6. 将我们所有的页面放在一个列表中，方便根据索引切换
  static const List<Widget> _pages = <Widget>[
    DashboardPage(),
    CategoriesPage(),
    ReportsPage(),
  ];

  // 7. 当用户点击底部导航项时，更新选中的索引
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 8. 主体部分显示当前选中的页面
      body: _pages.elementAt(_selectedIndex),
      // 9. 定义底部导航栏
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: '首页',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.category),
            label: '分类',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: '报表',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped, // 绑定点击事件
      ),
    );
  }
}

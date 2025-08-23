import 'package:flutter/material.dart';

const Map<String, IconData> kIconMap = {
  'default_icon': Icons.label,
  'book': Icons.book,
  'work': Icons.work,
  'shopping': Icons.shopping_cart,
  'food': Icons.fastfood,
  'travel': Icons.flight,
  'movie': Icons.movie,
  'music': Icons.music_note,
  'health': Icons.fitness_center,
};

/// 根据字符串 key 取 IconData（兜底给一个通用图标）
IconData iconFromKey(String key) => kIconMap[key] ?? Icons.category;

/// 给图标选择器用：所有可选 key
List<String> availableIconKeys() => kIconMap.keys.toList(growable: false);

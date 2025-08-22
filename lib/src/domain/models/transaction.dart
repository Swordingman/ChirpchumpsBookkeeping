enum TransactionType {
  expense,
  income,
}

class Transaction {
  final int? id;
  final String description;
  final double amount;
  final TransactionType type;
  final DateTime date;
  final int categoryId;

  Transaction({
    this.id,
    required this.description,
    required this.amount,
    required this.type,
    required this.date,
    required this.categoryId,
  });

  // 从 Map 转换为 Transaction 对象
  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      description: map['description'],
      amount: map['amount'],
      // 将存储的字符串转回枚举类型
      type: TransactionType.values.firstWhere((e) => e.toString() == map['type']),
      // 将存储的 ISO8601 字符串转回 DateTime 对象
      date: DateTime.parse(map['date']),
      categoryId: map['categoryId'],
    );
  }

  // 将 Transaction 对象转换为 Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'description': description,
      'amount': amount,
      // 将枚举类型转换为字符串以便存储
      'type': type.toString(),
      // 将 DateTime 对象转换为 ISO8601 格式的字符串以便存储
      'date': date.toIso8601String(),
      'categoryId': categoryId,
    };
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../presentation/controllers/add_transaction_controller.dart';
import '../../domain/models/transaction.dart';
import '../../application/providers/transaction_providers.dart';
import '../../domain/models/category.dart';
import '../../application/providers/category_providers.dart';


class AddEditPage extends ConsumerStatefulWidget {
  const AddEditPage({super.key, this.transaction});
  final Transaction? transaction; // 用于编辑时传入已有的账单

  @override
  ConsumerState<AddEditPage> createState() => _AddEditPageState();
}

class _AddEditPageState extends ConsumerState<AddEditPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _descriptionController;
  late TextEditingController _amountController;
  late TransactionType _selectedType;
  late DateTime _selectedDate;
  int? _selectedCategoryId;

  // 2. 判断当前是否为编辑模式
  bool get isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    // 3. 根据是否为编辑模式，初始化表单的默认值
    _descriptionController = TextEditingController(text: widget.transaction?.description ?? '');
    _amountController = TextEditingController(text: widget.transaction?.amount.toString() ?? '');
    _selectedType = widget.transaction?.type ?? TransactionType.expense;
    _selectedDate = widget.transaction?.date ?? DateTime.now();
    if (isEditing) {
      _selectedCategoryId = widget.transaction!.categoryId;
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final notifier = ref.read(addTransactionControllerProvider.notifier);
      if (isEditing) {
        // 4. 如果是编辑模式，调用 updateTransaction
        notifier.updateTransaction(
          id: widget.transaction!.id!, // 编辑模式一定有 id
          description: _descriptionController.text,
          amount: double.parse(_amountController.text),
          type: _selectedType,
          date: _selectedDate,
          categoryId: _selectedCategoryId!,
        );
      } else {
        // 5. 否则，调用 addTransaction
        notifier.addTransaction(
          description: _descriptionController.text,
          amount: double.parse(_amountController.text),
          type: _selectedType,
          date: _selectedDate,
          categoryId: _selectedCategoryId!,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<void>>(addTransactionControllerProvider, (_, state) {
      if (!state.isLoading && !state.hasError) {
        ref.invalidate(transactionListProvider);
        ref.invalidate(categoryListProvider);
        Navigator.of(context).pop();
      }
      if (state.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${state.error}')),
        );
      }
    });

    final state = ref.watch(addTransactionControllerProvider);
    final categoriesAsyncValue = ref.watch(categoryListProvider);

    return Scaffold(
      // 6. 动态改变标题
      appBar: AppBar(title: Text(isEditing ? '编辑支出详情' : '添加支出记录')),
      body: Form(
        // ... (表单 UI 部分无需大的改动)
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: '描述'),
                validator: (value) => value!.isEmpty ? '请输入描述' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(labelText: '金额'),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? '请输入金额' : null,
              ),
              const SizedBox(height: 16),
              categoriesAsyncValue.when(
                data: (categories) {
                  if (isEditing && !categories.any((cat) => cat.id == _selectedCategoryId)) {
                    _selectedCategoryId = null; // 如果当前类别不在列表中，重置选择
                  }
                  return DropdownButtonFormField<int>(
                    initialValue: _selectedCategoryId,
                    decoration: const InputDecoration(labelText: '分类'),
                    items: categories.map((Category category) {
                      return DropdownMenuItem<int>(
                        value: category.id,
                        child: Text(category.name),
                      );
                    }).toList(),
                    onChanged: (int? newValue) {
                      setState(() {
                        _selectedCategoryId = newValue;
                      });
                    },
                    validator: (value) => value == null ? '请选择分类' : null,
                  );
                },
                loading: () => const CircularProgressIndicator(),
                error: (err, stack) => const Text('无法加载分类'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '选择日期: ${_selectedDate.toLocal().toString().split(' ')[0]}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    onPressed: () async {
                      final DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null && picked != _selectedDate) {
                        setState(() {
                          _selectedDate = picked;
                        });
                      }
                    },
                    icon: const Icon(Icons.calendar_month),
                  )
                ],
              ),
              const SizedBox(height: 16),
              SegmentedButton<TransactionType>(
                segments: const [
                  ButtonSegment(value: TransactionType.expense, label: Text('支出')),
                  ButtonSegment(value: TransactionType.income, label: Text('收入')),
                ],
                selected: {_selectedType},
                onSelectionChanged: (newSelection) {
                  setState(() {
                    _selectedType = newSelection.first;
                  });
                },
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: state.isLoading ? null : _submit,
                child: state.isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('保存'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
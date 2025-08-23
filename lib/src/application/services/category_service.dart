import '../../data/repositories/category_repository.dart';
import '../../domain/models/category.dart';
import '../../data/repositories/transaction_repository.dart';

class CategoryService {
  final CategoryRepository _categoryRepo;
  final TransactionRepository _transactionRepo;

  CategoryService(this._categoryRepo, this._transactionRepo);

  Future<List<Category>> getAllCategories() => _categoryRepo.getAllCategories();
  Future<int> createNewCategory(String name, String icon) {
    final newCategory = Category(name: name, icon: icon);
    return _categoryRepo.addCategory(newCategory);
  }
  
  Future<void> updateCategory(Category category) {
    return _categoryRepo.updateCategory(category);
  }

  Future<void> deleteCategory(int id) async {
    final inUse = await _transactionRepo.isCategoryInUse(id);
    if (inUse) {
      throw Exception('无法删除正在使用的分类');
    }
    await _categoryRepo.deleteCategory(id);
  }
}
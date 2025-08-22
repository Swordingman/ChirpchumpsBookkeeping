import '../../data/repositories/category_repository.dart';
import '../../domain/models/category.dart';

class CategoryService {
  final CategoryRepository _repository;

  CategoryService(this._repository);

  Future<List<Category>> getAllCategories() => _repository.getAllCategories();
  Future<int> createNewCategory(String name, String icon) {
    final newCategory = Category(name: name, icon: icon);
    return _repository.addCategory(newCategory);
  }
  // ... 其他方法
}
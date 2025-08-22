import '../../domain/models/category.dart';

abstract class CategoryRepository {
  Future<int> addCategory(Category category);
  Future<void> updateCategory(Category category);
  Future<void> deleteCategory(int id);
  Future<List<Category>> getAllCategories();
}
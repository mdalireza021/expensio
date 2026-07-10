import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../entities/category.dart';

abstract class CategoryRepository {
  Future<Result<List<Category>, Failure>> getCategories();
  Future<Result<int, Failure>> addCategory(Category category);
  Future<Result<void, Failure>> updateCategory(Category category);
  Future<Result<void, Failure>> deleteCategory(int id);
}

import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../entities/category.dart';
import '../repositories/category_repository.dart';

class AddCategoryUseCase {
  final CategoryRepository repository;

  AddCategoryUseCase(this.repository);

  Future<Result<int, Failure>> call(Category category) async {
    return await repository.addCategory(category);
  }
}

import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../entities/category.dart';
import '../repositories/category_repository.dart';

class UpdateCategoryUseCase {
  final CategoryRepository repository;

  UpdateCategoryUseCase(this.repository);

  Future<Result<void, Failure>> call(Category category) async {
    return await repository.updateCategory(category);
  }
}

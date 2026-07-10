import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../repositories/category_repository.dart';

class DeleteCategoryUseCase {
  final CategoryRepository repository;

  DeleteCategoryUseCase(this.repository);

  Future<Result<void, Failure>> call(int id) async {
    return await repository.deleteCategory(id);
  }
}

import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../entities/category.dart';
import '../repositories/category_repository.dart';

class GetCategoriesUseCase {
  final CategoryRepository repository;

  GetCategoriesUseCase(this.repository);

  Future<Result<List<Category>, Failure>> call() async {
    return await repository.getCategories();
  }
}

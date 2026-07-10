import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../repositories/budget_repository.dart';

class DeleteBudgetUseCase {
  final BudgetRepository repository;

  DeleteBudgetUseCase(this.repository);

  Future<Result<void, Failure>> call(int id) async {
    return await repository.deleteBudget(id);
  }
}

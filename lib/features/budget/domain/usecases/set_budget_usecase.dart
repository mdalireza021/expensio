import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../entities/budget.dart';
import '../repositories/budget_repository.dart';

class SetBudgetUseCase {
  final BudgetRepository repository;

  SetBudgetUseCase(this.repository);

  Future<Result<int, Failure>> call(Budget budget) async {
    return await repository.setBudget(budget);
  }
}

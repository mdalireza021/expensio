import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../entities/budget.dart';
import '../repositories/budget_repository.dart';

class GetBudgetsUseCase {
  final BudgetRepository repository;

  GetBudgetsUseCase(this.repository);

  Future<Result<List<Budget>, Failure>> call() async {
    return await repository.getBudgets();
  }

  Future<Result<Budget?, Failure>> byMonth(String month) async {
    return await repository.getBudgetByMonth(month);
  }
}

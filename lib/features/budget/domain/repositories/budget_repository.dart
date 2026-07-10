import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../entities/budget.dart';

abstract class BudgetRepository {
  Future<Result<List<Budget>, Failure>> getBudgets();
  Future<Result<Budget?, Failure>> getBudgetByMonth(String month);
  Future<Result<int, Failure>> setBudget(Budget budget);
  Future<Result<void, Failure>> deleteBudget(int id);
}

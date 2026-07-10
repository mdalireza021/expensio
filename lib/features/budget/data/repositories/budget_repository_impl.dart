import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/budget.dart';
import '../../domain/repositories/budget_repository.dart';
import '../datasource/budget_local_datasource.dart';
import '../models/budget_model.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  final BudgetLocalDataSource localDataSource;

  BudgetRepositoryImpl(this.localDataSource);

  @override
  Future<Result<List<Budget>, Failure>> getBudgets() async {
    try {
      final models = await localDataSource.getBudgets();
      return Success(models);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<Budget?, Failure>> getBudgetByMonth(String month) async {
    try {
      final model = await localDataSource.getBudgetByMonth(month);
      return Success(model);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<int, Failure>> setBudget(Budget budget) async {
    try {
      final model = BudgetModel.fromEntity(budget);
      final id = await localDataSource.setBudget(model);
      return Success(id);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void, Failure>> deleteBudget(int id) async {
    try {
      await localDataSource.deleteBudget(id);
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }
}

import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/repositories/expense_repository.dart';
import '../datasource/expense_local_datasource.dart';
import '../models/expense_model.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  final ExpenseLocalDataSource localDataSource;

  ExpenseRepositoryImpl(this.localDataSource);

  @override
  Future<Result<List<Expense>, Failure>> getExpenses({
    String? query,
    DateTime? startDate,
    DateTime? endDate,
    int? categoryId,
    int? paymentMethodId,
    String? sortBy,
  }) async {
    try {
      final models = await localDataSource.getExpenses(
        query: query,
        startDate: startDate,
        endDate: endDate,
        categoryId: categoryId,
        paymentMethodId: paymentMethodId,
        sortBy: sortBy,
      );
      return Success(models);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<Expense, Failure>> getExpenseById(int id) async {
    try {
      final model = await localDataSource.getExpenseById(id);
      return Success(model);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<int, Failure>> addExpense(Expense expense) async {
    try {
      final model = ExpenseModel.fromEntity(expense);
      final id = await localDataSource.addExpense(model);
      return Success(id);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void, Failure>> updateExpense(Expense expense) async {
    try {
      final model = ExpenseModel.fromEntity(expense);
      await localDataSource.updateExpense(model);
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void, Failure>> deleteExpense(int id) async {
    try {
      await localDataSource.deleteExpense(id);
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<PaymentMethod>, Failure>> getPaymentMethods() async {
    try {
      final models = await localDataSource.getPaymentMethods();
      return Success(models);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }
}

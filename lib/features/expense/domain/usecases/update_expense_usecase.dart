import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

class UpdateExpenseUseCase {
  final ExpenseRepository repository;

  UpdateExpenseUseCase(this.repository);

  Future<Result<void, Failure>> call(Expense expense) async {
    return await repository.updateExpense(expense);
  }
}

import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

class AddExpenseUseCase {
  final ExpenseRepository repository;

  AddExpenseUseCase(this.repository);

  Future<Result<int, Failure>> call(Expense expense) async {
    return await repository.addExpense(expense);
  }
}

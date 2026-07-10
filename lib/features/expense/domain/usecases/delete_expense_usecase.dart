import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../repositories/expense_repository.dart';

class DeleteExpenseUseCase {
  final ExpenseRepository repository;

  DeleteExpenseUseCase(this.repository);

  Future<Result<void, Failure>> call(int id) async {
    return await repository.deleteExpense(id);
  }
}

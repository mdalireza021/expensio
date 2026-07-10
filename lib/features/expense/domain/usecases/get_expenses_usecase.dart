import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

class GetExpensesUseCase {
  final ExpenseRepository repository;

  GetExpensesUseCase(this.repository);

  Future<Result<List<Expense>, Failure>> call({
    String? query,
    DateTime? startDate,
    DateTime? endDate,
    int? categoryId,
    int? paymentMethodId,
    String? sortBy,
  }) async {
    return await repository.getExpenses(
      query: query,
      startDate: startDate,
      endDate: endDate,
      categoryId: categoryId,
      paymentMethodId: paymentMethodId,
      sortBy: sortBy,
    );
  }
}

import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../entities/expense.dart';
import '../entities/payment_method.dart';

abstract class ExpenseRepository {
  Future<Result<List<Expense>, Failure>> getExpenses({
    String? query,
    DateTime? startDate,
    DateTime? endDate,
    int? categoryId,
    int? paymentMethodId,
    String? sortBy, // 'date_desc', 'date_asc', 'amount_desc', 'amount_asc', 'title_asc', 'title_desc'
  });

  Future<Result<Expense, Failure>> getExpenseById(int id);
  Future<Result<int, Failure>> addExpense(Expense expense);
  Future<Result<void, Failure>> updateExpense(Expense expense);
  Future<Result<void, Failure>> deleteExpense(int id);
  Future<Result<List<PaymentMethod>, Failure>> getPaymentMethods();
}

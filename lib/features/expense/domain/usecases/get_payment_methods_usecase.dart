import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../entities/payment_method.dart';
import '../repositories/expense_repository.dart';

class GetPaymentMethodsUseCase {
  final ExpenseRepository repository;

  GetPaymentMethodsUseCase(this.repository);

  Future<Result<List<PaymentMethod>, Failure>> call() async {
    return await repository.getPaymentMethods();
  }
}

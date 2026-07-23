import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasource/expense_local_datasource.dart';
import '../../data/repositories/expense_repository_impl.dart';
import '../../domain/repositories/expense_repository.dart';
import '../../domain/usecases/add_expense_usecase.dart';
import '../../domain/usecases/delete_expense_usecase.dart';
import '../../domain/usecases/get_expenses_usecase.dart';
import '../../domain/usecases/get_payment_methods_usecase.dart';
import '../../domain/usecases/update_expense_usecase.dart';

part 'expense_providers.g.dart';

@riverpod
ExpenseLocalDataSource expenseLocalDataSource(ExpenseLocalDataSourceRef ref) {
  final dbHelper = ref.watch(databaseHelperProvider);
  return ExpenseLocalDataSourceImpl(dbHelper);
}

@riverpod
ExpenseRepository expenseRepository(ExpenseRepositoryRef ref) {
  final localDataSource = ref.watch(expenseLocalDataSourceProvider);
  return ExpenseRepositoryImpl(localDataSource);
}

@riverpod
GetExpensesUseCase getExpensesUseCase(GetExpensesUseCaseRef ref) {
  final repo = ref.watch(expenseRepositoryProvider);
  return GetExpensesUseCase(repo);
}

@riverpod
AddExpenseUseCase addExpenseUseCase(AddExpenseUseCaseRef ref) {
  final repo = ref.watch(expenseRepositoryProvider);
  return AddExpenseUseCase(repo);
}

@riverpod
UpdateExpenseUseCase updateExpenseUseCase(UpdateExpenseUseCaseRef ref) {
  final repo = ref.watch(expenseRepositoryProvider);
  return UpdateExpenseUseCase(repo);
}

@riverpod
DeleteExpenseUseCase deleteExpenseUseCase(DeleteExpenseUseCaseRef ref) {
  final repo = ref.watch(expenseRepositoryProvider);
  return DeleteExpenseUseCase(repo);
}

@riverpod
GetPaymentMethodsUseCase getPaymentMethodsUseCase(GetPaymentMethodsUseCaseRef ref) {
  final repo = ref.watch(expenseRepositoryProvider);
  return GetPaymentMethodsUseCase(repo);
}

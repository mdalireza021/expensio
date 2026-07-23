import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasource/budget_local_datasource.dart';
import '../../data/repositories/budget_repository_impl.dart';
import '../../domain/repositories/budget_repository.dart';
import '../../domain/usecases/get_budgets_usecase.dart';
import '../../domain/usecases/set_budget_usecase.dart';
import '../../domain/usecases/delete_budget_usecase.dart';

part 'budget_providers.g.dart';

@riverpod
BudgetLocalDataSource budgetLocalDataSource(BudgetLocalDataSourceRef ref) {
  final dbHelper = ref.watch(databaseHelperProvider);
  return BudgetLocalDataSourceImpl(dbHelper);
}

@riverpod
BudgetRepository budgetRepository(BudgetRepositoryRef ref) {
  final localDataSource = ref.watch(budgetLocalDataSourceProvider);
  return BudgetRepositoryImpl(localDataSource);
}

@riverpod
GetBudgetsUseCase getBudgetsUseCase(GetBudgetsUseCaseRef ref) {
  final repo = ref.watch(budgetRepositoryProvider);
  return GetBudgetsUseCase(repo);
}

@riverpod
SetBudgetUseCase setBudgetUseCase(SetBudgetUseCaseRef ref) {
  final repo = ref.watch(budgetRepositoryProvider);
  return SetBudgetUseCase(repo);
}

@riverpod
DeleteBudgetUseCase deleteBudgetUseCase(DeleteBudgetUseCaseRef ref) {
  final repo = ref.watch(budgetRepositoryProvider);
  return DeleteBudgetUseCase(repo);
}

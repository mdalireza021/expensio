import 'package:intl/intl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/services/app_notification_service.dart';
import '../../../expense/presentation/providers/expense_providers.dart';
import '../../../expense/presentation/controllers/expense_controller.dart';
import '../../domain/entities/budget.dart';
import '../providers/budget_providers.dart';

part 'budget_controller.g.dart';

class BudgetState {
  final List<Budget> budgets;
  final Map<String, double> monthlySpent;
  final bool isLoading;
  final bool isSaving;

  BudgetState({
    this.budgets = const [],
    this.monthlySpent = const {},
    this.isLoading = false,
    this.isSaving = false,
  });

  BudgetState copyWith({
    List<Budget>? budgets,
    Map<String, double>? monthlySpent,
    bool? isLoading,
    bool? isSaving,
  }) {
    return BudgetState(
      budgets: budgets ?? this.budgets,
      monthlySpent: monthlySpent ?? this.monthlySpent,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

@riverpod
class BudgetController extends _$BudgetController {
  @override
  BudgetState build() {
    Future.microtask(() => loadBudgets());
    return BudgetState(isLoading: true);
  }

  Future<void> loadBudgets() async {
    state = state.copyWith(isLoading: true);

    final getBudgets = ref.read(getBudgetsUseCaseProvider);
    final getExpenses = ref.read(getExpensesUseCaseProvider);

    final budgetResult = await getBudgets();
    List<Budget> budgetList = [];
    budgetResult.fold(
      (list) => budgetList = list,
      (failure) => AppNotificationService.showError(
        title: 'Error',
        message: 'Failed to load budgets: ${failure.message}',
      ),
    );

    final expenseResult = await getExpenses();
    Map<String, double> spentMap = {};
    expenseResult.fold(
      (expenses) {
        for (var exp in expenses) {
          final monthStr = DateFormat('yyyy-MM').format(exp.expenseDate);
          spentMap[monthStr] = (spentMap[monthStr] ?? 0.0) + exp.amount;
        }
      },
      (failure) {},
    );

    state = state.copyWith(
      budgets: budgetList,
      monthlySpent: spentMap,
      isLoading: false,
    );
  }

  Budget? getBudgetForMonth(String monthStr) {
    for (var b in state.budgets) {
      if (b.month == monthStr) return b;
    }
    return null;
  }

  double getSpentForMonth(String monthStr) {
    return state.monthlySpent[monthStr] ?? 0.0;
  }

  Future<void> setBudget(double amount, String monthStr) async {
    state = state.copyWith(isSaving: true);
    final existing = getBudgetForMonth(monthStr);
    final budget = Budget(
      id: existing?.id,
      amount: amount,
      month: monthStr,
    );

    final result = await ref.read(setBudgetUseCaseProvider)(budget);
    result.fold(
      (id) async {
        state = state.copyWith(isSaving: false);
        await loadBudgets();
        
        // Refresh Expense list updates
        ref.read(expenseControllerProvider.notifier).loadExpenses();

        AppNotificationService.showSuccess(
          title: 'Success',
          message: 'Budget set successfully for $monthStr',
        );
      },
      (failure) {
        state = state.copyWith(isSaving: false);
        AppNotificationService.showError(
          title: 'Error',
          message: 'Failed to set budget: ${failure.message}',
        );
      },
    );
  }

  Future<void> removeBudget(int id) async {
    state = state.copyWith(isLoading: true);
    final result = await ref.read(deleteBudgetUseCaseProvider)(id);
    result.fold(
      (success) async {
        await loadBudgets();
        ref.read(expenseControllerProvider.notifier).loadExpenses();
        AppNotificationService.showSuccess(
          title: 'Success',
          message: 'Budget deleted successfully',
        );
      },
      (failure) {
        state = state.copyWith(isLoading: false);
        AppNotificationService.showError(
          title: 'Error',
          message: 'Failed to delete budget: ${failure.message}',
        );
      },
    );
  }
}

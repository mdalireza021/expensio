import 'package:intl/intl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/services/app_notification_service.dart';
import '../../../expense/providers/expense_providers.dart';
import '../../../expense/presentation/controllers/expense_controller.dart';
import '../../domain/entities/budget.dart';
import '../../providers/budget_providers.dart';

part 'budget_controller.g.dart';

class BudgetState {
  final List<Budget> budgets;
  final Map<String, double> monthlySpent;
  final bool isSaving;

  BudgetState({
    this.budgets = const [],
    this.monthlySpent = const {},
    this.isSaving = false,
  });

  BudgetState copyWith({
    List<Budget>? budgets,
    Map<String, double>? monthlySpent,
    bool? isSaving,
  }) {
    return BudgetState(
      budgets: budgets ?? this.budgets,
      monthlySpent: monthlySpent ?? this.monthlySpent,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

@riverpod
class BudgetController extends _$BudgetController {
  @override
  FutureOr<BudgetState> build() async {
    return await _fetchState();
  }

  Future<BudgetState> _fetchState() async {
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

    return BudgetState(
      budgets: budgetList,
      monthlySpent: spentMap,
      isSaving: false,
    );
  }

  Future<void> loadBudgets() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchState());
  }

  Budget? getBudgetForMonth(String monthStr) {
    final currentState = state.valueOrNull;
    if (currentState == null) return null;
    for (var b in currentState.budgets) {
      if (b.month == monthStr) return b;
    }
    return null;
  }

  double getSpentForMonth(String monthStr) {
    final currentState = state.valueOrNull;
    if (currentState == null) return 0.0;
    return currentState.monthlySpent[monthStr] ?? 0.0;
  }

  Future<void> setBudget(double amount, String monthStr) async {
    final currentState = state.valueOrNull ?? BudgetState();
    state = AsyncData(currentState.copyWith(isSaving: true));

    final existing = getBudgetForMonth(monthStr);
    final budget = Budget(
      id: existing?.id,
      amount: amount,
      month: monthStr,
    );

    final result = await ref.read(setBudgetUseCaseProvider)(budget);
    result.fold(
      (id) async {
        await loadBudgets();
        
        // Refresh Expense list updates
        ref.read(expenseControllerProvider.notifier).loadExpenses();

        AppNotificationService.showSuccess(
          title: 'Success',
          message: 'Budget set successfully for $monthStr',
        );
      },
      (failure) {
        state = AsyncData(currentState.copyWith(isSaving: false));
        AppNotificationService.showError(
          title: 'Error',
          message: 'Failed to set budget: ${failure.message}',
        );
      },
    );
  }

  Future<void> removeBudget(int id) async {
    state = const AsyncLoading();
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
        state = AsyncError(failure.message, StackTrace.current);
        AppNotificationService.showError(
          title: 'Error',
          message: 'Failed to delete budget: ${failure.message}',
        );
      },
    );
  }
}

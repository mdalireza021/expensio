import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/app_notification_service.dart';
import '../../domain/entities/budget.dart';
import '../../domain/usecases/get_budgets_usecase.dart';
import '../../domain/usecases/set_budget_usecase.dart';
import '../../domain/usecases/delete_budget_usecase.dart';
import '../../../expense/domain/usecases/get_expenses_usecase.dart';
import '../../../expense/presentation/controllers/expense_controller.dart';

class BudgetController extends GetxController {
  final GetBudgetsUseCase getBudgetsUseCase;
  final SetBudgetUseCase setBudgetUseCase;
  final DeleteBudgetUseCase deleteBudgetUseCase;
  final GetExpensesUseCase getExpensesUseCase;

  BudgetController({
    required this.getBudgetsUseCase,
    required this.setBudgetUseCase,
    required this.deleteBudgetUseCase,
    required this.getExpensesUseCase,
  });

  final budgets = <Budget>[].obs;
  final monthlySpent = <String, double>{}.obs;
  final isLoading = false.obs;
  final isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadBudgets();
  }

  Future<void> loadBudgets() async {
    isLoading.value = true;

    // Fetch budgets
    final budgetResult = await getBudgetsUseCase();
    budgetResult.fold(
      (list) => budgets.assignAll(list),
      (failure) => AppNotificationService.showError(
        title: 'Error',
        message: 'Failed to load budgets: ${failure.message}',
      ),
    );

    // Fetch all expenses to calculate spent totals per month
    final expenseResult = await getExpensesUseCase();
    expenseResult.fold(
      (expenses) {
        final spentMap = <String, double>{};
        for (var exp in expenses) {
          final monthStr = DateFormat('yyyy-MM').format(exp.expenseDate);
          spentMap[monthStr] = (spentMap[monthStr] ?? 0.0) + exp.amount;
        }
        monthlySpent.assignAll(spentMap);
      },
      (failure) {},
    );

    isLoading.value = false;
  }

  Budget? getBudgetForMonth(String monthStr) {
    return budgets.firstWhereOrNull((b) => b.month == monthStr);
  }

  double getSpentForMonth(String monthStr) {
    return monthlySpent[monthStr] ?? 0.0;
  }

  Future<void> setBudget(double amount, String monthStr) async {
    isSaving.value = true;
    final existing = getBudgetForMonth(monthStr);
    final budget = Budget(
      id: existing?.id,
      amount: amount,
      month: monthStr,
    );

    final result = await setBudgetUseCase(budget);
    result.fold(
      (id) async {
        isSaving.value = false;
        await loadBudgets();
        // Trigger dashboard reload if active
        if (Get.isRegistered<ExpenseController>()) {
          Get.find<ExpenseController>().loadExpenses();
        }
        Get.back();
        AppNotificationService.showSuccess(
          title: 'Success',
          message: 'Budget set successfully for $monthStr',
        );
      },
      (failure) {
        isSaving.value = false;
        AppNotificationService.showError(
          title: 'Error',
          message: 'Failed to set budget: ${failure.message}',
        );
      },
    );
  }

  Future<void> removeBudget(int id) async {
    isLoading.value = true;
    final result = await deleteBudgetUseCase(id);
    result.fold(
      (success) async {
        await loadBudgets();
        if (Get.isRegistered<ExpenseController>()) {
          Get.find<ExpenseController>().loadExpenses();
        }
        AppNotificationService.showSuccess(
          title: 'Success',
          message: 'Budget deleted successfully',
        );
      },
      (failure) {
        isLoading.value = false;
        AppNotificationService.showError(
          title: 'Error',
          message: 'Failed to delete budget: ${failure.message}',
        );
      },
    );
  }
}

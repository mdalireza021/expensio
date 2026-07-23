import 'package:get/get.dart';
import '../../../../core/services/app_notification_service.dart';
import '../../../category/domain/entities/category.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/usecases/add_expense_usecase.dart';
import '../../domain/usecases/delete_expense_usecase.dart';
import '../../domain/usecases/get_expenses_usecase.dart';
import '../../domain/usecases/get_payment_methods_usecase.dart';
import '../../domain/usecases/update_expense_usecase.dart';

class ExpenseController extends GetxController {
  final GetExpensesUseCase getExpensesUseCase;
  final AddExpenseUseCase addExpenseUseCase;
  final UpdateExpenseUseCase updateExpenseUseCase;
  final DeleteExpenseUseCase deleteExpenseUseCase;
  final GetPaymentMethodsUseCase getPaymentMethodsUseCase;

  ExpenseController({
    required this.getExpensesUseCase,
    required this.addExpenseUseCase,
    required this.updateExpenseUseCase,
    required this.deleteExpenseUseCase,
    required this.getPaymentMethodsUseCase,
  });

  // State Lists
  final expenses = <Expense>[].obs;
  final paymentMethods = <PaymentMethod>[].obs;
  final categoriesList = <Category>[].obs; // To populate form dropdowns

  // Summary totals for Dashboard stats
  final todayTotal = 0.0.obs;
  final weekTotal = 0.0.obs;
  final monthTotal = 0.0.obs;
  final totalExpenses = 0.0.obs;

  // Loading States
  final isLoading = false.obs;
  final isSaving = false.obs;
  final errorMessage = ''.obs;

  // Filter States
  final searchQuery = ''.obs;
  final selectedCategoryId = RxnInt();
  final selectedPaymentMethodId = RxnInt();
  final selectedDateRange = 'All'.obs; // 'All', 'Today', 'Yesterday', 'This Week', 'Last Week', 'This Month', 'Last Month', 'Custom'
  final customStartDate = Rxn<DateTime>();
  final customEndDate = Rxn<DateTime>();

  // Sorting State
  final sortBy = 'date_desc'.obs; // 'date_desc', 'date_asc', 'amount_desc', 'amount_asc', 'title_asc', 'title_desc'

  @override
  void onInit() {
    super.onInit();
    loadAllRequiredData();
  }

  Future<void> loadAllRequiredData() async {
    isLoading.value = true;
    errorMessage.value = '';
    
    // Fetch payment methods
    final pmResult = await getPaymentMethodsUseCase();
    pmResult.fold(
      (pms) => paymentMethods.assignAll(pms),
      (failure) => errorMessage.value = failure.message,
    );

    // Initial expenses load
    await loadExpenses();
  }

  // Reload lists with current filters and sorting parameters
  Future<void> loadExpenses() async {
    isLoading.value = true;
    errorMessage.value = '';

    DateTime? start;
    DateTime? end;

    final now = DateTime.now();
    switch (selectedDateRange.value) {
      case 'Today':
        start = DateTime(now.year, now.month, now.day);
        end = DateTime(now.year, now.month, now.day, 23, 59, 59);
        break;
      case 'Yesterday':
        final yesterday = now.subtract(const Duration(days: 1));
        start = DateTime(yesterday.year, yesterday.month, yesterday.day);
        end = DateTime(yesterday.year, yesterday.month, yesterday.day, 23, 59, 59);
        break;
      case 'This Week':
        // Start of week
        final daysToSubtract = now.weekday - 1;
        final startOfWeek = now.subtract(Duration(days: daysToSubtract));
        start = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
        end = DateTime(now.year, now.month, now.day, 23, 59, 59);
        break;
      case 'Last Week':
        final daysToSubtract = now.weekday - 1 + 7;
        final startOfLastWeek = now.subtract(Duration(days: daysToSubtract));
        start = DateTime(startOfLastWeek.year, startOfLastWeek.month, startOfLastWeek.day);
        final endOfLastWeek = startOfLastWeek.add(const Duration(days: 6));
        end = DateTime(endOfLastWeek.year, endOfLastWeek.month, endOfLastWeek.day, 23, 59, 59);
        break;
      case 'This Month':
        start = DateTime(now.year, now.month, 1);
        end = DateTime(now.year, now.month, now.day, 23, 59, 59);
        break;
      case 'Last Month':
        final prevMonth = now.month == 1 ? 12 : now.month - 1;
        final prevYear = now.month == 1 ? now.year - 1 : now.year;
        start = DateTime(prevYear, prevMonth, 1);
        final lastDay = DateTime(prevYear, prevMonth + 1, 0).day;
        end = DateTime(prevYear, prevMonth, lastDay, 23, 59, 59);
        break;
      case 'Custom':
        start = customStartDate.value;
        end = customEndDate.value;
        break;
      default:
        start = null;
        end = null;
    }

    final result = await getExpensesUseCase(
      query: searchQuery.value,
      startDate: start,
      endDate: end,
      categoryId: selectedCategoryId.value,
      paymentMethodId: selectedPaymentMethodId.value,
      sortBy: sortBy.value,
    );

    result.fold(
      (success) {
        expenses.assignAll(success);
        calculateSummaryStats();
        isLoading.value = false;
      },
      (failure) {
        errorMessage.value = failure.message;
        isLoading.value = false;
      },
    );
  }

  Future<void> calculateSummaryStats() async {
    final result = await getExpensesUseCase();
    result.fold(
      (allExpenses) {
        final now = DateTime.now();
        
        // Define day boundaries
        final todayStart = DateTime(now.year, now.month, now.day);
        
        // Define week boundaries
        final daysToSubtract = now.weekday - 1;
        final startOfWeek = DateTime(now.year, now.month, now.day).subtract(Duration(days: daysToSubtract));
        
        // Define month boundaries
        final startOfMonth = DateTime(now.year, now.month, 1);

        double todaySum = 0;
        double weekSum = 0;
        double monthSum = 0;
        double totalSum = 0;

        for (var exp in allExpenses) {
          final expDate = exp.expenseDate;
          totalSum += exp.amount;
          
          if (expDate.isAfter(todayStart) || expDate.isAtSameMomentAs(todayStart)) {
            todaySum += exp.amount;
          }
          if (expDate.isAfter(startOfWeek) || expDate.isAtSameMomentAs(startOfWeek)) {
            weekSum += exp.amount;
          }
          if (expDate.isAfter(startOfMonth) || expDate.isAtSameMomentAs(startOfMonth)) {
            monthSum += exp.amount;
          }
        }

        todayTotal.value = todaySum;
        weekTotal.value = weekSum;
        monthTotal.value = monthSum;
        totalExpenses.value = totalSum;
      },
      (failure) {},
    );
  }

  // Filter setters
  void setSearchQuery(String val) {
    searchQuery.value = val;
    loadExpenses();
  }

  void setCategoryFilter(int? catId) {
    selectedCategoryId.value = catId;
    loadExpenses();
  }

  void setPaymentMethodFilter(int? pmId) {
    selectedPaymentMethodId.value = pmId;
    loadExpenses();
  }

  void setDateRangeFilter(String range) {
    selectedDateRange.value = range;
    if (range != 'Custom') {
      loadExpenses();
    }
  }

  void setCustomDateRange(DateTime start, DateTime end) {
    customStartDate.value = start;
    customEndDate.value = end;
    selectedDateRange.value = 'Custom';
    loadExpenses();
  }

  void setSortOption(String sort) {
    sortBy.value = sort;
    loadExpenses();
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedCategoryId.value = null;
    selectedPaymentMethodId.value = null;
    selectedDateRange.value = 'All';
    customStartDate.value = null;
    customEndDate.value = null;
    loadExpenses();
  }

  // CRUD Actions
  Future<void> addExpense(Expense expense) async {
    isSaving.value = true;
    final result = await addExpenseUseCase(expense);
    result.fold(
      (id) {
        isSaving.value = false;
        loadExpenses();
        Get.back();
        AppNotificationService.showSuccess(
          title: 'Success',
          message: 'Expense added successfully.',
        );
      },
      (failure) {
        isSaving.value = false;
        AppNotificationService.showError(
          title: 'Error',
          message: 'Failed to save: ${failure.message}',
        );
      },
    );
  }

  Future<void> updateExpense(Expense expense) async {
    isSaving.value = true;
    final result = await updateExpenseUseCase(expense);
    result.fold(
      (success) {
        isSaving.value = false;
        loadExpenses();
        Get.back();
        AppNotificationService.showSuccess(
          title: 'Success',
          message: 'Expense updated successfully.',
        );
      },
      (failure) {
        isSaving.value = false;
        AppNotificationService.showError(
          title: 'Error',
          message: 'Failed to update: ${failure.message}',
        );
      },
    );
  }

  Future<void> duplicateExpense(Expense expense) async {
    final duplicated = expense.copyWith(
      id: null, // clear id to create a new one
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await addExpense(duplicated);
  }

  Future<void> deleteExpense(int id) async {
    isLoading.value = true;
    final result = await deleteExpenseUseCase(id);
    result.fold(
      (success) {
        loadExpenses();
        AppNotificationService.showSuccess(
          title: 'Success',
          message: 'Expense deleted successfully.',
        );
      },
      (failure) {
        isLoading.value = false;
        AppNotificationService.showError(
          title: 'Error',
          message: 'Failed to delete: ${failure.message}',
        );
      },
    );
  }
}

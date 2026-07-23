import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/services/app_notification_service.dart';
import '../../../category/domain/entities/category.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/payment_method.dart';
import '../providers/expense_providers.dart';

part 'expense_controller.g.dart';

class ExpenseState {
  final List<Expense> expenses;
  final List<PaymentMethod> paymentMethods;
  final List<Category> categoriesList;

  final double todayTotal;
  final double weekTotal;
  final double monthTotal;
  final double totalExpenses;

  final bool isLoading;
  final bool isSaving;
  final String errorMessage;

  final String searchQuery;
  final int? selectedCategoryId;
  final int? selectedPaymentMethodId;
  final String selectedDateRange; // 'All', 'Today', 'Yesterday', 'This Week', 'Last Week', 'This Month', 'Last Month', 'Custom'
  final DateTime? customStartDate;
  final DateTime? customEndDate;
  final String sortBy; // 'date_desc', 'date_asc', 'amount_desc', 'amount_asc', 'title_asc', 'title_desc'

  ExpenseState({
    this.expenses = const [],
    this.paymentMethods = const [],
    this.categoriesList = const [],
    this.todayTotal = 0.0,
    this.weekTotal = 0.0,
    this.monthTotal = 0.0,
    this.totalExpenses = 0.0,
    this.isLoading = false,
    this.isSaving = false,
    this.errorMessage = '',
    this.searchQuery = '',
    this.selectedCategoryId,
    this.selectedPaymentMethodId,
    this.selectedDateRange = 'All',
    this.customStartDate,
    this.customEndDate,
    this.sortBy = 'date_desc',
  });

  ExpenseState copyWith({
    List<Expense>? expenses,
    List<PaymentMethod>? paymentMethods,
    List<Category>? categoriesList,
    double? todayTotal,
    double? weekTotal,
    double? monthTotal,
    double? totalExpenses,
    bool? isLoading,
    bool? isSaving,
    String? errorMessage,
    String? searchQuery,
    int? selectedCategoryId,
    int? selectedPaymentMethodId,
    String? selectedDateRange,
    DateTime? customStartDate,
    DateTime? customEndDate,
    String? sortBy,
    bool clearCategoryId = false,
    bool clearPaymentMethodId = false,
    bool clearStartDate = false,
    bool clearEndDate = false,
  }) {
    return ExpenseState(
      expenses: expenses ?? this.expenses,
      paymentMethods: paymentMethods ?? this.paymentMethods,
      categoriesList: categoriesList ?? this.categoriesList,
      todayTotal: todayTotal ?? this.todayTotal,
      weekTotal: weekTotal ?? this.weekTotal,
      monthTotal: monthTotal ?? this.monthTotal,
      totalExpenses: totalExpenses ?? this.totalExpenses,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage ?? this.errorMessage,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategoryId: clearCategoryId ? null : (selectedCategoryId ?? this.selectedCategoryId),
      selectedPaymentMethodId: clearPaymentMethodId ? null : (selectedPaymentMethodId ?? this.selectedPaymentMethodId),
      selectedDateRange: selectedDateRange ?? this.selectedDateRange,
      customStartDate: clearStartDate ? null : (customStartDate ?? this.customStartDate),
      customEndDate: clearEndDate ? null : (customEndDate ?? this.customEndDate),
      sortBy: sortBy ?? this.sortBy,
    );
  }
}

@riverpod
class ExpenseController extends _$ExpenseController {
  @override
  ExpenseState build() {
    Future.microtask(() => loadAllRequiredData());
    return ExpenseState(isLoading: true);
  }

  Future<void> loadAllRequiredData() async {
    state = state.copyWith(isLoading: true, errorMessage: '');

    // Fetch payment methods
    final pmResult = await ref.read(getPaymentMethodsUseCaseProvider)();
    List<PaymentMethod> pmsList = [];
    pmResult.fold(
      (pms) => pmsList = pms,
      (failure) {
        state = state.copyWith(isLoading: false, errorMessage: failure.message);
        return;
      },
    );

    state = state.copyWith(paymentMethods: pmsList);
    await loadExpenses();
  }

  Future<void> loadExpenses() async {
    state = state.copyWith(isLoading: true, errorMessage: '');

    DateTime? start;
    DateTime? end;

    final now = DateTime.now();
    switch (state.selectedDateRange) {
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
        start = state.customStartDate;
        end = state.customEndDate;
        break;
      default:
        start = null;
        end = null;
    }

    final result = await ref.read(getExpensesUseCaseProvider)(
      query: state.searchQuery,
      startDate: start,
      endDate: end,
      categoryId: state.selectedCategoryId,
      paymentMethodId: state.selectedPaymentMethodId,
      sortBy: state.sortBy,
    );

    result.fold(
      (success) {
        state = state.copyWith(
          expenses: success,
          isLoading: false,
        );
        calculateSummaryStats();
      },
      (failure) {
        state = state.copyWith(
          errorMessage: failure.message,
          isLoading: false,
        );
      },
    );
  }

  Future<void> calculateSummaryStats() async {
    final result = await ref.read(getExpensesUseCaseProvider)();
    result.fold(
      (allExpenses) {
        final now = DateTime.now();
        final todayStart = DateTime(now.year, now.month, now.day);
        final daysToSubtract = now.weekday - 1;
        final startOfWeek = DateTime(now.year, now.month, now.day).subtract(Duration(days: daysToSubtract));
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

        state = state.copyWith(
          todayTotal: todaySum,
          weekTotal: weekSum,
          monthTotal: monthSum,
          totalExpenses: totalSum,
        );
      },
      (failure) {},
    );
  }

  void setSearchQuery(String val) {
    state = state.copyWith(searchQuery: val);
    loadExpenses();
  }

  void setCategoryFilter(int? catId) {
    state = state.copyWith(
      selectedCategoryId: catId,
      clearCategoryId: catId == null,
    );
    loadExpenses();
  }

  void setPaymentMethodFilter(int? pmId) {
    state = state.copyWith(
      selectedPaymentMethodId: pmId,
      clearPaymentMethodId: pmId == null,
    );
    loadExpenses();
  }

  void setDateRangeFilter(String range) {
    state = state.copyWith(selectedDateRange: range);
    if (range != 'Custom') {
      loadExpenses();
    }
  }

  void setCustomDateRange(DateTime start, DateTime end) {
    state = state.copyWith(
      customStartDate: start,
      customEndDate: end,
      selectedDateRange: 'Custom',
      clearStartDate: false,
      clearEndDate: false,
    );
    loadExpenses();
  }

  void setSortOption(String sort) {
    state = state.copyWith(sortBy: sort);
    loadExpenses();
  }

  void clearFilters() {
    state = state.copyWith(
      searchQuery: '',
      clearCategoryId: true,
      clearPaymentMethodId: true,
      selectedDateRange: 'All',
      clearStartDate: true,
      clearEndDate: true,
    );
    loadExpenses();
  }

  Future<bool> addExpense(Expense expense) async {
    state = state.copyWith(isSaving: true);
    final result = await ref.read(addExpenseUseCaseProvider)(expense);
    return result.fold(
      (id) {
        state = state.copyWith(isSaving: false);
        loadExpenses();
        AppNotificationService.showSuccess(
          title: 'Success',
          message: 'Expense added successfully.',
        );
        return true;
      },
      (failure) {
        state = state.copyWith(isSaving: false);
        AppNotificationService.showError(
          title: 'Error',
          message: 'Failed to save: ${failure.message}',
        );
        return false;
      },
    );
  }

  Future<bool> updateExpense(Expense expense) async {
    state = state.copyWith(isSaving: true);
    final result = await ref.read(updateExpenseUseCaseProvider)(expense);
    return result.fold(
      (success) {
        state = state.copyWith(isSaving: false);
        loadExpenses();
        AppNotificationService.showSuccess(
          title: 'Success',
          message: 'Expense updated successfully.',
        );
        return true;
      },
      (failure) {
        state = state.copyWith(isSaving: false);
        AppNotificationService.showError(
          title: 'Error',
          message: 'Failed to update: ${failure.message}',
        );
        return false;
      },
    );
  }

  Future<void> duplicateExpense(Expense expense) async {
    final duplicated = expense.copyWith(
      id: null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await addExpense(duplicated);
  }

  Future<void> deleteExpense(int id) async {
    state = state.copyWith(isLoading: true);
    final result = await ref.read(deleteExpenseUseCaseProvider)(id);
    result.fold(
      (success) {
        loadExpenses();
        AppNotificationService.showSuccess(
          title: 'Success',
          message: 'Expense deleted successfully.',
        );
      },
      (failure) {
        state = state.copyWith(isLoading: false);
        AppNotificationService.showError(
          title: 'Error',
          message: 'Failed to delete: ${failure.message}',
        );
      },
    );
  }
}

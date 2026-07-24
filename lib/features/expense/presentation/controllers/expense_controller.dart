import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/services/app_notification_service.dart';
import '../../../category/domain/entities/category.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/payment_method.dart';
import '../../providers/expense_providers.dart';

part 'expense_controller.g.dart';

class ExpenseState {
  final List<Expense> expenses;
  final List<PaymentMethod> paymentMethods;
  final List<Category> categoriesList;

  final double todayTotal;
  final double weekTotal;
  final double monthTotal;
  final double totalExpenses;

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
  FutureOr<ExpenseState> build() async {
    return await _fetchInitialState();
  }

  Future<ExpenseState> _fetchInitialState() async {
    final pmResult = await ref.read(getPaymentMethodsUseCaseProvider)();
    List<PaymentMethod> pmsList = [];
    pmResult.fold(
      (pms) => pmsList = pms,
      (failure) => AppNotificationService.showError(
        title: 'Error',
        message: 'Failed to load payment methods: ${failure.message}',
      ),
    );

    final defaultState = ExpenseState(paymentMethods: pmsList);
    return await _fetchExpensesWithState(defaultState);
  }

  Future<ExpenseState> _fetchExpensesWithState(ExpenseState currentState) async {
    DateTime? start;
    DateTime? end;

    final now = DateTime.now();
    switch (currentState.selectedDateRange) {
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
        start = currentState.customStartDate;
        end = currentState.customEndDate;
        break;
      default:
        start = null;
        end = null;
    }

    final result = await ref.read(getExpensesUseCaseProvider)(
      query: currentState.searchQuery,
      startDate: start,
      endDate: end,
      categoryId: currentState.selectedCategoryId,
      paymentMethodId: currentState.selectedPaymentMethodId,
      sortBy: currentState.sortBy,
    );

    ExpenseState updatedState = currentState;

    result.fold(
      (success) {
        updatedState = currentState.copyWith(
          expenses: success,
          errorMessage: '',
        );
      },
      (failure) {
        updatedState = currentState.copyWith(
          errorMessage: failure.message,
        );
      },
    );

    // Calculate Summary Stats
    final allResult = await ref.read(getExpensesUseCaseProvider)();
    updatedState = allResult.fold(
      (allExpenses) {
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

        return updatedState.copyWith(
          todayTotal: todaySum,
          weekTotal: weekSum,
          monthTotal: monthSum,
          totalExpenses: totalSum,
        );
      },
      (_) => updatedState,
    );

    return updatedState;
  }

  Future<void> loadExpenses() async {
    final currentState = state.valueOrNull ?? ExpenseState();
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchExpensesWithState(currentState));
  }

  Future<void> setSearchQuery(String val) async {
    final currentState = state.valueOrNull ?? ExpenseState();
    final updated = currentState.copyWith(searchQuery: val);
    state = AsyncData(updated);
    state = await AsyncValue.guard(() => _fetchExpensesWithState(updated));
  }

  Future<void> setCategoryFilter(int? catId) async {
    final currentState = state.valueOrNull ?? ExpenseState();
    final updated = currentState.copyWith(
      selectedCategoryId: catId,
      clearCategoryId: catId == null,
    );
    state = AsyncData(updated);
    state = await AsyncValue.guard(() => _fetchExpensesWithState(updated));
  }

  Future<void> setPaymentMethodFilter(int? pmId) async {
    final currentState = state.valueOrNull ?? ExpenseState();
    final updated = currentState.copyWith(
      selectedPaymentMethodId: pmId,
      clearPaymentMethodId: pmId == null,
    );
    state = AsyncData(updated);
    state = await AsyncValue.guard(() => _fetchExpensesWithState(updated));
  }

  Future<void> setDateRangeFilter(String range) async {
    final currentState = state.valueOrNull ?? ExpenseState();
    final updated = currentState.copyWith(selectedDateRange: range);
    state = AsyncData(updated);
    if (range != 'Custom') {
      state = await AsyncValue.guard(() => _fetchExpensesWithState(updated));
    }
  }

  Future<void> setCustomDateRange(DateTime start, DateTime end) async {
    final currentState = state.valueOrNull ?? ExpenseState();
    final updated = currentState.copyWith(
      customStartDate: start,
      customEndDate: end,
      selectedDateRange: 'Custom',
      clearStartDate: false,
      clearEndDate: false,
    );
    state = AsyncData(updated);
    state = await AsyncValue.guard(() => _fetchExpensesWithState(updated));
  }

  Future<void> setSortOption(String sort) async {
    final currentState = state.valueOrNull ?? ExpenseState();
    final updated = currentState.copyWith(sortBy: sort);
    state = AsyncData(updated);
    state = await AsyncValue.guard(() => _fetchExpensesWithState(updated));
  }

  Future<void> clearFilters() async {
    final currentState = state.valueOrNull ?? ExpenseState();
    final updated = currentState.copyWith(
      searchQuery: '',
      clearCategoryId: true,
      clearPaymentMethodId: true,
      selectedDateRange: 'All',
      clearStartDate: true,
      clearEndDate: true,
    );
    state = AsyncData(updated);
    state = await AsyncValue.guard(() => _fetchExpensesWithState(updated));
  }

  Future<bool> addExpense(Expense expense) async {
    final currentState = state.valueOrNull ?? ExpenseState();
    state = AsyncData(currentState.copyWith(isSaving: true));
    final result = await ref.read(addExpenseUseCaseProvider)(expense);
    return result.fold(
      (id) async {
        state = await AsyncValue.guard(() => _fetchExpensesWithState(currentState.copyWith(isSaving: false)));
        AppNotificationService.showSuccess(
          title: 'Success',
          message: 'Expense added successfully.',
        );
        return true;
      },
      (failure) {
        state = AsyncData(currentState.copyWith(isSaving: false));
        AppNotificationService.showError(
          title: 'Error',
          message: 'Failed to save: ${failure.message}',
        );
        return false;
      },
    );
  }

  Future<bool> updateExpense(Expense expense) async {
    final currentState = state.valueOrNull ?? ExpenseState();
    state = AsyncData(currentState.copyWith(isSaving: true));
    final result = await ref.read(updateExpenseUseCaseProvider)(expense);
    return result.fold(
      (success) async {
        state = await AsyncValue.guard(() => _fetchExpensesWithState(currentState.copyWith(isSaving: false)));
        AppNotificationService.showSuccess(
          title: 'Success',
          message: 'Expense updated successfully.',
        );
        return true;
      },
      (failure) {
        state = AsyncData(currentState.copyWith(isSaving: false));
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
    final currentState = state.valueOrNull ?? ExpenseState();
    state = const AsyncLoading();
    final result = await ref.read(deleteExpenseUseCaseProvider)(id);
    result.fold(
      (success) async {
        state = await AsyncValue.guard(() => _fetchExpensesWithState(currentState));
        AppNotificationService.showSuccess(
          title: 'Success',
          message: 'Expense deleted successfully.',
        );
      },
      (failure) {
        state = AsyncError(failure.message, StackTrace.current);
        AppNotificationService.showError(
          title: 'Error',
          message: 'Failed to delete: ${failure.message}',
        );
      },
    );
  }
}

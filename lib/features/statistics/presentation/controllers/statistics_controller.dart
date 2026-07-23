import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/services/app_notification_service.dart';
import '../../../category/domain/entities/category.dart';
import '../../../expense/domain/entities/expense.dart';
import '../../../expense/presentation/providers/expense_providers.dart';

part 'statistics_controller.g.dart';

class StatisticsState {
  final bool isLoading;
  final List<Expense> monthlyExpenses;
  final double totalSpent;
  final double averageDaily;
  final Map<Category, double> categoryTotals;
  final List<double> weeklyDayTotals;

  StatisticsState({
    this.isLoading = false,
    this.monthlyExpenses = const [],
    this.totalSpent = 0.0,
    this.averageDaily = 0.0,
    this.categoryTotals = const {},
    this.weeklyDayTotals = const [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
  });

  StatisticsState copyWith({
    bool? isLoading,
    List<Expense>? monthlyExpenses,
    double? totalSpent,
    double? averageDaily,
    Map<Category, double>? categoryTotals,
    List<double>? weeklyDayTotals,
  }) {
    return StatisticsState(
      isLoading: isLoading ?? this.isLoading,
      monthlyExpenses: monthlyExpenses ?? this.monthlyExpenses,
      totalSpent: totalSpent ?? this.totalSpent,
      averageDaily: averageDaily ?? this.averageDaily,
      categoryTotals: categoryTotals ?? this.categoryTotals,
      weeklyDayTotals: weeklyDayTotals ?? this.weeklyDayTotals,
    );
  }
}

@riverpod
class StatisticsController extends _$StatisticsController {
  @override
  StatisticsState build() {
    Future.microtask(() => loadStatistics());
    return StatisticsState(isLoading: true);
  }

  Future<void> loadStatistics() async {
    state = state.copyWith(isLoading: true);

    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    final result = await ref.read(getExpensesUseCaseProvider)(
      startDate: startOfMonth,
      endDate: endOfMonth,
    );

    result.fold(
      (expenses) {
        state = state.copyWith(
          monthlyExpenses: expenses,
          isLoading: false,
        );
        _calculateStats(expenses, now);
      },
      (failure) {
        state = state.copyWith(isLoading: false);
        AppNotificationService.showError(
          title: 'Error',
          message: 'Failed to load statistics: ${failure.message}',
        );
      },
    );
  }

  void _calculateStats(List<Expense> expenses, DateTime now) {
    double total = 0.0;
    final Map<Category, double> catSums = {};
    final List<double> daySums = List.filled(7, 0.0);

    final daysToSubtract = now.weekday - 1;
    final startOfWeek = DateTime(now.year, now.month, now.day).subtract(Duration(days: daysToSubtract));
    final endOfWeek = startOfWeek.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));

    for (var exp in expenses) {
      total += exp.amount;

      Category? matchedCat;
      for (var cat in catSums.keys) {
        if (cat.id == exp.category.id || cat.name == exp.category.name) {
          matchedCat = cat;
          break;
        }
      }
      if (matchedCat != null) {
        catSums[matchedCat] = catSums[matchedCat]! + exp.amount;
      } else {
        catSums[exp.category] = exp.amount;
      }

      final date = exp.expenseDate;
      if ((date.isAfter(startOfWeek) || date.isAtSameMomentAs(startOfWeek)) &&
          (date.isBefore(endOfWeek) || date.isAtSameMomentAs(endOfWeek))) {
        final idx = date.weekday - 1;
        if (idx >= 0 && idx < 7) {
          daySums[idx] += exp.amount;
        }
      }
    }

    final currentDay = now.day;
    final avg = currentDay > 0 ? total / currentDay : total;

    final sortedCatSums = Map.fromEntries(
      catSums.entries.toList()..sort((e1, e2) => e2.value.compareTo(e1.value)),
    );

    state = state.copyWith(
      totalSpent: total,
      averageDaily: avg,
      categoryTotals: sortedCatSums,
      weeklyDayTotals: daySums,
    );
  }
}

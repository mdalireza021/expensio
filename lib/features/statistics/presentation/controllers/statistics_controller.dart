import 'package:get/get.dart';
import '../../../../core/services/app_notification_service.dart';
import '../../../category/domain/entities/category.dart';
import '../../../expense/domain/entities/expense.dart';
import '../../../expense/domain/usecases/get_expenses_usecase.dart';

class StatisticsController extends GetxController {
  final GetExpensesUseCase getExpensesUseCase;

  StatisticsController({required this.getExpensesUseCase});

  final isLoading = false.obs;
  final monthlyExpenses = <Expense>[].obs;

  // Stats summaries
  final totalSpent = 0.0.obs;
  final averageDaily = 0.0.obs;

  // Category wise totals
  final categoryTotals = <Category, double>{}.obs;

  // Weekly day totals (Mon-Sun)
  final weeklyDayTotals = <double>[0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0].obs;

  @override
  void onInit() {
    super.onInit();
    loadStatistics();
  }

  Future<void> loadStatistics() async {
    isLoading.value = true;

    final now = DateTime.now();
    // Fetch expenses for the current month
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    final result = await getExpensesUseCase(
      startDate: startOfMonth,
      endDate: endOfMonth,
    );

    result.fold(
      (expenses) {
        monthlyExpenses.assignAll(expenses);
        _calculateStats(expenses, now);
        isLoading.value = false;
      },
      (failure) {
        isLoading.value = false;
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

    // Initialize weekly chart values (Mon-Sun)
    // Mon is index 0, Sun is index 6
    final List<double> daySums = List.filled(7, 0.0);

    // Current week boundaries
    final daysToSubtract = now.weekday - 1;
    final startOfWeek = DateTime(now.year, now.month, now.day).subtract(Duration(days: daysToSubtract));
    final endOfWeek = startOfWeek.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));

    for (var exp in expenses) {
      total += exp.amount;

      // Group by Category (compare by ID or Name)
      // Category is an entity, we can match by name or ID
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

      // Group by Day of Week for Weekly Chart
      final date = exp.expenseDate;
      if ((date.isAfter(startOfWeek) || date.isAtSameMomentAs(startOfWeek)) &&
          (date.isBefore(endOfWeek) || date.isAtSameMomentAs(endOfWeek))) {
        // weekday is 1-7 (Mon-Sun), convert to 0-6 index
        final idx = date.weekday - 1;
        if (idx >= 0 && idx < 7) {
          daySums[idx] += exp.amount;
        }
      }
    }

    totalSpent.value = total;

    // Daily average based on current days elapsed in the month
    final currentDay = now.day;
    averageDaily.value = currentDay > 0 ? total / currentDay : total;

    // Sort category totals desc
    final sortedCatSums = Map.fromEntries(
      catSums.entries.toList()..sort((e1, e2) => e2.value.compareTo(e1.value)),
    );

    categoryTotals.assignAll(sortedCatSums);
    weeklyDayTotals.assignAll(daySums);
  }
}

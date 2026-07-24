import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../domain/entities/budget.dart';
import '../controllers/budget_controller.dart';
import '../widgets/budget_form_dialog.dart';

class BudgetListPage extends ConsumerWidget {
  const BudgetListPage({super.key});

  void _showBudgetDialog(BuildContext context, {Budget? budget}) {
    showDialog(
      context: context,
      builder: (context) => BudgetFormDialog(budget: budget),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, Budget budget) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        title: const Text('Delete Budget', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to delete the budget for ${DateFormat('MMMM yyyy').format(DateFormat('yyyy-MM').parse(budget.month))}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              if (budget.id != null) {
                ref.read(budgetControllerProvider.notifier).removeBudget(budget.id!);
              }
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final budgetState = ref.watch(budgetControllerProvider);
    final controller = ref.read(budgetControllerProvider.notifier);

    final isLoading = budgetState.isLoading;
    final budgets = budgetState.valueOrNull?.budgets ?? const [];

    return Scaffold(
      appBar: const CustomAppBar(title: 'Monthly Budgets'),
      body: SafeArea(
        child: () {
          if (isLoading && budgets.isEmpty) {
            return const LoadingWidget(message: 'Loading budgets...');
          }

          if (budgets.isEmpty) {
            return EmptyWidget(
              title: 'No Budgets Set',
              description: 'Track your spending limit per month by adding a monthly budget.',
              action: ElevatedButton(
                onPressed: () => _showBudgetDialog(context),
                child: const Text('Set Budget'),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: controller.loadBudgets,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              itemCount: budgets.length,
              itemBuilder: (context, index) {
                final budget = budgets[index];
                final spent = controller.getSpentForMonth(budget.month);
                final limit = budget.amount;
                final remaining = limit - spent;
                final percent = limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0;

                final date = DateFormat('yyyy-MM').parse(budget.month);
                final monthName = DateFormat('MMMM yyyy').format(date);

                // Progress Bar Color Logic
                Color progressColor = AppColors.success;
                if (spent > limit) {
                  progressColor = AppColors.error;
                } else if (spent >= limit * 0.8) {
                  progressColor = AppColors.accent; // Orange warning
                }

                return Card(
                  key: ValueKey(budget.id),
                  margin: const EdgeInsets.only(bottom: 16),
                  color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isDark ? AppColors.borderDark : AppColors.borderLight,
                      width: 1,
                    ),
                  ),
                  elevation: 0,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _showBudgetDialog(context, budget: budget),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                monthName,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit_rounded, size: 20),
                                    onPressed: () => _showBudgetDialog(context, budget: budget),
                                    tooltip: 'Edit Budget',
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                  ),
                                  const SizedBox(width: 12),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                                    onPressed: () => _confirmDelete(context, ref, budget),
                                    tooltip: 'Delete Budget',
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    color: AppColors.error,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Spent: ${CurrencyFormatter.format(spent)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: spent > limit
                                      ? AppColors.error
                                      : isDark
                                          ? AppColors.textSecondaryDark
                                          : AppColors.textSecondaryLight,
                                ),
                              ),
                              Text(
                                'Budget: ${CurrencyFormatter.format(limit)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: percent,
                              minHeight: 8,
                              backgroundColor: isDark
                                  ? AppColors.borderDark.withValues(alpha: 0.5)
                                  : AppColors.borderLight.withValues(alpha: 0.5),
                              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                remaining >= 0
                                    ? 'Remaining: ${CurrencyFormatter.format(remaining)}'
                                    : 'Over budget: ${CurrencyFormatter.format(remaining.abs())}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: remaining >= 0
                                      ? AppColors.success
                                      : AppColors.error,
                                ),
                              ),
                              Text(
                                '${(percent * 100).toStringAsFixed(0)}% used',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        }(),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showBudgetDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Budget'),
      ),
    );
  }
}

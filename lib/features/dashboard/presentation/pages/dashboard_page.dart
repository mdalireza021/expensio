import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/search_field.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../category/presentation/controllers/category_controller.dart';
import '../../../expense/presentation/controllers/expense_controller.dart';
import '../../../expense/domain/entities/expense.dart';
import '../../../budget/presentation/controllers/budget_controller.dart';
import '../../../settings/presentation/controllers/profile_controller.dart';
import '../../../../core/services/notification_service.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(notificationServiceProvider).checkTerminatedNotificationLaunch();
    });

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final expenseStateAsync = ref.watch(expenseControllerProvider);
    final expenseState = expenseStateAsync.valueOrNull ?? ExpenseState();
    final profileState = ref.watch(profileControllerProvider);

    final expenseController = ref.read(expenseControllerProvider.notifier);
    final budgetController = ref.read(budgetControllerProvider.notifier);
    final categoryController = ref.read(categoryControllerProvider.notifier);

    final name = profileState.profile?.fullName ?? 'Expensio User';
    final displayName = name.trim().isEmpty ? 'Expensio User' : name;

    final currentMonthStr = DateFormat('yyyy-MM').format(DateTime.now());
    final budgetObj = budgetController.getBudgetForMonth(currentMonthStr);
    final monthlyBudget = budgetObj?.amount ?? 5000.0;
    final totalSpent = expenseState.monthTotal;
    final remaining = monthlyBudget - totalSpent;
    final percent = (totalSpent / monthlyBudget).clamp(0.0, 1.0);
    final hasBudgetSet = budgetObj != null;

    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;

    final todayCard = _buildSmallStatsCard(
      theme,
      isDark,
      title: 'Today',
      amount: expenseState.todayTotal,
      color: AppColors.primary,
    );

    final weekCard = _buildSmallStatsCard(
      theme,
      isDark,
      title: 'This Week',
      amount: expenseState.weekTotal,
      color: AppColors.secondary,
    );

    final monthCard = _buildSmallStatsCard(
      theme,
      isDark,
      title: 'This Month',
      amount: expenseState.monthTotal,
      color: AppColors.accent,
    );

    final showLoading = expenseStateAsync.isLoading && expenseState.expenses.isEmpty;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await expenseController.loadExpenses();
            await categoryController.loadCategories();
            await budgetController.loadBudgets();
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // 1. Top Header Area
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome back,',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                            ),
                          ),
                          Text(
                            displayName,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.bar_chart_rounded),
                            onPressed: () => context.push('/statistics'),
                            tooltip: 'Statistics',
                          ),
                          IconButton(
                            icon: const Icon(Icons.settings_rounded),
                            onPressed: () => context.push('/settings'),
                            tooltip: 'Settings',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // 2. Main Balance Overview Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: GestureDetector(
                    onTap: () => context.push('/budgets'),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isDark
                              ? [AppColors.surfaceDark, AppColors.borderDark]
                              : [AppColors.primary, AppColors.primaryDark],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: isDark
                                ? Colors.black.withValues(alpha: 0.3)
                                : theme.colorScheme.primary.withValues(alpha: 0.2),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                remaining >= 0 ? 'Monthly Budget Remaining' : 'Over Monthly Budget',
                                style: TextStyle(
                                  color: isDark ? AppColors.textSecondaryDark : Colors.white.withValues(alpha: 0.8),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Icon(
                                  Icons.edit_rounded,
                                  size: 16,
                                  color: isDark ? AppColors.textSecondaryDark : Colors.white.withValues(alpha: 0.8),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            CurrencyFormatter.format(remaining),
                            style: TextStyle(
                              color: remaining >= 0
                                  ? Colors.white
                                  : isDark
                                      ? AppColors.error
                                      : const Color(0xFFFFB3B3),
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Spent: ${CurrencyFormatter.format(totalSpent)}',
                                style: TextStyle(
                                  color: isDark ? AppColors.textPrimaryDark : Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                hasBudgetSet
                                    ? 'Budget: ${CurrencyFormatter.format(monthlyBudget)}'
                                    : 'Default Budget: ${CurrencyFormatter.format(monthlyBudget)}',
                                style: TextStyle(
                                  color: isDark ? AppColors.textSecondaryDark : Colors.white.withValues(alpha: 0.8),
                                  fontSize: 12,
                                  fontStyle: hasBudgetSet ? FontStyle.normal : FontStyle.italic,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: percent,
                              minHeight: 6,
                              backgroundColor: Colors.white.withValues(alpha: 0.2),
                              color: remaining < 0
                                  ? AppColors.error
                                  : isDark
                                      ? theme.colorScheme.primary
                                      : Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // 3. Short Stats summary blocks
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: isPortrait
                      ? Column(
                          children: [
                            Row(
                              children: [
                                Expanded(child: todayCard),
                                const SizedBox(width: 12),
                                Expanded(child: weekCard),
                              ],
                            ),
                            const SizedBox(height: 12),
                            monthCard,
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(child: todayCard),
                            const SizedBox(width: 12),
                            Expanded(child: weekCard),
                            const SizedBox(width: 12),
                            Expanded(child: monthCard),
                          ],
                        ),
                ),
              ),

              // 4. Quick Action Tiles
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildQuickActionBtn(
                        theme,
                        isDark,
                        icon: Icons.add_circle_outline_rounded,
                        label: 'Add Expense',
                        onTap: () => context.push('/expense-form'),
                      ),
                      _buildQuickActionBtn(
                        theme,
                        isDark,
                        icon: Icons.grid_view_rounded,
                        label: 'Categories',
                        onTap: () => context.push('/categories'),
                      ),
                      _buildQuickActionBtn(
                        theme,
                        isDark,
                        icon: Icons.pie_chart_outline_rounded,
                        label: 'Statistics',
                        onTap: () => context.push('/statistics'),
                      ),
                      _buildQuickActionBtn(
                        theme,
                        isDark,
                        icon: Icons.settings_outlined,
                        label: 'Settings',
                        onTap: () => context.push('/settings'),
                      ),
                    ],
                  ),
                ),
              ),

              // 5. Search, Filter & Sort Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(left: 20, right: 20, top: 24, bottom: 8),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: SearchField(
                              onChanged: expenseController.setSearchQuery,
                              hintText: 'Search title, category, note...',
                            ),
                          ),
                          const SizedBox(width: 10),
                          GestureDetector(
                            onTap: () => _showSortBottomSheet(context, ref),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                                  width: 1,
                                ),
                              ),
                              child: Icon(
                                Icons.tune_rounded,
                                color: expenseState.sortBy != 'date_desc'
                                    ? theme.colorScheme.primary
                                    : (isDark ? Colors.white : Colors.black),
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildHorizontalFilters(context, ref),
                    ],
                  ),
                ),
              ),

              // 6. Transactions Feed Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Transactions Feed',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.2,
                        ),
                      ),
                      Text(
                        '${expenseState.expenses.length} items',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 7. Recent Transactions List
              () {
                if (showLoading) {
                  return const SliverFillRemaining(
                    child: LoadingWidget(message: 'Loading transaction feed...'),
                  );
                }

                if (expenseState.errorMessage.isNotEmpty) {
                  return SliverFillRemaining(
                    child: AppErrorWidget(
                      errorMessage: expenseState.errorMessage,
                      onRetry: expenseController.loadExpenses,
                    ),
                  );
                }

                if (expenseState.expenses.isEmpty) {
                  return const SliverFillRemaining(
                    child: EmptyWidget(
                      title: 'No Expenses Found',
                      description: 'Try adjusting filters or tap Add Expense.',
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.only(left: 20, right: 20, bottom: 40),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final expense = expenseState.expenses[index];
                        return _buildExpenseListItem(context, expense, theme, isDark);
                      },
                      childCount: expenseState.expenses.length,
                    ),
                  ),
                );
              }(),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () => context.push('/expense-form'),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }

  Widget _buildSmallStatsCard(
    ThemeData theme,
    bool isDark, {
    required String title,
    required double amount,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(
                title,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              CurrencyFormatter.format(amount),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionBtn(
    ThemeData theme,
    bool isDark, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
              shape: BoxShape.circle,
              border: Border.all(
                color: isDark ? AppColors.borderDark : AppColors.borderLight,
              ),
            ),
            child: Icon(icon, color: theme.colorScheme.primary, size: 22),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              fontWeight: FontWeight.bold,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontalFilters(BuildContext context, WidgetRef ref) {
    final dateRanges = ['All', 'Today', 'Yesterday', 'This Week', 'This Month'];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final expenseState = ref.watch(expenseControllerProvider).valueOrNull ?? ExpenseState();
    final expenseController = ref.read(expenseControllerProvider.notifier);
    final categoriesState = ref.watch(categoryControllerProvider);
    final categories = categoriesState.valueOrNull ?? [];

    final hasFilters = expenseState.selectedCategoryId != null ||
        expenseState.selectedPaymentMethodId != null ||
        expenseState.selectedDateRange != 'All';

    final catName = expenseState.selectedCategoryId != null
        ? categories.firstWhere((c) => c.id == expenseState.selectedCategoryId, orElse: () => categories.first).name
        : 'Category';

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          if (hasFilters) ...[
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: ActionChip(
                elevation: 0,
                backgroundColor: AppColors.error.withValues(alpha: 0.15),
                side: BorderSide.none,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                label: const Text('Clear', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
                onPressed: expenseController.clearFilters,
              ),
            ),
          ],
          ...dateRanges.map((range) {
            final isSelected = expenseState.selectedDateRange == range;
            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: ChoiceChip(
                label: Text(range),
                selected: isSelected,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
                side: BorderSide(
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : (isDark ? AppColors.borderDark : AppColors.borderLight),
                ),
                backgroundColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                onSelected: (selected) {
                  if (selected) expenseController.setDateRangeFilter(range);
                },
              ),
            );
          }),
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(catName),
              selected: expenseState.selectedCategoryId != null,
              labelStyle: TextStyle(
                color: expenseState.selectedCategoryId != null ? Colors.white : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              side: BorderSide(
                color: expenseState.selectedCategoryId != null
                    ? Theme.of(context).colorScheme.primary
                    : (isDark ? AppColors.borderDark : AppColors.borderLight),
              ),
              backgroundColor: Colors.transparent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              onSelected: (selected) {
                _showCategoryFilterSheet(context, ref);
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showCategoryFilterSheet(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final expenseController = ref.read(expenseControllerProvider.notifier);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Consumer(
          builder: (context, ref, child) {
            final categoriesState = ref.watch(categoryControllerProvider);
            final categories = categoriesState.valueOrNull ?? [];
            final expenseState = ref.watch(expenseControllerProvider).valueOrNull ?? ExpenseState();

            return Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              padding: const EdgeInsets.only(left: 20, right: 20, top: 24, bottom: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Filter by Category',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      if (expenseState.selectedCategoryId != null)
                        TextButton(
                          onPressed: () {
                            expenseController.setCategoryFilter(null);
                            Navigator.of(context).pop();
                          },
                          child: const Text('Clear', style: TextStyle(color: AppColors.error)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Flexible(
                    child: categories.isEmpty
                        ? const Text('No categories available.')
                        : GridView.builder(
                            shrinkWrap: true,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 12,
                              childAspectRatio: 0.85,
                            ),
                            itemCount: categories.length,
                            itemBuilder: (context, idx) {
                              final cat = categories[idx];
                              final isSelected = expenseState.selectedCategoryId == cat.id;

                              return GestureDetector(
                                onTap: () {
                                  expenseController.setCategoryFilter(cat.id);
                                  Navigator.of(context).pop();
                                },
                                child: Column(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Color(cat.colorValue).withValues(alpha: 0.15),
                                        shape: BoxShape.circle,
                                        border: isSelected ? Border.all(color: Color(cat.colorValue), width: 2) : null,
                                      ),
                                      child: Icon(
                                        IconData(cat.iconCode, fontFamily: 'MaterialIcons'),
                                        color: Color(cat.colorValue),
                                        size: 24,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      cat.name,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showSortBottomSheet(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final expenseController = ref.read(expenseControllerProvider.notifier);

    final options = [
      {'label': 'Newest Date First', 'value': 'date_desc'},
      {'label': 'Oldest Date First', 'value': 'date_asc'},
      {'label': 'Highest Amount First', 'value': 'amount_desc'},
      {'label': 'Lowest Amount First', 'value': 'amount_asc'},
      {'label': 'Alphabetical (A-Z)', 'value': 'title_asc'},
      {'label': 'Alphabetical (Z-A)', 'value': 'title_desc'},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Consumer(
          builder: (context, ref, child) {
            final expenseState = ref.watch(expenseControllerProvider).valueOrNull ?? ExpenseState();

            return Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              padding: const EdgeInsets.only(left: 20, right: 20, top: 24, bottom: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Sort Transactions By',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  ...options.map((opt) {
                    final isSelected = expenseState.sortBy == opt['value'];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        opt['label']!,
                        style: TextStyle(
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? theme.colorScheme.primary : null,
                        ),
                      ),
                      trailing: isSelected
                          ? Icon(Icons.check_circle_rounded, color: theme.colorScheme.primary)
                          : null,
                      onTap: () {
                        expenseController.setSortOption(opt['value']!);
                        Navigator.of(context).pop();
                      },
                    );
                  }),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildExpenseListItem(
    BuildContext context,
    Expense expense,
    ThemeData theme,
    bool isDark,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        onTap: () => context.push('/expense-detail', extra: expense),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Color(expense.category.colorValue).withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(
            IconData(expense.category.iconCode, fontFamily: 'MaterialIcons'),
            color: Color(expense.category.colorValue),
            size: 20,
          ),
        ),
        title: Text(
          expense.title,
          style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 15),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Row(
          children: [
            Icon(
              IconData(expense.paymentMethod.iconCode, fontFamily: 'MaterialIcons'),
              size: 12,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
            const SizedBox(width: 4),
            Text(
              expense.paymentMethod.name,
              style: TextStyle(
                fontSize: 11,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 3,
              height: 3,
              decoration: const BoxDecoration(color: Colors.grey, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(
              DateFormat('MMM dd').format(expense.expenseDate),
              style: TextStyle(
                fontSize: 11,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
            ),
          ],
        ),
        trailing: Text(
          '-${CurrencyFormatter.format(expense.amount)}',
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w900,
            fontSize: 15,
            color: theme.colorScheme.error,
          ),
        ),
      ),
    );
  }
}

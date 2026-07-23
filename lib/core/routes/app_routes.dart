import 'package:get/get.dart';
import '../../features/category/presentation/bindings/category_binding.dart';
import '../../features/category/presentation/pages/category_list_page.dart';
import '../../features/expense/presentation/bindings/expense_binding.dart';
import '../../features/expense/presentation/pages/expense_detail_page.dart';
import '../../features/expense/presentation/pages/expense_form_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/statistics/presentation/bindings/statistics_binding.dart';
import '../../features/statistics/presentation/pages/statistics_page.dart';
import '../../features/settings/presentation/bindings/settings_binding.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/settings/presentation/bindings/profile_binding.dart';
import '../../features/settings/presentation/pages/profile_page.dart';
import '../../features/budget/presentation/bindings/budget_binding.dart';
import '../../features/budget/presentation/pages/budget_list_page.dart';

class AppRoutes {
  static const String dashboard = '/';
  static const String expenseForm = '/expense-form';
  static const String expenseDetail = '/expense-detail';
  static const String categories = '/categories';
  static const String settings = '/settings';
  static const String statistics = '/statistics';
  static const String budgets = '/budgets';
  static const String profile = '/profile';

  static final routes = <GetPage>[
    GetPage(
      name: dashboard,
      page: () => const DashboardPage(),
      bindings: [
        ExpenseBinding(),
        CategoryBinding(),
      ],
    ),
    GetPage(
      name: categories,
      page: () => const CategoryListPage(),
      binding: CategoryBinding(),
    ),
    GetPage(
      name: expenseForm,
      page: () => const ExpenseFormPage(),
      bindings: [
        ExpenseBinding(),
        CategoryBinding(),
      ],
    ),
    GetPage(
      name: expenseDetail,
      page: () => const ExpenseDetailPage(),
      binding: ExpenseBinding(),
    ),
    GetPage(
      name: statistics,
      page: () => const StatisticsPage(),
      binding: StatisticsBinding(),
    ),
    GetPage(
      name: settings,
      page: () => const SettingsPage(),
      binding: SettingsBinding(),
    ),
    GetPage(
      name: budgets,
      page: () => const BudgetListPage(),
      binding: BudgetBinding(),
    ),
    GetPage(
      name: profile,
      page: () => const ProfilePage(),
      binding: ProfileBinding(),
    ),
  ];
}

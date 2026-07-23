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
import '../../features/auth/presentation/bindings/auth_binding.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/backup/presentation/bindings/backup_binding.dart';
import '../../features/backup/presentation/pages/backup_page.dart';
import '../../features/backup/presentation/pages/restore_page.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String dashboard = '/';
  static const String expenseForm = '/expense-form';
  static const String expenseDetail = '/expense-detail';
  static const String categories = '/categories';
  static const String settings = '/settings';
  static const String statistics = '/statistics';
  static const String budgets = '/budgets';
  static const String profile = '/profile';
  static const String backup = '/backup';
  static const String restore = '/restore';

  static final routes = <GetPage>[
    GetPage(
      name: dashboard,
      page: () => const DashboardPage(),
      bindings: [
        ExpenseBinding(),
        CategoryBinding(),
        ProfileBinding(),
        BudgetBinding(),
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
    GetPage(
      name: splash,
      page: () => const SplashPage(),
    ),
    GetPage(
      name: login,
      page: () => const LoginPage(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: backup,
      page: () => const BackupPage(),
      binding: BackupBinding(),
    ),
    GetPage(
      name: restore,
      page: () => const RestorePage(),
      binding: BackupBinding(),
    ),
  ];
}

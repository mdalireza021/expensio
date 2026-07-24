import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/expense/presentation/pages/expense_form_page.dart';
import '../../features/expense/presentation/pages/expense_detail_page.dart';
import '../../features/category/presentation/pages/category_list_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/settings/presentation/pages/profile_page.dart';
import '../../features/statistics/presentation/pages/statistics_page.dart';
import '../../features/budget/presentation/pages/budget_list_page.dart';
import '../../features/backup/presentation/pages/backup_page.dart';
import '../../features/backup/presentation/pages/restore_page.dart';
import '../../features/notification/presentation/pages/notification_center_page.dart';
import '../../features/expense/domain/entities/expense.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';

part 'router.g.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

@riverpod
GoRouter router(RouterRef ref) {
  final authStateVal = ref.watch(appAuthStateProvider);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    redirect: (context, state) {
      if (authStateVal.isLoading || authStateVal.hasError) return null;

      final user = authStateVal.valueOrNull;
      final isLoggingIn = state.matchedLocation == '/login';
      final isSplash = state.matchedLocation == '/splash';

      if (user == null) {
        if (!isLoggingIn && !isSplash) {
          return '/login';
        }
      } else {
        if (isLoggingIn || isSplash) {
          return '/';
        }
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const DashboardPage(),
      ),
      GoRoute(
        path: '/expense-form',
        builder: (context, state) {
          final extra = state.extra;
          if (extra is Map<String, dynamic>) {
            final expense = extra['expense'] as Expense?;
            final isEdit = extra['isEdit'] as bool? ?? false;
            return ExpenseFormPage(expense: expense, isEdit: isEdit);
          } else if (extra is Expense) {
            return ExpenseFormPage(expense: extra, isEdit: true);
          }
          return const ExpenseFormPage();
        },
      ),
      GoRoute(
        path: '/expense-detail',
        builder: (context, state) {
          final expense = state.extra as Expense;
          return ExpenseDetailPage(expense: expense);
        },
      ),
      GoRoute(
        path: '/categories',
        builder: (context, state) => const CategoryListPage(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: '/statistics',
        builder: (context, state) => const StatisticsPage(),
      ),
      GoRoute(
        path: '/budgets',
        builder: (context, state) => const BudgetListPage(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfilePage(),
      ),
      GoRoute(
        path: '/backup',
        builder: (context, state) => const BackupPage(),
      ),
      GoRoute(
        path: '/restore',
        builder: (context, state) => const RestorePage(),
      ),
      GoRoute(
        path: '/notification-center',
        builder: (context, state) => const NotificationCenterPage(),
      ),
    ],
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/expense/presentation/providers/expense_providers.dart';
import 'app_notification_service.dart';

class NotificationRouter {
  static Future<void> route(BuildContext context, Map<String, dynamic>? payload) async {
    if (payload == null) return;
    
    final routeStr = payload['route'] as String? ?? '';
    final typeStr = payload['type'] as String? ?? '';
    final idStr = payload['id'] as String? ?? '';
    
    try {
      if (typeStr.toLowerCase() == 'expensereminder' || typeStr.toLowerCase() == 'expense_reminder' || routeStr == 'expense_detail') {
        if (idStr.isNotEmpty) {
          final id = int.tryParse(idStr);
          if (id != null) {
            final container = ProviderScope.containerOf(context);
            final repository = container.read(expenseRepositoryProvider);
            final result = await repository.getExpenseById(id);
            result.fold(
              (expense) {
                context.push('/expense-detail', extra: expense);
              },
              (fail) {
                AppNotificationService.showWarning(
                  title: 'Expense Not Found',
                  message: 'The requested expense could not be loaded.',
                );
                context.go('/');
              },
            );
            return;
          }
        }
        context.go('/');
      } else if (typeStr.toLowerCase() == 'backupreminder' || typeStr.toLowerCase() == 'backup_reminder' || routeStr == 'backup') {
        context.push('/backup');
      } else if (routeStr == 'profile') {
        context.push('/profile');
      } else if (routeStr == 'settings') {
        context.push('/settings');
      } else if (routeStr == 'notification_center') {
        context.push('/notification-center');
      } else {
        context.go('/');
      }
    } catch (e) {
      debugPrint('NotificationRouter failure: $e');
      context.go('/');
    }
  }
}

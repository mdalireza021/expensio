import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/notification_router.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/widgets/search_field.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../domain/entities/notification_type.dart';
import '../controllers/notification_controller.dart';
import '../widgets/notification_item_tile.dart';

class NotificationCenterPage extends ConsumerWidget {
  const NotificationCenterPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final stateAsync = ref.watch(notificationControllerProvider);
    final controller = ref.read(notificationControllerProvider.notifier);

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Notifications',
        actions: [
          stateAsync.maybeWhen(
            data: (state) {
              if (state.notifications.isEmpty) return const SizedBox.shrink();
              return Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.done_all_rounded, size: 20),
                    tooltip: 'Mark all as read',
                    onPressed: () => controller.markAllAsRead(),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_sweep_rounded, size: 20),
                    color: theme.colorScheme.error,
                    tooltip: 'Delete all logs',
                    onPressed: () => _confirmDeleteAll(context, controller),
                  ),
                ],
              );
            },
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Input Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: SearchField(
                onChanged: (val) => controller.setFilters(query: val),
                hintText: 'Search notification details...',
              ),
            ),
            
            // Filter Horizontal Scroll List
            _buildFilterChips(context, ref),
            
            const SizedBox(height: 8),
            
            // Main List Feed
            Expanded(
              child: stateAsync.when(
                loading: () => const LoadingWidget(message: 'Loading notification feed...'),
                error: (err, stack) => AppErrorWidget(
                  errorMessage: err.toString(),
                  onRetry: () => controller.refresh(),
                ),
                data: (state) {
                  if (state.notifications.isEmpty) {
                    return const EmptyWidget(
                      title: 'No Notifications Found',
                      description: 'Your notification inbox is currently clean.',
                      icon: Icons.notifications_off_outlined,
                    );
                  }
                  
                  return RefreshIndicator(
                    onRefresh: () => controller.refresh(),
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: state.notifications.length,
                      itemBuilder: (context, index) {
                        final item = state.notifications[index];
                        return NotificationItemTile(
                          item: item,
                          onTap: () {
                            controller.markAsRead(item.id);
                            NotificationRouter.route(context, item.payload);
                          },
                          onDelete: () => controller.deleteNotification(item.id),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationControllerProvider).valueOrNull;
    if (state == null) return const SizedBox.shrink();
    
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final controller = ref.read(notificationControllerProvider.notifier);
    
    final filters = [
      'All',
      'Reminder',
      'Promotion',
      'Expense',
      'Backup',
      'Info',
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: filters.map((filter) {
          final mappedValue = _mapFilterToDbString(filter);
          final isSelected = state.selectedTypeFilter == mappedValue;
          
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(filter),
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
                if (selected) {
                  controller.setFilters(typeFilter: mappedValue);
                }
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  String _mapFilterToDbString(String uiFilter) {
    switch (uiFilter.toLowerCase()) {
      case 'reminder':
        return NotificationType.reminder.value;
      case 'promotion':
        return NotificationType.promotion.value;
      case 'expense':
        return NotificationType.expenseReminder.value;
      case 'backup':
        return NotificationType.backupReminder.value;
      case 'info':
        return NotificationType.information.value;
      case 'all':
      default:
        return 'All';
    }
  }

  void _confirmDeleteAll(BuildContext context, NotificationController controller) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          title: const Text('Delete All Notification Logs?'),
          content: const Text('Are you sure you want to delete all historical logs? This action is permanent.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.error,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              onPressed: () {
                controller.deleteAll();
                Navigator.of(context).pop();
              },
              child: const Text('Delete All'),
            ),
          ],
        );
      },
    );
  }
}

import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/services/app_notification_service.dart';
import '../../domain/entities/notification_item.dart';
import '../../providers/notification_providers.dart';

part 'notification_controller.g.dart';

class NotificationState {
  final List<NotificationItem> notifications;
  final int unreadCount;
  final String searchQuery;
  final String selectedTypeFilter;
  final bool isLoading;

  NotificationState({
    this.notifications = const [],
    this.unreadCount = 0,
    this.searchQuery = '',
    this.selectedTypeFilter = 'All',
    this.isLoading = false,
  });

  NotificationState copyWith({
    List<NotificationItem>? notifications,
    int? unreadCount,
    String? searchQuery,
    String? selectedTypeFilter,
    bool? isLoading,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedTypeFilter: selectedTypeFilter ?? this.selectedTypeFilter,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

@riverpod
class NotificationController extends _$NotificationController {
  @override
  FutureOr<NotificationState> build() async {
    return _fetchState();
  }

  Future<NotificationState> _fetchState({
    String? query,
    String? filter,
  }) async {
    final search = query ?? state.valueOrNull?.searchQuery ?? '';
    final typeFilter = filter ?? state.valueOrNull?.selectedTypeFilter ?? 'All';
    
    final repo = ref.read(notificationRepositoryProvider);
    final historyUseCase = ref.read(getNotificationHistoryUseCaseProvider);
    
    final notificationsResult = await historyUseCase(
      searchQuery: search,
      typeFilter: typeFilter,
    );
    
    final countResult = await repo.getUnreadCount();
    
    List<NotificationItem> list = [];
    int count = 0;
    
    notificationsResult.fold(
      (data) => list = data,
      (fail) => AppNotificationService.showError(title: 'Error', message: fail.message),
    );
    
    countResult.fold(
      (data) => count = data,
      (_) => {},
    );
    
    return NotificationState(
      notifications: list,
      unreadCount: count,
      searchQuery: search,
      selectedTypeFilter: typeFilter,
      isLoading: false,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchState());
  }

  Future<void> setFilters({String? query, String? typeFilter}) async {
    final current = state.valueOrNull ?? NotificationState();
    state = AsyncData(current.copyWith(isLoading: true));
    state = await AsyncValue.guard(() => _fetchState(query: query, filter: typeFilter));
  }

  Future<void> markAsRead(String id) async {
    final useCase = ref.read(markNotificationAsReadUseCaseProvider);
    final result = await useCase(id);
    
    result.fold(
      (_) => refresh(),
      (fail) => AppNotificationService.showError(title: 'Error', message: fail.message),
    );
  }

  Future<void> markAllAsRead() async {
    final useCase = ref.read(markNotificationAsReadUseCaseProvider);
    final result = await useCase.markAll();
    
    result.fold(
      (_) {
        AppNotificationService.showSuccess(title: 'Success', message: 'All notifications marked as read.');
        refresh();
      },
      (fail) => AppNotificationService.showError(title: 'Error', message: fail.message),
    );
  }

  Future<void> deleteNotification(String id) async {
    final useCase = ref.read(deleteNotificationUseCaseProvider);
    final result = await useCase(id);
    
    result.fold(
      (_) => refresh(),
      (fail) => AppNotificationService.showError(title: 'Error', message: fail.message),
    );
  }

  Future<void> deleteAll() async {
    final useCase = ref.read(deleteNotificationUseCaseProvider);
    final result = await useCase.deleteAll();
    
    result.fold(
      (_) {
        AppNotificationService.showSuccess(title: 'Success', message: 'All notification logs deleted.');
        refresh();
      },
      (fail) => AppNotificationService.showError(title: 'Error', message: fail.message),
    );
  }
}

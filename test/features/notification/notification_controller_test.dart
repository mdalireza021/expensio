import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expensio/core/errors/failure.dart';
import 'package:expensio/core/utils/result.dart';
import 'package:expensio/features/notification/domain/entities/notification_item.dart';
import 'package:expensio/features/notification/domain/entities/notification_type.dart';
import 'package:expensio/features/notification/domain/repositories/notification_repository.dart';
import 'package:expensio/features/notification/presentation/providers/notification_providers.dart';
import 'package:expensio/features/notification/presentation/controllers/notification_controller.dart';
import 'package:expensio/features/notification/data/models/notification_model.dart';

class FakeNotificationRepository implements NotificationRepository {
  final List<NotificationItem> items = [];
  String? cachedToken;

  @override
  Future<Result<void, Failure>> saveNotification(NotificationItem notification) async {
    items.add(notification);
    return const Success(null);
  }

  @override
  Future<Result<List<NotificationItem>, Failure>> getNotifications({
    String? searchQuery,
    String? typeFilter,
    int limit = 50,
    int offset = 0,
  }) async {
    Iterable<NotificationItem> filtered = items;
    if (searchQuery != null && searchQuery.isNotEmpty) {
      filtered = filtered.where((item) =>
          item.title.contains(searchQuery) || item.body.contains(searchQuery));
    }
    if (typeFilter != null && typeFilter != 'All') {
      filtered = filtered.where((item) => item.type.value == typeFilter);
    }
    return Success(filtered.toList());
  }

  @override
  Future<Result<void, Failure>> markAsRead(String id) async {
    final idx = items.indexWhere((element) => element.id == id);
    if (idx != -1) {
      items[idx] = items[idx].copyWith(isRead: true);
    }
    return const Success(null);
  }

  @override
  Future<Result<void, Failure>> markAllAsRead() async {
    for (var i = 0; i < items.length; i++) {
      items[i] = items[i].copyWith(isRead: true);
    }
    return const Success(null);
  }

  @override
  Future<Result<void, Failure>> deleteNotification(String id) async {
    items.removeWhere((element) => element.id == id);
    return const Success(null);
  }

  @override
  Future<Result<void, Failure>> deleteAllNotifications() async {
    items.clear();
    return const Success(null);
  }

  @override
  Future<Result<int, Failure>> getUnreadCount() async {
    final count = items.where((element) => !element.isRead).length;
    return Success(count);
  }

  @override
  Future<Result<String?, Failure>> getFcmToken() async {
    return Success(cachedToken);
  }

  @override
  Future<Result<void, Failure>> saveFcmToken(String token) async {
    cachedToken = token;
    return const Success(null);
  }

  @override
  Future<Result<void, Failure>> deleteFcmToken() async {
    cachedToken = null;
    return const Success(null);
  }
}

void main() {
  group('Push Notifications - Unit Tests', () {
    late FakeNotificationRepository repository;

    setUp(() {
      repository = FakeNotificationRepository();
    });

    test('NotificationModel Serialization maps to sqflite tables correctly', () {
      final now = DateTime.parse("2026-07-24T12:00:00.000");
      final item = NotificationItem(
        id: 'msg_123',
        title: 'Low Budget Alert',
        body: 'You have spent 85% of your food budget.',
        type: NotificationType.expenseReminder,
        payload: const {'route': 'expense_detail', 'id': '9'},
        receivedTime: now,
      );

      final model = NotificationModel.fromEntity(item);
      final map = model.toMap();

      expect(map['id'], equals('msg_123'));
      expect(map['title'], equals('Low Budget Alert'));
      expect(map['type'], equals('expenseReminder'));
      expect(map['is_read'], equals(0));

      final parsedModel = NotificationModel.fromMap(map);
      expect(parsedModel.id, equals('msg_123'));
      expect(parsedModel.type, equals(NotificationType.expenseReminder));
      expect(parsedModel.payload?['route'], equals('expense_detail'));
    });

    test('Token cache validation operations', () async {
      final container = ProviderContainer(
        overrides: [
          notificationRepositoryProvider.overrideWithValue(repository),
        ],
      );

      final getUsecase = container.read(getFcmTokenUseCaseProvider);
      final refreshUsecase = container.read(refreshFcmTokenUseCaseProvider);

      // Save token
      await refreshUsecase('sample_fcm_token_xyz_123');
      expect(repository.cachedToken, equals('sample_fcm_token_xyz_123'));

      // Retrieve token
      final result = await getUsecase();
      result.fold(
        (token) => expect(token, equals('sample_fcm_token_xyz_123')),
        (fail) => fail,
      );
    });

    test('Controller state updates, counting, read markings and lists filtering', () async {
      final container = ProviderContainer(
        overrides: [
          notificationRepositoryProvider.overrideWithValue(repository),
        ],
      );

      // Add dummy records to repository
      final now = DateTime.now();
      await repository.saveNotification(NotificationItem(
        id: 'n_1',
        title: 'Promotion Notification',
        body: 'Special offer for you!',
        type: NotificationType.promotion,
        receivedTime: now,
      ));
      await repository.saveNotification(NotificationItem(
        id: 'n_2',
        title: 'Reminder Notification',
        body: 'Do not forget backup logs.',
        type: NotificationType.reminder,
        receivedTime: now,
      ));

      final controller = container.read(notificationControllerProvider.notifier);

      // Verify initialization
      var state = await container.read(notificationControllerProvider.future);
      expect(state.notifications.length, equals(2));
      expect(state.unreadCount, equals(2));

      // Mark read n_1
      await controller.markAsRead('n_1');
      state = await container.read(notificationControllerProvider.future);
      expect(state.unreadCount, equals(1));
      expect(state.notifications.firstWhere((element) => element.id == 'n_1').isRead, isTrue);

      // Filter by Reminder type
      await controller.setFilters(typeFilter: NotificationType.reminder.value);
      state = await container.read(notificationControllerProvider.future);
      expect(state.notifications.length, equals(1));
      expect(state.notifications.first.id, equals('n_2'));

      // Delete n_2
      await controller.deleteNotification('n_2');
      await controller.setFilters(typeFilter: 'All');
      state = await container.read(notificationControllerProvider.future);
      expect(state.notifications.length, equals(1));
      expect(state.notifications.first.id, equals('n_1'));
    });
  });
}

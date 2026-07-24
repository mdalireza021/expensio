import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/notification_item.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasource/notification_local_datasource.dart';
import '../models/notification_model.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationLocalDataSource localDataSource;

  NotificationRepositoryImpl({required this.localDataSource});

  @override
  Future<Result<void, Failure>> saveNotification(NotificationItem notification) async {
    try {
      final model = NotificationModel.fromEntity(notification);
      await localDataSource.saveNotification(model);
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure('Failed to save notification: $e'));
    }
  }

  @override
  Future<Result<List<NotificationItem>, Failure>> getNotifications({
    String? searchQuery,
    String? typeFilter,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final models = await localDataSource.getNotifications(
        searchQuery: searchQuery,
        typeFilter: typeFilter,
        limit: limit,
        offset: offset,
      );
      return Success(models);
    } catch (e) {
      return FailureResult(DatabaseFailure('Failed to fetch notification history: $e'));
    }
  }

  @override
  Future<Result<void, Failure>> markAsRead(String id) async {
    try {
      await localDataSource.markAsRead(id);
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure('Failed to mark notification as read: $e'));
    }
  }

  @override
  Future<Result<void, Failure>> markAllAsRead() async {
    try {
      await localDataSource.markAllAsRead();
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure('Failed to mark all notifications as read: $e'));
    }
  }

  @override
  Future<Result<void, Failure>> deleteNotification(String id) async {
    try {
      await localDataSource.deleteNotification(id);
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure('Failed to delete notification: $e'));
    }
  }

  @override
  Future<Result<void, Failure>> deleteAllNotifications() async {
    try {
      await localDataSource.deleteAllNotifications();
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure('Failed to delete all notifications: $e'));
    }
  }

  @override
  Future<Result<int, Failure>> getUnreadCount() async {
    try {
      final count = await localDataSource.getUnreadCount();
      return Success(count);
    } catch (e) {
      return FailureResult(DatabaseFailure('Failed to get unread notification count: $e'));
    }
  }

  @override
  Future<Result<String?, Failure>> getFcmToken() async {
    try {
      final token = await localDataSource.getFcmToken();
      return Success(token);
    } catch (e) {
      return FailureResult(CacheFailure('Failed to read FCM token from cache: $e'));
    }
  }

  @override
  Future<Result<void, Failure>> saveFcmToken(String token) async {
    try {
      await localDataSource.saveFcmToken(token);
      return const Success(null);
    } catch (e) {
      return FailureResult(CacheFailure('Failed to write FCM token to cache: $e'));
    }
  }

  @override
  Future<Result<void, Failure>> deleteFcmToken() async {
    try {
      await localDataSource.deleteFcmToken();
      return const Success(null);
    } catch (e) {
      return FailureResult(CacheFailure('Failed to clear FCM token cache: $e'));
    }
  }
}

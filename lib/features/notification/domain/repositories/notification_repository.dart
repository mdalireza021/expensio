import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../entities/notification_item.dart';

abstract class NotificationRepository {
  Future<Result<void, Failure>> saveNotification(NotificationItem notification);
  Future<Result<List<NotificationItem>, Failure>> getNotifications({
    String? searchQuery,
    String? typeFilter,
    int limit = 50,
    int offset = 0,
  });
  Future<Result<void, Failure>> markAsRead(String id);
  Future<Result<void, Failure>> markAllAsRead();
  Future<Result<void, Failure>> deleteNotification(String id);
  Future<Result<void, Failure>> deleteAllNotifications();
  Future<Result<int, Failure>> getUnreadCount();
  
  // FCM Token management
  Future<Result<String?, Failure>> getFcmToken();
  Future<Result<void, Failure>> saveFcmToken(String token);
  Future<Result<void, Failure>> deleteFcmToken();
}

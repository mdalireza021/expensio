import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../repositories/notification_repository.dart';

class DeleteNotificationUseCase {
  final NotificationRepository repository;

  DeleteNotificationUseCase(this.repository);

  Future<Result<void, Failure>> call(String id) {
    return repository.deleteNotification(id);
  }

  Future<Result<void, Failure>> deleteAll() {
    return repository.deleteAllNotifications();
  }
}

import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../repositories/notification_repository.dart';

class MarkNotificationAsReadUseCase {
  final NotificationRepository repository;

  MarkNotificationAsReadUseCase(this.repository);

  Future<Result<void, Failure>> call(String id) {
    return repository.markAsRead(id);
  }

  Future<Result<void, Failure>> markAll() {
    return repository.markAllAsRead();
  }
}

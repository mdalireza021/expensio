import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../entities/notification_item.dart';
import '../repositories/notification_repository.dart';

class GetNotificationHistoryUseCase {
  final NotificationRepository repository;

  GetNotificationHistoryUseCase(this.repository);

  Future<Result<List<NotificationItem>, Failure>> call({
    String? searchQuery,
    String? typeFilter,
    int limit = 50,
    int offset = 0,
  }) {
    return repository.getNotifications(
      searchQuery: searchQuery,
      typeFilter: typeFilter,
      limit: limit,
      offset: offset,
    );
  }
}

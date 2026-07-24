import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../repositories/notification_repository.dart';

class GetFcmTokenUseCase {
  final NotificationRepository repository;

  GetFcmTokenUseCase(this.repository);

  Future<Result<String?, Failure>> call() {
    return repository.getFcmToken();
  }
}

import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../repositories/notification_repository.dart';

class RefreshFcmTokenUseCase {
  final NotificationRepository repository;

  RefreshFcmTokenUseCase(this.repository);

  Future<Result<void, Failure>> call(String token) {
    return repository.saveFcmToken(token);
  }
}

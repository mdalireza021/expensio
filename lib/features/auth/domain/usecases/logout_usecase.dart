import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../repositories/auth_repository.dart';

class LogoutUseCase {
  final AuthRepository repository;

  LogoutUseCase(this.repository);

  Future<Result<void, Failure>> call() async {
    return await repository.logout();
  }
}

import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class GetCurrentUserUseCase {
  final AuthRepository repository;

  GetCurrentUserUseCase(this.repository);

  Future<Result<AppUser?, Failure>> call() async {
    return await repository.getCurrentUser();
  }
}

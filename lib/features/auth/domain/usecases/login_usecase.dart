import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository repository;

  LoginUseCase(this.repository);

  Future<Result<AppUser, Failure>> call(String email, String password) async {
    return await repository.loginWithEmailAndPassword(email, password);
  }
}

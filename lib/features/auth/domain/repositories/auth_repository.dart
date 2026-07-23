import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../entities/app_user.dart';

abstract class AuthRepository {
  Future<Result<AppUser, Failure>> loginWithEmailAndPassword(String email, String password);
  Future<Result<void, Failure>> logout();
  Future<Result<AppUser?, Failure>> getCurrentUser();
  Stream<AppUser?> get authStateChanges;
}

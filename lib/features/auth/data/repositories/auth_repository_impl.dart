import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasource/auth_remote_datasource.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase;

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Result<AppUser, Failure>> loginWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final userModel = await remoteDataSource.loginWithEmailAndPassword(email, password);
      return Success(userModel);
    } on firebase.FirebaseAuthException catch (e) {
      return FailureResult(AuthFailure(e.message ?? 'Authentication Failed'));
    } catch (e) {
      return FailureResult(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Result<void, Failure>> logout() async {
    try {
      await remoteDataSource.logout();
      return const Success(null);
    } catch (e) {
      return FailureResult(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Result<AppUser?, Failure>> getCurrentUser() async {
    try {
      final user = await remoteDataSource.getCurrentUser();
      return Success(user);
    } catch (e) {
      return FailureResult(UnknownFailure(e.toString()));
    }
  }

  @override
  Stream<AppUser?> get authStateChanges {
    return remoteDataSource.authStateChanges;
  }
}

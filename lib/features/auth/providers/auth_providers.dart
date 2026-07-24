import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/providers/core_providers.dart';
import '../../data/datasource/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/observe_auth_state_usecase.dart';

part 'auth_providers.g.dart';

@riverpod
Stream<AppUser?> appAuthState(AppAuthStateRef ref) {
  final useCase = ref.watch(observeAuthStateUseCaseProvider);
  return useCase();
}

@riverpod
AuthRemoteDataSource authRemoteDataSource(AuthRemoteDataSourceRef ref) {
  final firebaseAuth = ref.watch(firebaseAuthProvider);
  return AuthRemoteDataSourceImpl(firebaseAuth: firebaseAuth);
}

@riverpod
AuthRepository authRepository(AuthRepositoryRef ref) {
  final remoteDataSource = ref.watch(authRemoteDataSourceProvider);
  return AuthRepositoryImpl(remoteDataSource: remoteDataSource);
}

@riverpod
LoginUseCase loginUseCase(LoginUseCaseRef ref) {
  final repo = ref.watch(authRepositoryProvider);
  return LoginUseCase(repo);
}

@riverpod
LogoutUseCase logoutUseCase(LogoutUseCaseRef ref) {
  final repo = ref.watch(authRepositoryProvider);
  return LogoutUseCase(repo);
}

@riverpod
ObserveAuthStateUseCase observeAuthStateUseCase(ObserveAuthStateUseCaseRef ref) {
  final repo = ref.watch(authRepositoryProvider);
  return ObserveAuthStateUseCase(repo);
}

@riverpod
GetCurrentUserUseCase getCurrentUserUseCase(GetCurrentUserUseCaseRef ref) {
  final repo = ref.watch(authRepositoryProvider);
  return GetCurrentUserUseCase(repo);
}

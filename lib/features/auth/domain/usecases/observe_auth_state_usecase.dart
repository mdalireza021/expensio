import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class ObserveAuthStateUseCase {
  final AuthRepository repository;

  ObserveAuthStateUseCase(this.repository);

  Stream<AppUser?> call() {
    return repository.authStateChanges;
  }
}

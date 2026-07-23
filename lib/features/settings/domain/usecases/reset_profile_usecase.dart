import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../entities/profile.dart';
import '../repositories/profile_repository.dart';

class ResetProfileUseCase {
  final ProfileRepository repository;

  ResetProfileUseCase(this.repository);

  Future<Result<Profile, Failure>> call() async {
    return await repository.resetProfile();
  }
}

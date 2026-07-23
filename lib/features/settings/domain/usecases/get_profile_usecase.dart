import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../entities/profile.dart';
import '../repositories/profile_repository.dart';

class GetProfileUseCase {
  final ProfileRepository repository;

  GetProfileUseCase(this.repository);

  Future<Result<Profile?, Failure>> call() async {
    return await repository.getProfile();
  }
}

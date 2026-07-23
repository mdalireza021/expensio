import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../entities/profile.dart';
import '../repositories/profile_repository.dart';

class SaveProfileUseCase {
  final ProfileRepository repository;

  SaveProfileUseCase(this.repository);

  Future<Result<int, Failure>> call(Profile profile) async {
    return await repository.saveProfile(profile);
  }
}

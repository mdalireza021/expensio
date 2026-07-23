import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../repositories/profile_repository.dart';

class UpdateAvatarUseCase {
  final ProfileRepository repository;

  UpdateAvatarUseCase(this.repository);

  Future<Result<String, Failure>> call(String sourcePath) async {
    return await repository.updateAvatar(sourcePath);
  }
}

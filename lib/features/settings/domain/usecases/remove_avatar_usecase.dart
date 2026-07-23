import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../repositories/profile_repository.dart';

class RemoveAvatarUseCase {
  final ProfileRepository repository;

  RemoveAvatarUseCase(this.repository);

  Future<Result<void, Failure>> call() async {
    return await repository.removeAvatar();
  }
}

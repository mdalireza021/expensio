import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../repositories/profile_repository.dart';

class DeleteProfileUseCase {
  final ProfileRepository repository;

  DeleteProfileUseCase(this.repository);

  Future<Result<void, Failure>> call() async {
    return await repository.deleteProfile();
  }
}

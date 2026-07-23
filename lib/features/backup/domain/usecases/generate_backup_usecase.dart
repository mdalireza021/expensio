import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../repositories/backup_repository.dart';

class GenerateBackupUseCase {
  final BackupRepository repository;

  GenerateBackupUseCase(this.repository);

  Future<Result<String, Failure>> call() async {
    return await repository.generateBackupJson();
  }
}

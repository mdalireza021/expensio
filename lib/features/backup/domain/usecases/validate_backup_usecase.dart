import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../repositories/backup_repository.dart';

class ValidateBackupUseCase {
  final BackupRepository repository;

  ValidateBackupUseCase(this.repository);

  Future<Result<Map<String, dynamic>, Failure>> call(Map<String, dynamic> backupData) async {
    return await repository.validateBackup(backupData);
  }
}

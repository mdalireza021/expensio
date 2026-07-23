import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../repositories/backup_repository.dart';

class SelectBackupFileUseCase {
  final BackupRepository repository;

  SelectBackupFileUseCase(this.repository);

  Future<Result<String?, Failure>> call() async {
    return await repository.selectBackupFile();
  }
}

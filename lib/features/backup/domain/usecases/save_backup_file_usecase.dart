import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../repositories/backup_repository.dart';

class SaveBackupFileUseCase {
  final BackupRepository repository;

  SaveBackupFileUseCase(this.repository);

  Future<Result<String, Failure>> call(String jsonContent, {String? customDirectoryPath}) async {
    return await repository.saveBackupFile(jsonContent, customDirectoryPath: customDirectoryPath);
  }
}

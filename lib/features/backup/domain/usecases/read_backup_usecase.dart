import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../repositories/backup_repository.dart';

class ReadBackupUseCase {
  final BackupRepository repository;

  ReadBackupUseCase(this.repository);

  Future<Result<Map<String, dynamic>, Failure>> call(String filePath) async {
    return await repository.readBackupFile(filePath);
  }
}

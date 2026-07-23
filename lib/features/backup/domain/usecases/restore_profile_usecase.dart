import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../repositories/backup_repository.dart';

class RestoreProfileUseCase {
  final BackupRepository repository;

  RestoreProfileUseCase(this.repository);

  Future<Result<void, Failure>> call(Map<String, dynamic> backupData, {required bool replaceMode}) async {
    return await repository.restoreDatabase(backupData, replaceMode: replaceMode);
  }
}

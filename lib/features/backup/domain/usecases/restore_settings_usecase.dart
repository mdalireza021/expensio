import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../repositories/backup_repository.dart';

class RestoreSettingsUseCase {
  final BackupRepository repository;

  RestoreSettingsUseCase(this.repository);

  Future<Result<void, Failure>> call(Map<String, dynamic> settingsData) async {
    return await repository.restoreSettings(settingsData);
  }
}

import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';

abstract class BackupRepository {
  Future<Result<String, Failure>> generateBackupJson();
  Future<Result<String, Failure>> saveBackupFile(String jsonContent, {String? customDirectoryPath});
  Future<Result<String?, Failure>> selectBackupFile();
  Future<Result<Map<String, dynamic>, Failure>> readBackupFile(String filePath);
  Future<Result<Map<String, dynamic>, Failure>> validateBackup(Map<String, dynamic> backupData);
  Future<Result<void, Failure>> restoreDatabase(Map<String, dynamic> backupData, {required bool replaceMode});
  Future<Result<void, Failure>> restoreSettings(Map<String, dynamic> settingsData);
}

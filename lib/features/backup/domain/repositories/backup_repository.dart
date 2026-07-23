import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';

abstract class BackupRepository {
  Future<Result<String, Failure>> generateBackupJson();
  Future<Result<String, Failure>> saveBackupFile(String jsonContent, {String? customDirectoryPath});
}

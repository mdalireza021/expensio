import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/providers/core_providers.dart';
import '../../auth/providers/auth_providers.dart';
import '../../settings/providers/settings_providers.dart';
import '../../data/repositories/local_backup_repository.dart';
import '../../domain/repositories/backup_repository.dart';
import '../../domain/usecases/generate_backup_usecase.dart';
import '../../domain/usecases/save_backup_file_usecase.dart';
import '../../domain/usecases/select_backup_file_usecase.dart';
import '../../domain/usecases/read_backup_usecase.dart';
import '../../domain/usecases/validate_backup_usecase.dart';
import '../../domain/usecases/restore_database_usecase.dart';
import '../../domain/usecases/restore_settings_usecase.dart';

part 'backup_providers.g.dart';

@riverpod
BackupRepository backupRepository(BackupRepositoryRef ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  final dbHelper = ref.watch(databaseHelperProvider);
  final settingsRepo = ref.watch(settingsRepositoryProvider);
  return LocalBackupRepository(
    authRepository: authRepo,
    settingsRepository: settingsRepo,
    dbHelper: dbHelper,
  );
}

@riverpod
GenerateBackupUseCase generateBackupUseCase(GenerateBackupUseCaseRef ref) {
  final repo = ref.watch(backupRepositoryProvider);
  return GenerateBackupUseCase(repo);
}

@riverpod
SaveBackupFileUseCase saveBackupFileUseCase(SaveBackupFileUseCaseRef ref) {
  final repo = ref.watch(backupRepositoryProvider);
  return SaveBackupFileUseCase(repo);
}

@riverpod
SelectBackupFileUseCase selectBackupFileUseCase(SelectBackupFileUseCaseRef ref) {
  final repo = ref.watch(backupRepositoryProvider);
  return SelectBackupFileUseCase(repo);
}

@riverpod
ReadBackupUseCase readBackupUseCase(ReadBackupUseCaseRef ref) {
  final repo = ref.watch(backupRepositoryProvider);
  return ReadBackupUseCase(repo);
}

@riverpod
ValidateBackupUseCase validateBackupUseCase(ValidateBackupUseCaseRef ref) {
  final repo = ref.watch(backupRepositoryProvider);
  return ValidateBackupUseCase(repo);
}

@riverpod
RestoreDatabaseUseCase restoreDatabaseUseCase(RestoreDatabaseUseCaseRef ref) {
  final repo = ref.watch(backupRepositoryProvider);
  return RestoreDatabaseUseCase(repo);
}

@riverpod
RestoreSettingsUseCase restoreSettingsUseCase(RestoreSettingsUseCaseRef ref) {
  final repo = ref.watch(backupRepositoryProvider);
  return RestoreSettingsUseCase(repo);
}

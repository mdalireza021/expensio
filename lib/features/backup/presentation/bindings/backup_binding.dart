import 'package:get/get.dart';
import '../../data/repositories/local_backup_repository.dart';
import '../../domain/repositories/backup_repository.dart';
import '../../domain/usecases/generate_backup_usecase.dart';
import '../../domain/usecases/save_backup_file_usecase.dart';
import '../../domain/usecases/select_backup_file_usecase.dart';
import '../../domain/usecases/read_backup_usecase.dart';
import '../../domain/usecases/validate_backup_usecase.dart';
import '../../domain/usecases/restore_database_usecase.dart';
import '../../domain/usecases/restore_profile_usecase.dart';
import '../../domain/usecases/restore_expenses_usecase.dart';
import '../../domain/usecases/restore_categories_usecase.dart';
import '../../domain/usecases/restore_settings_usecase.dart';
import '../controllers/backup_controller.dart';

class BackupBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BackupRepository>(() => LocalBackupRepository(), fenix: true);
    Get.lazyPut(() => GenerateBackupUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => SaveBackupFileUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => SelectBackupFileUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => ReadBackupUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => ValidateBackupUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => RestoreDatabaseUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => RestoreProfileUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => RestoreExpensesUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => RestoreCategoriesUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => RestoreSettingsUseCase(Get.find()), fenix: true);

    Get.lazyPut(
      () => BackupController(
        generateBackupUseCase: Get.find(),
        saveBackupFileUseCase: Get.find(),
        selectBackupFileUseCase: Get.find(),
        readBackupUseCase: Get.find(),
        validateBackupUseCase: Get.find(),
        restoreDatabaseUseCase: Get.find(),
        restoreProfileUseCase: Get.find(),
        restoreExpensesUseCase: Get.find(),
        restoreCategoriesUseCase: Get.find(),
        restoreSettingsUseCase: Get.find(),
      ),
      fenix: true,
    );
  }
}

import 'package:get/get.dart';
import '../../data/repositories/local_backup_repository.dart';
import '../../domain/repositories/backup_repository.dart';
import '../../domain/usecases/generate_backup_usecase.dart';
import '../../domain/usecases/save_backup_file_usecase.dart';
import '../controllers/backup_controller.dart';

class BackupBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BackupRepository>(() => LocalBackupRepository(), fenix: true);
    Get.lazyPut(() => GenerateBackupUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => SaveBackupFileUseCase(Get.find()), fenix: true);

    Get.lazyPut(
      () => BackupController(
        generateBackupUseCase: Get.find(),
        saveBackupFileUseCase: Get.find(),
      ),
    );
  }
}

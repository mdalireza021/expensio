import 'package:get/get.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/services/image_processor.dart';
import '../../data/datasource/profile_local_datasource.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/usecases/get_profile_usecase.dart';
import '../../domain/usecases/save_profile_usecase.dart';
import '../../domain/usecases/update_profile_usecase.dart';
import '../../domain/usecases/delete_profile_usecase.dart';
import '../../domain/usecases/reset_profile_usecase.dart';
import '../../domain/usecases/update_avatar_usecase.dart';
import '../../domain/usecases/remove_avatar_usecase.dart';
import '../controllers/profile_controller.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    final dbHelper = DatabaseHelper.instance;

    // Image Processor
    Get.lazyPut<ImageProcessor>(() => ImageProcessorImpl(), fenix: true);

    // Datasource
    Get.lazyPut<ProfileLocalDataSource>(
      () => ProfileLocalDataSourceImpl(dbHelper),
      fenix: true,
    );

    // Repository
    Get.lazyPut<ProfileRepository>(
      () => ProfileRepositoryImpl(
        localDataSource: Get.find(),
        imageProcessor: Get.find(),
      ),
      fenix: true,
    );

    // UseCases
    Get.lazyPut(() => GetProfileUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => SaveProfileUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => UpdateProfileUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => DeleteProfileUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => ResetProfileUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => UpdateAvatarUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => RemoveAvatarUseCase(Get.find()), fenix: true);

    // Controller
    Get.lazyPut(
      () => ProfileController(
        getProfileUseCase: Get.find(),
        saveProfileUseCase: Get.find(),
        updateProfileUseCase: Get.find(),
        deleteProfileUseCase: Get.find(),
        resetProfileUseCase: Get.find(),
        updateAvatarUseCase: Get.find(),
        removeAvatarUseCase: Get.find(),
      ),
      fenix: true,
    );
  }
}

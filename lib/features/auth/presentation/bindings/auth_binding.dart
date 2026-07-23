import 'package:get/get.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/services/image_processor.dart';
import '../../../settings/data/datasource/profile_local_datasource.dart';
import '../../../settings/data/repositories/profile_repository_impl.dart';
import '../../../settings/domain/repositories/profile_repository.dart';
import '../../../settings/domain/usecases/get_profile_usecase.dart';
import '../../../settings/domain/usecases/save_profile_usecase.dart';
import '../../data/datasource/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/observe_auth_state_usecase.dart';
import '../controllers/auth_controller.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    final dbHelper = DatabaseHelper.instance;

    // Settings/Profile Dependencies for AuthController
    Get.lazyPut<ProfileLocalDataSource>(() => ProfileLocalDataSourceImpl(dbHelper), fenix: true);
    Get.lazyPut<ImageProcessor>(() => ImageProcessorImpl(), fenix: true);
    Get.lazyPut<ProfileRepository>(
      () => ProfileRepositoryImpl(
        localDataSource: Get.find(),
        imageProcessor: Get.find(),
      ),
      fenix: true,
    );
    Get.lazyPut(() => GetProfileUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => SaveProfileUseCase(Get.find()), fenix: true);

    // Auth Dependencies
    Get.lazyPut<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl(), fenix: true);
    Get.lazyPut<AuthRepository>(() => AuthRepositoryImpl(remoteDataSource: Get.find()), fenix: true);

    Get.lazyPut(() => LoginUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => LogoutUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => ObserveAuthStateUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => GetCurrentUserUseCase(Get.find()), fenix: true);

    // Auth Controller
    Get.put(
      AuthController(
        loginUseCase: Get.find(),
        logoutUseCase: Get.find(),
        observeAuthStateUseCase: Get.find(),
        getProfileUseCase: Get.find(),
        saveProfileUseCase: Get.find(),
      ),
      permanent: true,
    );
  }
}

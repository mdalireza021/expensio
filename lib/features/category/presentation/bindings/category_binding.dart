import 'package:get/get.dart';
import '../../../../core/database/database_helper.dart';
import '../../data/datasource/category_local_datasource.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/usecases/add_category_usecase.dart';
import '../../domain/usecases/delete_category_usecase.dart';
import '../../domain/usecases/get_categories_usecase.dart';
import '../../domain/usecases/update_category_usecase.dart';
import '../controllers/category_controller.dart';

class CategoryBinding extends Bindings {
  @override
  void dependencies() {
    // DatabaseHelper is a singleton, get or inject it
    final dbHelper = DatabaseHelper.instance;

    // Datasource
    Get.lazyPut<CategoryLocalDataSource>(
      () => CategoryLocalDataSourceImpl(dbHelper),
      fenix: true,
    );

    // Repository
    Get.lazyPut<CategoryRepository>(
      () => CategoryRepositoryImpl(Get.find()),
      fenix: true,
    );

    // UseCases
    Get.lazyPut(() => GetCategoriesUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => AddCategoryUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => UpdateCategoryUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => DeleteCategoryUseCase(Get.find()), fenix: true);

    // Controller
    Get.lazyPut(
      () => CategoryController(
        getCategoriesUseCase: Get.find(),
        addCategoryUseCase: Get.find(),
        updateCategoryUseCase: Get.find(),
        deleteCategoryUseCase: Get.find(),
      ),
    );
  }
}

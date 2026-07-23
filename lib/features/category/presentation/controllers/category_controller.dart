import 'package:get/get.dart';
import '../../../../core/services/app_notification_service.dart';
import '../../domain/entities/category.dart';
import '../../domain/usecases/add_category_usecase.dart';
import '../../domain/usecases/delete_category_usecase.dart';
import '../../domain/usecases/get_categories_usecase.dart';
import '../../domain/usecases/update_category_usecase.dart';

class CategoryController extends GetxController {
  final GetCategoriesUseCase getCategoriesUseCase;
  final AddCategoryUseCase addCategoryUseCase;
  final UpdateCategoryUseCase updateCategoryUseCase;
  final DeleteCategoryUseCase deleteCategoryUseCase;

  CategoryController({
    required this.getCategoriesUseCase,
    required this.addCategoryUseCase,
    required this.updateCategoryUseCase,
    required this.deleteCategoryUseCase,
  });

  final categories = <Category>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadCategories();
  }

  Future<void> loadCategories() async {
    isLoading.value = true;
    errorMessage.value = '';
    final result = await getCategoriesUseCase();
    result.fold(
      (success) {
        categories.assignAll(success);
        isLoading.value = false;
      },
      (failure) {
        errorMessage.value = failure.message;
        isLoading.value = false;
      },
    );
  }

  Future<void> addCategory({
    required String name,
    required int iconCode,
    required int colorValue,
  }) async {
    if (name.trim().isEmpty) return;

    isLoading.value = true;
    final newCategory = Category(
      name: name.trim(),
      iconCode: iconCode,
      colorValue: colorValue,
      isDefault: false,
    );

    final result = await addCategoryUseCase(newCategory);
    result.fold(
      (id) {
        loadCategories(); // Refresh list
      },
      (failure) {
        errorMessage.value = failure.message;
        isLoading.value = false;
        AppNotificationService.showError(
          title: 'Error',
          message: 'Failed to add category: ${failure.message}',
        );
      },
    );
  }

  Future<void> updateCategory(Category category) async {
    isLoading.value = true;
    final result = await updateCategoryUseCase(category);
    result.fold(
      (success) {
        loadCategories(); // Refresh list
      },
      (failure) {
        errorMessage.value = failure.message;
        isLoading.value = false;
        AppNotificationService.showError(
          title: 'Error',
          message: 'Failed to update category: ${failure.message}',
        );
      },
    );
  }

  Future<void> deleteCategory(int id) async {
    // Check if it is a default category, or prompt warning
    final category = categories.firstWhereOrNull((c) => c.id == id);
    if (category != null && category.isDefault) {
      AppNotificationService.showWarning(
        title: 'Warning',
        message: 'Default categories cannot be deleted.',
      );
      return;
    }

    isLoading.value = true;
    final result = await deleteCategoryUseCase(id);
    result.fold(
      (success) {
        loadCategories(); // Refresh list
      },
      (failure) {
        errorMessage.value = failure.message;
        isLoading.value = false;
        AppNotificationService.showError(
          title: 'Error',
          message: 'Failed to delete category: ${failure.message}',
        );
      },
    );
  }
}

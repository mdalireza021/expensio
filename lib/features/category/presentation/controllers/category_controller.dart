import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/services/app_notification_service.dart';
import '../../domain/entities/category.dart';
import '../../providers/category_providers.dart';

part 'category_controller.g.dart';

@riverpod
class CategoryController extends _$CategoryController {
  @override
  FutureOr<List<Category>> build() async {
    return await loadCategories();
  }

  Future<List<Category>> loadCategories() async {
    final getCategories = ref.read(getCategoriesUseCaseProvider);
    final result = await getCategories();
    return result.fold(
      (categories) => categories,
      (failure) => throw Exception(failure.message),
    );
  }

  Future<void> addCategory({
    required String name,
    required int iconCode,
    required int colorValue,
  }) async {
    if (name.trim().isEmpty) return;

    state = const AsyncValue.loading();
    final newCategory = Category(
      name: name.trim(),
      iconCode: iconCode,
      colorValue: colorValue,
      isDefault: false,
    );

    final addUseCase = ref.read(addCategoryUseCaseProvider);
    final result = await addUseCase(newCategory);

    state = await AsyncValue.guard(() async {
      return result.fold(
        (id) => loadCategories(),
        (failure) {
          AppNotificationService.showError(
            title: 'Error',
            message: 'Failed to add category: ${failure.message}',
          );
          throw Exception(failure.message);
        },
      );
    });
  }

  Future<void> updateCategory(Category category) async {
    state = const AsyncValue.loading();
    final updateUseCase = ref.read(updateCategoryUseCaseProvider);
    final result = await updateUseCase(category);

    state = await AsyncValue.guard(() async {
      return result.fold(
        (success) => loadCategories(),
        (failure) {
          AppNotificationService.showError(
            title: 'Error',
            message: 'Failed to update category: ${failure.message}',
          );
          throw Exception(failure.message);
        },
      );
    });
  }

  Future<void> deleteCategory(int id) async {
    final currentList = state.valueOrNull ?? [];
    final category = currentList.firstWhereOrNull((c) => c.id == id);
    if (category != null && category.isDefault) {
      AppNotificationService.showWarning(
        title: 'Warning',
        message: 'Default categories cannot be deleted.',
      );
      return;
    }

    state = const AsyncValue.loading();
    final deleteUseCase = ref.read(deleteCategoryUseCaseProvider);
    final result = await deleteUseCase(id);

    state = await AsyncValue.guard(() async {
      return result.fold(
        (success) => loadCategories(),
        (failure) {
          AppNotificationService.showError(
            title: 'Error',
            message: 'Failed to delete category: ${failure.message}',
          );
          throw Exception(failure.message);
        },
      );
    });
  }
}

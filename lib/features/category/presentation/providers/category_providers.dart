import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasource/category_local_datasource.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/usecases/get_categories_usecase.dart';
import '../../domain/usecases/add_category_usecase.dart';
import '../../domain/usecases/update_category_usecase.dart';
import '../../domain/usecases/delete_category_usecase.dart';

part 'category_providers.g.dart';

@riverpod
CategoryLocalDataSource categoryLocalDataSource(CategoryLocalDataSourceRef ref) {
  final dbHelper = ref.watch(databaseHelperProvider);
  return CategoryLocalDataSourceImpl(dbHelper);
}

@riverpod
CategoryRepository categoryRepository(CategoryRepositoryRef ref) {
  final localDataSource = ref.watch(categoryLocalDataSourceProvider);
  return CategoryRepositoryImpl(localDataSource);
}

@riverpod
GetCategoriesUseCase getCategoriesUseCase(GetCategoriesUseCaseRef ref) {
  final repo = ref.watch(categoryRepositoryProvider);
  return GetCategoriesUseCase(repo);
}

@riverpod
AddCategoryUseCase addCategoryUseCase(AddCategoryUseCaseRef ref) {
  final repo = ref.watch(categoryRepositoryProvider);
  return AddCategoryUseCase(repo);
}

@riverpod
UpdateCategoryUseCase updateCategoryUseCase(UpdateCategoryUseCaseRef ref) {
  final repo = ref.watch(categoryRepositoryProvider);
  return UpdateCategoryUseCase(repo);
}

@riverpod
DeleteCategoryUseCase deleteCategoryUseCase(DeleteCategoryUseCaseRef ref) {
  final repo = ref.watch(categoryRepositoryProvider);
  return DeleteCategoryUseCase(repo);
}

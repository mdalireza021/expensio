import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/services/image_processor.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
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

part 'profile_providers.g.dart';

@riverpod
ImageProcessor imageProcessor(ImageProcessorRef ref) {
  return ImageProcessorImpl();
}

@riverpod
ProfileLocalDataSource profileLocalDataSource(ProfileLocalDataSourceRef ref) {
  final dbHelper = ref.watch(databaseHelperProvider);
  return ProfileLocalDataSourceImpl(dbHelper);
}

@riverpod
ProfileRepository profileRepository(ProfileRepositoryRef ref) {
  final localDataSource = ref.watch(profileLocalDataSourceProvider);
  final imageProcessor = ref.watch(imageProcessorProvider);
  final authRepo = ref.watch(authRepositoryProvider);
  return ProfileRepositoryImpl(
    localDataSource: localDataSource,
    imageProcessor: imageProcessor,
    authRepository: authRepo,
  );
}

@riverpod
GetProfileUseCase getProfileUseCase(GetProfileUseCaseRef ref) {
  final repo = ref.watch(profileRepositoryProvider);
  return GetProfileUseCase(repo);
}

@riverpod
SaveProfileUseCase saveProfileUseCase(SaveProfileUseCaseRef ref) {
  final repo = ref.watch(profileRepositoryProvider);
  return SaveProfileUseCase(repo);
}

@riverpod
UpdateProfileUseCase updateProfileUseCase(UpdateProfileUseCaseRef ref) {
  final repo = ref.watch(profileRepositoryProvider);
  return UpdateProfileUseCase(repo);
}

@riverpod
DeleteProfileUseCase deleteProfileUseCase(DeleteProfileUseCaseRef ref) {
  final repo = ref.watch(profileRepositoryProvider);
  return DeleteProfileUseCase(repo);
}

@riverpod
ResetProfileUseCase resetProfileUseCase(ResetProfileUseCaseRef ref) {
  final repo = ref.watch(profileRepositoryProvider);
  return ResetProfileUseCase(repo);
}

@riverpod
UpdateAvatarUseCase updateAvatarUseCase(UpdateAvatarUseCaseRef ref) {
  final repo = ref.watch(profileRepositoryProvider);
  return UpdateAvatarUseCase(repo);
}

@riverpod
RemoveAvatarUseCase removeAvatarUseCase(RemoveAvatarUseCaseRef ref) {
  final repo = ref.watch(profileRepositoryProvider);
  return RemoveAvatarUseCase(repo);
}

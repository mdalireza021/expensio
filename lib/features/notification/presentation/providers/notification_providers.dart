import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasource/notification_local_datasource.dart';
import '../../data/repositories/notification_repository_impl.dart';
import '../../domain/repositories/notification_repository.dart';
import '../../domain/usecases/delete_notification_usecase.dart';
import '../../domain/usecases/get_fcm_token_usecase.dart';
import '../../domain/usecases/get_notification_history_usecase.dart';
import '../../domain/usecases/mark_notification_as_read_usecase.dart';
import '../../domain/usecases/refresh_fcm_token_usecase.dart';

part 'notification_providers.g.dart';

@riverpod
NotificationLocalDataSource notificationLocalDataSource(NotificationLocalDataSourceRef ref) {
  final dbHelper = DatabaseHelper.instance;
  final sharedPrefs = ref.watch(sharedPreferencesProvider);
  return NotificationLocalDataSourceImpl(
    dbHelper: dbHelper,
    sharedPreferences: sharedPrefs,
  );
}

@riverpod
NotificationRepository notificationRepository(NotificationRepositoryRef ref) {
  final localDataSource = ref.watch(notificationLocalDataSourceProvider);
  return NotificationRepositoryImpl(localDataSource: localDataSource);
}

@riverpod
GetNotificationHistoryUseCase getNotificationHistoryUseCase(GetNotificationHistoryUseCaseRef ref) {
  final repo = ref.watch(notificationRepositoryProvider);
  return GetNotificationHistoryUseCase(repo);
}

@riverpod
MarkNotificationAsReadUseCase markNotificationAsReadUseCase(MarkNotificationAsReadUseCaseRef ref) {
  final repo = ref.watch(notificationRepositoryProvider);
  return MarkNotificationAsReadUseCase(repo);
}

@riverpod
DeleteNotificationUseCase deleteNotificationUseCase(DeleteNotificationUseCaseRef ref) {
  final repo = ref.watch(notificationRepositoryProvider);
  return DeleteNotificationUseCase(repo);
}

@riverpod
GetFcmTokenUseCase getFcmTokenUseCase(GetFcmTokenUseCaseRef ref) {
  final repo = ref.watch(notificationRepositoryProvider);
  return GetFcmTokenUseCase(repo);
}

@riverpod
RefreshFcmTokenUseCase refreshFcmTokenUseCase(RefreshFcmTokenUseCaseRef ref) {
  final repo = ref.watch(notificationRepositoryProvider);
  return RefreshFcmTokenUseCase(repo);
}

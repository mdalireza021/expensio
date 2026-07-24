import 'dart:convert';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../auth/providers/auth_providers.dart';
import '../../../budget/presentation/controllers/budget_controller.dart';
import '../../../category/presentation/controllers/category_controller.dart';
import '../../../expense/presentation/controllers/expense_controller.dart';
import '../../../settings/presentation/controllers/profile_controller.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';
import '../../providers/backup_providers.dart';

part 'backup_controller.g.dart';

class BackupState {
  final bool isProcessing;
  final bool isRestoring;
  final String selectedBackupPath;
  final String backupFileName;
  final Map<String, dynamic>? backupMap;
  final bool restoreModeReplace;

  final String createdDate;
  final String backupVersion;
  final int dbVersion;
  final String appVersion;
  final String userEmail;
  final String userUid;

  final int numExpenses;
  final int numCategories;
  final int numPaymentMethods;
  final bool isProfileAvailable;
  final String estRestoreSize;

  BackupState({
    this.isProcessing = false,
    this.isRestoring = false,
    this.selectedBackupPath = '',
    this.backupFileName = '',
    this.backupMap,
    this.restoreModeReplace = false,
    this.createdDate = '',
    this.backupVersion = '',
    this.dbVersion = 0,
    this.appVersion = '',
    this.userEmail = '',
    this.userUid = '',
    this.numExpenses = 0,
    this.numCategories = 0,
    this.numPaymentMethods = 0,
    this.isProfileAvailable = false,
    this.estRestoreSize = '',
  });

  BackupState copyWith({
    bool? isProcessing,
    bool? isRestoring,
    String? selectedBackupPath,
    String? backupFileName,
    Map<String, dynamic>? backupMap,
    bool? restoreModeReplace,
    String? createdDate,
    String? backupVersion,
    int? dbVersion,
    String? appVersion,
    String? userEmail,
    String? userUid,
    int? numExpenses,
    int? numCategories,
    int? numPaymentMethods,
    bool? isProfileAvailable,
    String? estRestoreSize,
    bool clearBackupMap = false,
  }) {
    return BackupState(
      isProcessing: isProcessing ?? this.isProcessing,
      isRestoring: isRestoring ?? this.isRestoring,
      selectedBackupPath: selectedBackupPath ?? this.selectedBackupPath,
      backupFileName: backupFileName ?? this.backupFileName,
      backupMap: clearBackupMap ? null : (backupMap ?? this.backupMap),
      restoreModeReplace: restoreModeReplace ?? this.restoreModeReplace,
      createdDate: createdDate ?? this.createdDate,
      backupVersion: backupVersion ?? this.backupVersion,
      dbVersion: dbVersion ?? this.dbVersion,
      appVersion: appVersion ?? this.appVersion,
      userEmail: userEmail ?? this.userEmail,
      userUid: userUid ?? this.userUid,
      numExpenses: numExpenses ?? this.numExpenses,
      numCategories: numCategories ?? this.numCategories,
      numPaymentMethods: numPaymentMethods ?? this.numPaymentMethods,
      isProfileAvailable: isProfileAvailable ?? this.isProfileAvailable,
      estRestoreSize: estRestoreSize ?? this.estRestoreSize,
    );
  }
}

@riverpod
class BackupController extends _$BackupController {
  @override
  BackupState build() {
    return BackupState();
  }

  void toggleRestoreMode(bool replace) {
    state = state.copyWith(restoreModeReplace: replace);
  }

  Future<void> runBackupFlow({
    required void Function(String message) onProgress,
    required Future<String?> Function() onDirectoryPickerRequired,
    required void Function(String filePath) onSuccess,
    required void Function(String errorMessage) onFailure,
  }) async {
    state = state.copyWith(isProcessing: true);

    final generateResult = await ref.read(generateBackupUseCaseProvider)();
    if (generateResult.isFailure) {
      state = state.copyWith(isProcessing: false);
      onFailure(generateResult.failure.message);
      return;
    }

    final jsonContent = generateResult.success;
    onProgress('Preparing data...');

    try {
      await _stageDelay(onProgress, 'Collecting expenses...', 500);
      await _stageDelay(onProgress, 'Preparing backup...', 500);
      await _stageDelay(onProgress, 'Compressing...', 500);
      await _stageDelay(onProgress, 'Finalizing...', 500);
      await _stageDelay(onProgress, 'Saving file...', 500);

      var saveResult = await ref.read(saveBackupFileUseCaseProvider)(jsonContent);

      if (saveResult.isFailure && saveResult.failure.message.contains('Downloads directory not available')) {
        onProgress('Please choose a folder to save the backup.');
        final selectedDirectory = await onDirectoryPickerRequired();
        if (selectedDirectory == null || selectedDirectory.isEmpty) {
          state = state.copyWith(isProcessing: false);
          onFailure('No directory was chosen for the backup.');
          return;
        }

        onProgress('Saving backup file...');
        await Future.delayed(const Duration(milliseconds: 300));
        saveResult = await ref.read(saveBackupFileUseCaseProvider)(jsonContent, customDirectoryPath: selectedDirectory);
      }

      if (saveResult.isSuccess) {
        final filePath = saveResult.success;
        onSuccess(filePath);
      } else {
        onFailure(saveResult.failure.message);
      }
    } catch (e) {
      onFailure(e.toString());
    } finally {
      state = state.copyWith(isProcessing: false);
    }
  }

  Future<void> pickAndValidateBackupFile({
    required void Function(String message) onProgress,
    required void Function(String title, String message) onError,
    required void Function() onSuccess,
  }) async {
    state = state.copyWith(isProcessing: true);
    try {
      final pickResult = await ref.read(selectBackupFileUseCaseProvider)();
      if (pickResult.isFailure) {
        onError('File Pick Error', pickResult.failure.message);
        return;
      }

      final path = pickResult.success;
      if (path == null) return;

      onProgress('Reading backup file...');
      await Future.delayed(const Duration(milliseconds: 400));

      final readResult = await ref.read(readBackupUseCaseProvider)(path);
      if (readResult.isFailure) {
        onError('Read Error', readResult.failure.message);
        return;
      }

      onProgress('Validating backup format...');
      await Future.delayed(const Duration(milliseconds: 300));

      final valResult = await ref.read(validateBackupUseCaseProvider)(readResult.success);
      if (valResult.isFailure) {
        onError('Validation Failed', valResult.failure.message);
        return;
      }

      final backupData = valResult.success;
      final metadata = backupData['metadata'] as Map<String, dynamic>;
      final data = backupData['data'] as Map<String, dynamic>;

      final expensesList = data['expenses'] as List?;
      final categoriesList = data['categories'] as List?;
      final paymentMethodsList = data['payment_methods'] as List?;
      final profile = data['profile'];

      final sizeInBytes = jsonEncode(backupData).length;

      final userResult = await ref.read(getCurrentUserUseCaseProvider)();
      final userEmail = userResult.fold((user) => user?.email ?? 'Unknown', (_) => 'Unknown');

      state = state.copyWith(
        selectedBackupPath: path,
        backupFileName: p.basename(path),
        backupMap: backupData,
        createdDate: metadata['created_time'] ?? 'Unknown',
        backupVersion: metadata['backup_version'] ?? '1.0',
        dbVersion: metadata['database_version'] ?? 4,
        appVersion: metadata['app_version'] ?? '1.0.0',
        userUid: metadata['user_uid'] ?? '',
        userEmail: userEmail,
        numExpenses: expensesList?.length ?? 0,
        numCategories: categoriesList?.length ?? 0,
        numPaymentMethods: paymentMethodsList?.length ?? 0,
        isProfileAvailable: profile != null,
        estRestoreSize: _formatSize(sizeInBytes),
      );

      onSuccess();
    } catch (e) {
      onError('Error', e.toString());
    } finally {
      state = state.copyWith(isProcessing: false);
    }
  }

  Future<void> executeRestoreFlow({
    required void Function(String message) onProgress,
    required void Function(String title, String message) onError,
    required void Function() onSuccess,
  }) async {
    final dataMap = state.backupMap;
    if (dataMap == null) return;

    state = state.copyWith(isRestoring: true);
    onProgress('Preparing restore...');

    try {
      await _stageDelay(onProgress, 'Reading backup...', 350);
      await _stageDelay(onProgress, 'Validating data...', 350);

      // Perform a SINGLE call to restoreDatabase instead of multiple redundant calls!
      await _stageDelay(onProgress, 'Restoring database records...', 350);
      final dbResult = await ref.read(restoreDatabaseUseCaseProvider)(dataMap, replaceMode: state.restoreModeReplace);
      if (dbResult.isFailure) {
        onError('Restore Failed', dbResult.failure.message);
        return;
      }

      // Restore settings
      await _stageDelay(onProgress, 'Updating settings...', 350);
      final dataSection = dataMap['data'] as Map<String, dynamic>;
      final settingsMap = dataSection['settings'] as Map<String, dynamic>?;
      if (settingsMap != null) {
        final settingsResult = await ref.read(restoreSettingsUseCaseProvider)(settingsMap);
        if (settingsResult.isFailure) {
          onError('Settings Restore Failed', settingsResult.failure.message);
          return;
        }
      }

      await _stageDelay(onProgress, 'Finalizing...', 350);
      await _stageDelay(onProgress, 'Refreshing application...', 350);

      // Synchronize controller states
      await _reloadControllers();

      await _stageDelay(onProgress, 'Completed.', 200);
      onSuccess();
    } catch (e) {
      onError('Unexpected Error', e.toString());
    } finally {
      state = state.copyWith(isRestoring: false);
    }
  }

  Future<void> _stageDelay(void Function(String message) progressCallback, String message, int ms) async {
    await Future.delayed(Duration(milliseconds: ms));
    progressCallback(message);
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _reloadControllers() async {
    await ref.read(settingsControllerProvider.notifier).initPreferences();
    await ref.read(profileControllerProvider.notifier).loadProfile();
    await ref.read(categoryControllerProvider.notifier).loadCategories();
    await ref.read(expenseControllerProvider.notifier).loadExpenses();
    await ref.read(budgetControllerProvider.notifier).loadBudgets();
  }
}

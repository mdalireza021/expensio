import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/services/app_notification_service.dart';
import '../../../../core/widgets/loading_dialog.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../budget/presentation/controllers/budget_controller.dart';
import '../../../category/presentation/controllers/category_controller.dart';
import '../../../expense/presentation/controllers/expense_controller.dart';
import '../../../settings/presentation/controllers/profile_controller.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';
import '../providers/backup_providers.dart';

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

  Future<void> runBackupFlow(BuildContext context) async {
    state = state.copyWith(isProcessing: true);

    final generateResult = await ref.read(generateBackupUseCaseProvider)();
    if (!context.mounted) return;
    if (generateResult.isFailure) {
      state = state.copyWith(isProcessing: false);
      AppNotificationService.showError(
        title: 'Backup Failed',
        message: generateResult.failure.message,
      );
      return;
    }

    final jsonContent = generateResult.success;
    final statusNotifier = LoadingDialog.show(context, initialMessage: 'Preparing data...');

    try {
      await _stageDelay(statusNotifier, 'Collecting expenses...', 500);
      await _stageDelay(statusNotifier, 'Preparing backup...', 500);
      await _stageDelay(statusNotifier, 'Compressing...', 500);
      await _stageDelay(statusNotifier, 'Finalizing...', 500);
      await _stageDelay(statusNotifier, 'Saving file...', 500);

      var saveResult = await ref.read(saveBackupFileUseCaseProvider)(jsonContent);

      if (!context.mounted) return;

      if (saveResult.isFailure && saveResult.failure.message.contains('Downloads directory not available')) {
        LoadingDialog.hide(context);
        AppNotificationService.showInfo(
          title: 'Storage Restricted',
          message: 'Please choose a folder to save the backup.',
        );

        final selectedDirectory = await FilePicker.platform.getDirectoryPath();
        if (selectedDirectory == null || selectedDirectory.isEmpty) {
          state = state.copyWith(isProcessing: false);
          AppNotificationService.showWarning(
            title: 'Backup Cancelled',
            message: 'No directory was chosen for the backup.',
          );
          return;
        }

        if (!context.mounted) return;
        LoadingDialog.show(context, initialMessage: 'Saving backup file...');
        await Future.delayed(const Duration(milliseconds: 300));
        saveResult = await ref.read(saveBackupFileUseCaseProvider)(jsonContent, customDirectoryPath: selectedDirectory);
        if (!context.mounted) return;
        LoadingDialog.hide(context);
      } else {
        LoadingDialog.hide(context);
      }

      if (saveResult.isSuccess) {
        final filePath = saveResult.success;
        if (context.mounted) {
          _showSuccessDialog(context, filePath);
        }
        AppNotificationService.showSuccess(
          title: 'Backup Created',
          message: 'Local backup file generated successfully.',
        );
      } else {
        AppNotificationService.showError(
          title: 'Save Failed',
          message: saveResult.failure.message,
        );
      }
    } catch (e) {
      if (context.mounted) {
        LoadingDialog.hide(context);
      }
      AppNotificationService.showError(
        title: 'Error Occurred',
        message: e.toString(),
      );
    } finally {
      state = state.copyWith(isProcessing: false);
    }
  }

  Future<void> pickAndValidateBackupFile(BuildContext context) async {
    state = state.copyWith(isProcessing: true);
    try {
      final pickResult = await ref.read(selectBackupFileUseCaseProvider)();
      if (!context.mounted) return;
      if (pickResult.isFailure) {
        AppNotificationService.showError(
          title: 'File Pick Error',
          message: pickResult.failure.message,
        );
        return;
      }

      final path = pickResult.success;
      if (path == null) return;

      // Display validation loader
      final statusNotifier = LoadingDialog.show(context, initialMessage: 'Reading backup file...');
      await Future.delayed(const Duration(milliseconds: 400));

      final readResult = await ref.read(readBackupUseCaseProvider)(path);
      if (!context.mounted) return;
      if (readResult.isFailure) {
        LoadingDialog.hide(context);
        AppNotificationService.showError(
          title: 'Read Error',
          message: readResult.failure.message,
        );
        return;
      }

      statusNotifier.value = 'Validating backup format...';
      await Future.delayed(const Duration(milliseconds: 300));

      final valResult = await ref.read(validateBackupUseCaseProvider)(readResult.success);
      if (!context.mounted) return;
      LoadingDialog.hide(context);

      if (valResult.isFailure) {
        _showErrorDialog(context, 'Validation Failed', valResult.failure.message);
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

      if (context.mounted) {
        context.push('/restore');
      }
    } catch (e) {
      AppNotificationService.showError(title: 'Error', message: e.toString());
    } finally {
      state = state.copyWith(isProcessing: false);
    }
  }

  Future<void> executeRestoreFlow(BuildContext context) async {
    final dataMap = state.backupMap;
    if (dataMap == null) return;

    state = state.copyWith(isRestoring: true);
    final statusNotifier = LoadingDialog.show(context, initialMessage: 'Preparing restore...');

    try {
      await _stageDelay(statusNotifier, 'Reading backup...', 350);
      await _stageDelay(statusNotifier, 'Validating data...', 350);

      // Restore profile
      await _stageDelay(statusNotifier, 'Restoring profile...', 350);
      final profileResult = await ref.read(restoreProfileUseCaseProvider)(dataMap, replaceMode: state.restoreModeReplace);
      if (!context.mounted) return;
      if (profileResult.isFailure) {
        LoadingDialog.hide(context);
        AppNotificationService.showError(title: 'Restore Failed', message: profileResult.failure.message);
        return;
      }

      // Restore category/payment/expenses
      await _stageDelay(statusNotifier, 'Restoring categories...', 350);
      await _stageDelay(statusNotifier, 'Restoring expenses...', 350);
      final dbResult = await ref.read(restoreDatabaseUseCaseProvider)(dataMap, replaceMode: state.restoreModeReplace);
      if (!context.mounted) return;
      if (dbResult.isFailure) {
        LoadingDialog.hide(context);
        AppNotificationService.showError(title: 'Restore Failed', message: dbResult.failure.message);
        return;
      }

      // Restore settings
      await _stageDelay(statusNotifier, 'Updating settings...', 350);
      final dataSection = dataMap['data'] as Map<String, dynamic>;
      final settingsMap = dataSection['settings'] as Map<String, dynamic>?;
      if (settingsMap != null) {
        final settingsResult = await ref.read(restoreSettingsUseCaseProvider)(settingsMap);
        if (!context.mounted) return;
        if (settingsResult.isFailure) {
          LoadingDialog.hide(context);
          AppNotificationService.showError(title: 'Settings Restore Failed', message: settingsResult.failure.message);
          return;
        }
      }

      await _stageDelay(statusNotifier, 'Finalizing...', 350);
      await _stageDelay(statusNotifier, 'Refreshing application...', 350);

      // Synchronize controller states
      await _reloadControllers();

      await _stageDelay(statusNotifier, 'Completed.', 200);
      if (context.mounted) {
        LoadingDialog.hide(context);
        context.pop(); // Leave Restore Details Page
        _showRestoreSuccessDialog(context);
      }

      AppNotificationService.showSuccess(
        title: 'Restore Successful',
        message: 'Your personal finance ledger has been restored.',
      );
    } catch (e) {
      if (context.mounted) {
        LoadingDialog.hide(context);
      }
      AppNotificationService.showError(title: 'Unexpected Error', message: e.toString());
    } finally {
      state = state.copyWith(isRestoring: false);
    }
  }

  Future<void> _stageDelay(ValueNotifier<String> notifier, String message, int ms) async {
    await Future.delayed(Duration(milliseconds: ms));
    notifier.value = message;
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

  void _showErrorDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.error_outline_rounded, color: Colors.red, size: 28),
              const SizedBox(width: 10),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _showSuccessDialog(BuildContext context, String filePath) {
    showDialog(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;

        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.green, size: 28),
              const SizedBox(width: 10),
              Text(
                'Backup Successful',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'All local databases and app settings have been exported.',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              const Text(
                'File Location:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
                ),
                child: SelectableText(
                  filePath,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: isDark ? Colors.greenAccent : Colors.green[800],
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _showRestoreSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;

        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.green, size: 28),
              SizedBox(width: 10),
              Text('Restore Completed', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your database and settings have been restored successfully.',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 20),
              Text(
                'RESTORED RECORDS:',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
              ),
              const SizedBox(height: 8),
              _buildStatsRow('Expenses', '${state.numExpenses} records'),
              _buildStatsRow('Categories', '${state.numCategories} records'),
              _buildStatsRow('Payment Methods', '${state.numPaymentMethods} records'),
              _buildStatsRow('Settings', 'Restored successfully'),
              _buildStatsRow('User Profile', state.isProfileAvailable ? 'Restored' : 'No cache profile in backup'),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                context.go('/');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Continue to Dashboard'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatsRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey)),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import '../../../../core/services/app_notification_service.dart';
import '../../../../core/widgets/loading_dialog.dart';
import '../../../budget/presentation/controllers/budget_controller.dart';
import '../../../category/presentation/controllers/category_controller.dart';
import '../../../expense/presentation/controllers/expense_controller.dart';
import '../../../settings/presentation/controllers/profile_controller.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';
import '../../domain/usecases/generate_backup_usecase.dart';
import '../../domain/usecases/save_backup_file_usecase.dart';
import '../../domain/usecases/select_backup_file_usecase.dart';
import '../../domain/usecases/read_backup_usecase.dart';
import '../../domain/usecases/validate_backup_usecase.dart';
import '../../domain/usecases/restore_database_usecase.dart';
import '../../domain/usecases/restore_profile_usecase.dart';
import '../../domain/usecases/restore_expenses_usecase.dart';
import '../../domain/usecases/restore_categories_usecase.dart';
import '../../domain/usecases/restore_settings_usecase.dart';

class BackupController extends GetxController {
  final GenerateBackupUseCase generateBackupUseCase;
  final SaveBackupFileUseCase saveBackupFileUseCase;
  final SelectBackupFileUseCase selectBackupFileUseCase;
  final ReadBackupUseCase readBackupUseCase;
  final ValidateBackupUseCase validateBackupUseCase;
  final RestoreDatabaseUseCase restoreDatabaseUseCase;
  final RestoreProfileUseCase restoreProfileUseCase;
  final RestoreExpensesUseCase restoreExpensesUseCase;
  final RestoreCategoriesUseCase restoreCategoriesUseCase;
  final RestoreSettingsUseCase restoreSettingsUseCase;

  BackupController({
    required this.generateBackupUseCase,
    required this.saveBackupFileUseCase,
    required this.selectBackupFileUseCase,
    required this.readBackupUseCase,
    required this.validateBackupUseCase,
    required this.restoreDatabaseUseCase,
    required this.restoreProfileUseCase,
    required this.restoreExpensesUseCase,
    required this.restoreCategoriesUseCase,
    required this.restoreSettingsUseCase,
  });

  // State flags
  final isProcessing = false.obs;
  final isRestoring = false.obs;
  
  // Backup information details mapping
  final selectedBackupPath = ''.obs;
  final backupFileName = ''.obs;
  final backupMap = Rxn<Map<String, dynamic>>();
  final restoreModeReplace = false.obs; // false = Merge, true = Replace

  final createdDate = ''.obs;
  final backupVersion = ''.obs;
  final dbVersion = 0.obs;
  final appVersion = ''.obs;
  final userEmail = ''.obs;
  final userUid = ''.obs;

  final numExpenses = 0.obs;
  final numCategories = 0.obs;
  final numPaymentMethods = 0.obs;
  final isProfileAvailable = false.obs;
  final estRestoreSize = ''.obs;

  // ----------------------------------------------------
  // BACKUP OPERATIONS
  // ----------------------------------------------------

  Future<void> runBackupFlow(BuildContext context) async {
    isProcessing.value = true;

    final generateResult = await generateBackupUseCase();
    if (generateResult.isFailure) {
      isProcessing.value = false;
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

      var saveResult = await saveBackupFileUseCase(jsonContent);

      if (saveResult.isFailure && saveResult.failure.message.contains('Downloads directory not available')) {
        LoadingDialog.hide(context);
        AppNotificationService.showInfo(
          title: 'Storage Restricted',
          message: 'Please choose a folder to save the backup.',
        );

        final selectedDirectory = await FilePicker.platform.getDirectoryPath();
        if (selectedDirectory == null || selectedDirectory.isEmpty) {
          isProcessing.value = false;
          AppNotificationService.showWarning(
            title: 'Backup Cancelled',
            message: 'No directory was chosen for the backup.',
          );
          return;
        }

        LoadingDialog.show(context, initialMessage: 'Saving backup file...');
        await Future.delayed(const Duration(milliseconds: 300));
        saveResult = await saveBackupFileUseCase(jsonContent, customDirectoryPath: selectedDirectory);
        LoadingDialog.hide(context);
      } else {
        LoadingDialog.hide(context);
      }

      if (saveResult.isSuccess) {
        final filePath = saveResult.success;
        _showSuccessDialog(context, filePath);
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
      LoadingDialog.hide(context);
      AppNotificationService.showError(
        title: 'Error Occurred',
        message: e.toString(),
      );
    } finally {
      isProcessing.value = false;
    }
  }

  // ----------------------------------------------------
  // RESTORE OPERATIONS
  // ----------------------------------------------------

  Future<void> pickAndValidateBackupFile(BuildContext context) async {
    isProcessing.value = true;
    try {
      final pickResult = await selectBackupFileUseCase();
      if (pickResult.isFailure) {
        AppNotificationService.showError(
          title: 'File Pick Error',
          message: pickResult.failure.message,
        );
        return;
      }

      final path = pickResult.success;
      if (path == null) return; // User cancelled file selection

      selectedBackupPath.value = path;
      backupFileName.value = p.basename(path);

      // Display validation backdrop loader
      final statusNotifier = LoadingDialog.show(context, initialMessage: 'Reading backup file...');
      await Future.delayed(const Duration(milliseconds: 400));

      final readResult = await readBackupUseCase(path);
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

      final valResult = await validateBackupUseCase(readResult.success);
      LoadingDialog.hide(context);

      if (valResult.isFailure) {
        _showErrorDialog(context, 'Validation Failed', valResult.failure.message);
        return;
      }

      final backupData = valResult.success;
      backupMap.value = backupData;

      final metadata = backupData['metadata'] as Map<String, dynamic>;
      final data = backupData['data'] as Map<String, dynamic>;

      createdDate.value = metadata['created_time'] ?? 'Unknown';
      backupVersion.value = metadata['backup_version'] ?? '1.0';
      dbVersion.value = metadata['database_version'] ?? 4;
      appVersion.value = metadata['app_version'] ?? '1.0.0';
      userUid.value = metadata['user_uid'] ?? '';
      userEmail.value = FirebaseAuth.instance.currentUser?.email ?? 'Unknown';

      final expensesList = data['expenses'] as List?;
      final categoriesList = data['categories'] as List?;
      final paymentMethodsList = data['payment_methods'] as List?;
      final profile = data['profile'];

      numExpenses.value = expensesList?.length ?? 0;
      numCategories.value = categoriesList?.length ?? 0;
      numPaymentMethods.value = paymentMethodsList?.length ?? 0;
      isProfileAvailable.value = profile != null;

      final sizeInBytes = jsonEncode(backupData).length;
      estRestoreSize.value = _formatSize(sizeInBytes);

      // Navigate to premium Restore details page
      Get.toNamed('/restore');
    } catch (e) {
      AppNotificationService.showError(title: 'Error', message: e.toString());
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> executeRestoreFlow(BuildContext context) async {
    final dataMap = backupMap.value;
    if (dataMap == null) return;

    isRestoring.value = true;
    final statusNotifier = LoadingDialog.show(context, initialMessage: 'Preparing restore...');
    
    try {
      await _stageDelay(statusNotifier, 'Reading backup...', 350);
      await _stageDelay(statusNotifier, 'Validating data...', 350);

      // Restore profile
      await _stageDelay(statusNotifier, 'Restoring profile...', 350);
      final profileResult = await restoreProfileUseCase(dataMap, replaceMode: restoreModeReplace.value);
      if (profileResult.isFailure) {
        LoadingDialog.hide(context);
        AppNotificationService.showError(title: 'Restore Failed', message: profileResult.failure.message);
        return;
      }

      // Restore category/payment/expenses
      await _stageDelay(statusNotifier, 'Restoring categories...', 350);
      await _stageDelay(statusNotifier, 'Restoring expenses...', 350);
      final dbResult = await restoreDatabaseUseCase(dataMap, replaceMode: restoreModeReplace.value);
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
        final settingsResult = await restoreSettingsUseCase(settingsMap);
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
      LoadingDialog.hide(context);

      Get.back(); // Navigate out of RestorePage
      _showRestoreSuccessDialog(context);

      AppNotificationService.showSuccess(
        title: 'Restore Successful',
        message: 'Your personal finance ledger has been restored.',
      );
    } catch (e) {
      LoadingDialog.hide(context);
      AppNotificationService.showError(title: 'Unexpected Error', message: e.toString());
    } finally {
      isRestoring.value = false;
    }
  }

  // Helper helpers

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
    if (Get.isRegistered<SettingsController>()) {
      await Get.find<SettingsController>().initPreferences();
    }
    if (Get.isRegistered<ProfileController>()) {
      await Get.find<ProfileController>().loadProfile();
    }
    if (Get.isRegistered<CategoryController>()) {
      await Get.find<CategoryController>().loadCategories();
    }
    if (Get.isRegistered<ExpenseController>()) {
      await Get.find<ExpenseController>().loadExpenses();
    }
    if (Get.isRegistered<BudgetController>()) {
      await Get.find<BudgetController>().loadBudgets();
    }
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
              _buildStatsRow('Expenses', '${numExpenses.value} records'),
              _buildStatsRow('Categories', '${numCategories.value} records'),
              _buildStatsRow('Payment Methods', '${numPaymentMethods.value} records'),
              _buildStatsRow('Settings', 'Restored successfully'),
              _buildStatsRow('User Profile', isProfileAvailable.value ? 'Restored' : 'No cache profile in backup'),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                Get.offAllNamed('/'); // Navigate to dashboard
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

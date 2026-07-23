import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/services/app_notification_service.dart';
import '../../../../core/widgets/loading_dialog.dart';
import '../../domain/usecases/generate_backup_usecase.dart';
import '../../domain/usecases/save_backup_file_usecase.dart';

class BackupController extends GetxController {
  final GenerateBackupUseCase generateBackupUseCase;
  final SaveBackupFileUseCase saveBackupFileUseCase;

  BackupController({
    required this.generateBackupUseCase,
    required this.saveBackupFileUseCase,
  });

  final isProcessing = false.obs;

  Future<void> runBackupFlow(BuildContext context) async {
    isProcessing.value = true;

    // 1. Generate Backup JSON string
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

    // 2. Show the premium BackdropFilter LoadingDialog
    final statusNotifier = LoadingDialog.show(context, initialMessage: 'Preparing data...');

    try {
      // 3. Simulate processing delay stages
      await _stageDelay(statusNotifier, 'Collecting expenses...', 500);
      await _stageDelay(statusNotifier, 'Preparing backup...', 500);
      await _stageDelay(statusNotifier, 'Compressing...', 500);
      await _stageDelay(statusNotifier, 'Finalizing...', 500);
      await _stageDelay(statusNotifier, 'Saving file...', 500);

      // 4. Try to save to default location
      var saveResult = await saveBackupFileUseCase(jsonContent);

      // 5. Fallback to File Picker if default folder is unavailable
      if (saveResult.isFailure && saveResult.failure.message.contains('Downloads directory not available')) {
        // Hide loading dialog to allow file picker modal
        LoadingDialog.hide(context);

        AppNotificationService.showInfo(
          title: 'Storage Restricted',
          message: 'Please choose a folder to save the backup.',
        );

        // Let user choose directory path using File Picker
        final selectedDirectory = await FilePicker.platform.getDirectoryPath();
        
        if (selectedDirectory == null || selectedDirectory.isEmpty) {
          isProcessing.value = false;
          AppNotificationService.showWarning(
            title: 'Backup Cancelled',
            message: 'No directory was chosen for the backup.',
          );
          return;
        }

        // Reshow loading dialog for final write
        LoadingDialog.show(context, initialMessage: 'Saving backup file...');
        await Future.delayed(const Duration(milliseconds: 300));
        saveResult = await saveBackupFileUseCase(jsonContent, customDirectoryPath: selectedDirectory);
        LoadingDialog.hide(context);
      } else {
        // Hide loading dialog
        LoadingDialog.hide(context);
      }

      // 6. Handle final result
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

  Future<void> _stageDelay(ValueNotifier<String> notifier, String message, int ms) async {
    await Future.delayed(Duration(milliseconds: ms));
    notifier.value = message;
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
}

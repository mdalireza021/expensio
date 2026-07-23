import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/app_colors.dart';

enum NotificationType { success, error, warning, info }

class AppNotificationService {
  static void showSuccess({required String title, required String message}) {
    _show(
      title: title,
      message: message,
      type: NotificationType.success,
    );
  }

  static void showError({required String title, required String message}) {
    _show(
      title: title,
      message: message,
      type: NotificationType.error,
    );
  }

  static void showWarning({required String title, required String message}) {
    _show(
      title: title,
      message: message,
      type: NotificationType.warning,
    );
  }

  static void showInfo({required String title, required String message}) {
    _show(
      title: title,
      message: message,
      type: NotificationType.info,
    );
  }

  static void _show({
    required String title,
    required String message,
    required NotificationType type,
  }) {
    final context = Get.context;
    if (context == null) return;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color bgColor;
    Color iconColor;
    IconData iconData;

    switch (type) {
      case NotificationType.success:
        bgColor = isDark ? const Color(0xFF0F2E22) : const Color(0xFFE8F5E9);
        iconColor = AppColors.success;
        iconData = Icons.check_circle_rounded;
        break;
      case NotificationType.error:
        bgColor = isDark ? const Color(0xFF3B1515) : const Color(0xFFFFEBEE);
        iconColor = AppColors.error;
        iconData = Icons.error_rounded;
        break;
      case NotificationType.warning:
        bgColor = isDark ? const Color(0xFF332009) : const Color(0xFFFFF8E1);
        iconColor = AppColors.accent;
        iconData = Icons.warning_rounded;
        break;
      case NotificationType.info:
        bgColor = isDark ? const Color(0xFF102035) : const Color(0xFFE3F2FD);
        iconColor = AppColors.info;
        iconData = Icons.info_rounded;
        break;
    }

    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final secondaryTextColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    Get.rawSnackbar(
      titleText: Text(
        title,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
      messageText: Text(
        message,
        style: TextStyle(
          color: secondaryTextColor,
          fontSize: 13,
        ),
      ),
      icon: Container(
        margin: const EdgeInsets.only(left: 8, right: 4),
        child: Icon(
          iconData,
          color: iconColor,
          size: 26,
        ),
      ),
      backgroundColor: bgColor,
      borderRadius: 16,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 3),
      barBlur: 0,
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
      boxShadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08),
          blurRadius: 16,
          offset: const Offset(0, 8),
        ),
      ],
      leftBarIndicatorColor: iconColor,
    );
  }
}

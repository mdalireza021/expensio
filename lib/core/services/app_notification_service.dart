import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../routes/router.dart';

enum NotificationType { success, error, warning, info }

class AppNotificationService {
  static OverlayEntry? _activeOverlay;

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
    final context = rootNavigatorKey.currentContext;
    if (context == null) return;

    // Dismiss active notification first
    _activeOverlay?.remove();
    _activeOverlay = null;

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

    final overlay = Overlay.of(context);
    final entry = OverlayEntry(
      builder: (context) {
        return _NotificationWidget(
          title: title,
          message: message,
          bgColor: bgColor,
          iconColor: iconColor,
          textColor: textColor,
          secondaryTextColor: secondaryTextColor,
          iconData: iconData,
          onDismiss: () {
            _activeOverlay?.remove();
            _activeOverlay = null;
          },
        );
      },
    );

    _activeOverlay = entry;
    overlay.insert(entry);

    // Auto-dismiss after 3.5 seconds
    Future.delayed(const Duration(milliseconds: 3500), () {
      if (_activeOverlay == entry) {
        entry.remove();
        _activeOverlay = null;
      }
    });
  }
}

class _NotificationWidget extends StatefulWidget {
  final String title;
  final String message;
  final Color bgColor;
  final Color iconColor;
  final Color textColor;
  final Color secondaryTextColor;
  final IconData iconData;
  final VoidCallback onDismiss;

  const _NotificationWidget({
    required this.title,
    required this.message,
    required this.bgColor,
    required this.iconColor,
    required this.textColor,
    required this.secondaryTextColor,
    required this.iconData,
    required this.onDismiss,
  });

  @override
  State<_NotificationWidget> createState() => _NotificationWidgetState();
}

class _NotificationWidgetState extends State<_NotificationWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0, -1.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _dismiss() {
    _controller.reverse().then((_) => widget.onDismiss());
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final topPadding = mediaQuery.padding.top + 12;

    return Positioned(
      top: topPadding,
      left: 16,
      right: 16,
      child: SlideTransition(
        position: _offsetAnimation,
        child: Material(
          color: Colors.transparent,
          child: Dismissible(
            key: UniqueKey(),
            direction: DismissDirection.horizontal,
            onDismissed: (_) => widget.onDismiss(),
            child: Container(
              decoration: BoxDecoration(
                color: widget.bgColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: IntrinsicHeight(
                  child: Row(
                    children: [
                      Container(
                        width: 6,
                        color: widget.iconColor,
                      ),
                      const SizedBox(width: 12),
                      Icon(widget.iconData, color: widget.iconColor, size: 26),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                widget.title,
                                style: TextStyle(
                                  color: widget.textColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.message,
                                style: TextStyle(
                                  color: widget.secondaryTextColor,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: _dismiss,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

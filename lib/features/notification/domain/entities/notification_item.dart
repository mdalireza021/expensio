import 'notification_type.dart';

class NotificationItem {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final Map<String, dynamic>? payload;
  final DateTime receivedTime;
  final bool isRead;
  final bool clicked;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    this.payload,
    required this.receivedTime,
    this.isRead = false,
    this.clicked = false,
  });

  NotificationItem copyWith({
    String? id,
    String? title,
    String? body,
    NotificationType? type,
    Map<String, dynamic>? payload,
    DateTime? receivedTime,
    bool? isRead,
    bool? clicked,
  }) {
    return NotificationItem(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      payload: payload ?? this.payload,
      receivedTime: receivedTime ?? this.receivedTime,
      isRead: isRead ?? this.isRead,
      clicked: clicked ?? this.clicked,
    );
  }
}

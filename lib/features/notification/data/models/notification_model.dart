import 'dart:convert';
import '../../domain/entities/notification_item.dart';
import '../../domain/entities/notification_type.dart';

class NotificationModel extends NotificationItem {
  const NotificationModel({
    required super.id,
    required super.title,
    required super.body,
    required super.type,
    super.payload,
    required super.receivedTime,
    super.isRead,
    super.clicked,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'type': type.value,
      'payload': payload != null ? json.encode(payload) : null,
      'received_time': receivedTime.toIso8601String(),
      'is_read': isRead ? 1 : 0,
      'clicked': clicked ? 1 : 0,
    };
  }

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    Map<String, dynamic>? parsedPayload;
    if (map['payload'] != null && map['payload'] is String) {
      try {
        parsedPayload = json.decode(map['payload'] as String) as Map<String, dynamic>?;
      } catch (_) {}
    }

    return NotificationModel(
      id: map['id'] as String,
      title: map['title'] as String,
      body: map['body'] as String,
      type: NotificationType.fromString(map['type'] as String),
      payload: parsedPayload,
      receivedTime: DateTime.parse(map['received_time'] as String),
      isRead: (map['is_read'] as int? ?? 0) == 1,
      clicked: (map['clicked'] as int? ?? 0) == 1,
    );
  }

  factory NotificationModel.fromEntity(NotificationItem entity) {
    return NotificationModel(
      id: entity.id,
      title: entity.title,
      body: entity.body,
      type: entity.type,
      payload: entity.payload,
      receivedTime: entity.receivedTime,
      isRead: entity.isRead,
      clicked: entity.clicked,
    );
  }
}

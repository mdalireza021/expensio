import 'dart:convert';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sqflite/sqflite.dart';

import '../../features/notification/domain/entities/notification_item.dart';
import '../../features/notification/domain/entities/notification_type.dart';
import '../../features/notification/presentation/controllers/notification_controller.dart';
import '../../features/notification/presentation/providers/notification_providers.dart';
import '../routes/router.dart';
import 'notification_router.dart';

part 'notification_service.g.dart';

// Top-level FCM Background Message Handler
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}

  try {
    final data = message.data;
    final notification = message.notification;

    final id = message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString();
    final title = notification?.title ?? data['title'] as String? ?? 'Expensio Alert';
    final body = notification?.body ?? data['body'] as String? ?? '';
    final type = data['type'] as String? ?? 'general';

    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'expensio.db');
    final db = await openDatabase(path);

    await db.insert(
      'notifications',
      {
        'id': id,
        'title': title,
        'body': body,
        'type': type,
        'payload': json.encode(data),
        'received_time': DateTime.now().toIso8601String(),
        'is_read': 0,
        'clicked': 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await db.close();
  } catch (e) {
    debugPrint('FCM Background Isolate Database Error: $e');
  }
}

@riverpod
NotificationService notificationService(NotificationServiceRef ref) {
  return NotificationService(ref);
}

class NotificationService {
  final Ref _ref;
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  NotificationService(this._ref);

  Future<void> initialize() async {
    // 1. Setup Background messaging handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // 2. Initialize Local Notifications
    await _initLocalNotifications();

    // 3. Listen to Foreground Messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // 4. Listen to App Open via Notification Tap (Background state)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleNotificationTap(message.data);
    });

    // 5. Setup Token Refresh Listener
    _fcm.onTokenRefresh.listen((token) async {
      await _ref.read(refreshFcmTokenUseCaseProvider)(token);
    });

    // 6. Request Permissions and get initial Token
    await requestPermissions();
    await fetchAndCacheToken();
  }

  Future<void> _initLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload != null) {
          try {
            final payloadMap = json.decode(response.payload!) as Map<String, dynamic>;
            _handleNotificationTap(payloadMap);
          } catch (e) {
            debugPrint('Failed to parse local notification response payload: $e');
          }
        }
      },
    );

    // Create Android Notification Channels
    await _createAndroidNotificationChannels();
  }

  Future<void> _createAndroidNotificationChannels() async {
    final androidPlugin = _localNotifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      final channels = [
        const AndroidNotificationChannel(
          'expensio_high_importance',
          'High Priority Alerts',
          description: 'Used for critical system actions.',
          importance: Importance.max,
        ),
        const AndroidNotificationChannel(
          'expensio_default',
          'General Notifications',
          description: 'Default informative alerts.',
          importance: Importance.defaultImportance,
        ),
        const AndroidNotificationChannel(
          'expensio_reminder',
          'Reminders',
          description: 'Used for daily recurring check-in reminders.',
          importance: Importance.high,
        ),
        const AndroidNotificationChannel(
          'expensio_promotion',
          'Offers & Promos',
          description: 'Special codes and feature marketing alerts.',
          importance: Importance.defaultImportance,
        ),
        const AndroidNotificationChannel(
          'expensio_expense',
          'Expense Notifications',
          description: 'Alerts relating to transactions and accounts.',
          importance: Importance.high,
        ),
        const AndroidNotificationChannel(
          'expensio_backup',
          'Backup Alerts',
          description: 'Backup warnings and exports success notification.',
          importance: Importance.high,
        ),
      ];

      for (final ch in channels) {
        await androidPlugin.createNotificationChannel(ch);
      }
    }
  }

  Future<void> requestPermissions() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      if (androidInfo.version.sdkInt >= 33) {
        final status = await Permission.notification.status;
        if (!status.isGranted) {
          await Permission.notification.request();
        }
      }
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      await _fcm.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: true, // Provisional capabilities
        sound: true,
      );

      await _localNotifications
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
    }
  }

  Future<void> fetchAndCacheToken() async {
    try {
      final token = await _fcm.getToken();
      if (token != null) {
        await _ref.read(refreshFcmTokenUseCaseProvider)(token);
        debugPrint('FCM Registration Token: $token');
      }
    } catch (e) {
      debugPrint('Failed to retrieve FCM Token: $e');
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final data = message.data;
    final notification = message.notification;

    final id = message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString();
    final title = notification?.title ?? data['title'] as String? ?? 'Expensio Notification';
    final body = notification?.body ?? data['body'] as String? ?? '';
    final type = NotificationType.fromString(data['type'] as String? ?? 'general');

    final item = NotificationItem(
      id: id,
      title: title,
      body: body,
      type: type,
      payload: data,
      receivedTime: DateTime.now(),
      isRead: false,
    );

    // Save to Database
    final saveResult = await _ref.read(notificationRepositoryProvider).saveNotification(item);
    saveResult.fold(
      (_) {
        // Refresh Notification Center UI list
        _ref.read(notificationControllerProvider.notifier).refresh();
      },
      (fail) => debugPrint('Foreground Notification Save Error: ${fail.message}'),
    );

    // Display Local Popup
    await _showLocalNotification(item);
  }

  Future<void> _showLocalNotification(NotificationItem item) async {
    final String channelId;
    switch (item.type) {
      case NotificationType.reminder:
        channelId = 'expensio_reminder';
        break;
      case NotificationType.expenseReminder:
        channelId = 'expensio_expense';
        break;
      case NotificationType.backupReminder:
        channelId = 'expensio_backup';
        break;
      case NotificationType.promotion:
        channelId = 'expensio_promotion';
        break;
      case NotificationType.information:
        channelId = 'expensio_default';
        break;
      default:
        channelId = 'expensio_high_importance';
        break;
    }

    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelId.replaceAll('expensio_', '').toUpperCase(),
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      id: item.id.hashCode,
      title: item.title,
      body: item.body,
      notificationDetails: details,
      payload: json.encode(item.payload),
    );
  }

  void _handleNotificationTap(Map<String, dynamic> payload) {
    // Navigate via router using active Root Navigator context
    final rootNavigator = rootNavigatorKey.currentContext;
    if (rootNavigator != null) {
      NotificationRouter.route(rootNavigator, payload);
    }
  }

  Future<void> checkTerminatedNotificationLaunch() async {
    final initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) {
      // Mark as clicked and route
      _handleNotificationTap(initialMessage.data);
    }
  }
}

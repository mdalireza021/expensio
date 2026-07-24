import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../../../../core/database/database_helper.dart';
import '../models/notification_model.dart';

abstract class NotificationLocalDataSource {
  Future<void> saveNotification(NotificationModel notification);
  Future<List<NotificationModel>> getNotifications({
    String? searchQuery,
    String? typeFilter,
    int limit = 50,
    int offset = 0,
  });
  Future<void> markAsRead(String id);
  Future<void> markAllAsRead();
  Future<void> deleteNotification(String id);
  Future<void> deleteAllNotifications();
  Future<int> getUnreadCount();
  
  // FCM Token SharedPreferences operations
  Future<String?> getFcmToken();
  Future<void> saveFcmToken(String token);
  Future<void> deleteFcmToken();
}

class NotificationLocalDataSourceImpl implements NotificationLocalDataSource {
  final DatabaseHelper dbHelper;
  final SharedPreferences sharedPreferences;
  static const String _fcmTokenKey = 'fcm_token_cache';

  NotificationLocalDataSourceImpl({
    required this.dbHelper,
    required this.sharedPreferences,
  });

  @override
  Future<void> saveNotification(NotificationModel notification) async {
    final db = await dbHelper.database;
    await db.insert(
      'notifications',
      notification.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List<NotificationModel>> getNotifications({
    String? searchQuery,
    String? typeFilter,
    int limit = 50,
    int offset = 0,
  }) async {
    final db = await dbHelper.database;
    
    String whereClause = '';
    List<dynamic> whereArgs = [];
    
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      whereClause += '(title LIKE ? OR body LIKE ?)';
      whereArgs.addAll(['%${searchQuery.trim()}%', '%${searchQuery.trim()}%']);
    }
    
    if (typeFilter != null && typeFilter.isNotEmpty && typeFilter.toLowerCase() != 'all') {
      if (whereClause.isNotEmpty) {
        whereClause += ' AND ';
      }
      whereClause += 'type = ?';
      whereArgs.add(typeFilter);
    }

    final List<Map<String, dynamic>> maps = await db.query(
      'notifications',
      where: whereClause.isNotEmpty ? whereClause : null,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: 'received_time DESC',
      limit: limit,
      offset: offset,
    );

    return maps.map((map) => NotificationModel.fromMap(map)).toList();
  }

  @override
  Future<void> markAsRead(String id) async {
    final db = await dbHelper.database;
    await db.update(
      'notifications',
      {'is_read': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> markAllAsRead() async {
    final db = await dbHelper.database;
    await db.update(
      'notifications',
      {'is_read': 1},
    );
  }

  @override
  Future<void> deleteNotification(String id) async {
    final db = await dbHelper.database;
    await db.delete(
      'notifications',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> deleteAllNotifications() async {
    final db = await dbHelper.database;
    await db.delete('notifications');
  }

  @override
  Future<int> getUnreadCount() async {
    final db = await dbHelper.database;
    final List<Map<String, dynamic>> result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM notifications WHERE is_read = 0',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  @override
  Future<String?> getFcmToken() async {
    return sharedPreferences.getString(_fcmTokenKey);
  }

  @override
  Future<void> saveFcmToken(String token) async {
    await sharedPreferences.setString(_fcmTokenKey, token);
  }

  @override
  Future<void> deleteFcmToken() async {
    await sharedPreferences.remove(_fcmTokenKey);
  }
}

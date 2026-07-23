import 'package:sqflite/sqflite.dart';
import '../../../../core/database/database_helper.dart';
import '../models/profile_model.dart';

abstract class ProfileLocalDataSource {
  Future<ProfileModel?> getProfile(String uid);
  Future<int> saveProfile(ProfileModel profile);
  Future<void> updateProfile(ProfileModel profile);
  Future<void> deleteProfile(String uid);
}

class ProfileLocalDataSourceImpl implements ProfileLocalDataSource {
  final DatabaseHelper dbHelper;

  ProfileLocalDataSourceImpl(this.dbHelper);

  @override
  Future<ProfileModel?> getProfile(String uid) async {
    final db = await dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'profile',
      where: 'id = ?',
      whereArgs: [uid],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return ProfileModel.fromMap(maps.first);
  }

  @override
  Future<int> saveProfile(ProfileModel profile) async {
    final db = await dbHelper.database;
    return await db.insert(
      'profile',
      profile.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> updateProfile(ProfileModel profile) async {
    final db = await dbHelper.database;
    await db.update(
      'profile',
      profile.toMap(),
      where: 'id = ?',
      whereArgs: [profile.id],
    );
  }

  @override
  Future<void> deleteProfile(String uid) async {
    final db = await dbHelper.database;
    await db.delete(
      'profile',
      where: 'id = ?',
      whereArgs: [uid],
    );
  }
}

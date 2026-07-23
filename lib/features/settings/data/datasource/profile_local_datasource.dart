import 'package:sqflite/sqflite.dart';
import '../../../../core/database/database_helper.dart';
import '../models/profile_model.dart';

abstract class ProfileLocalDataSource {
  Future<ProfileModel?> getProfile();
  Future<int> saveProfile(ProfileModel profile);
  Future<void> updateProfile(ProfileModel profile);
  Future<void> deleteProfile();
}

class ProfileLocalDataSourceImpl implements ProfileLocalDataSource {
  final DatabaseHelper dbHelper;

  ProfileLocalDataSourceImpl(this.dbHelper);

  @override
  Future<ProfileModel?> getProfile() async {
    final db = await dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('profile', limit: 1);
    if (maps.isEmpty) return null;
    return ProfileModel.fromMap(maps.first);
  }

  @override
  Future<int> saveProfile(ProfileModel profile) async {
    final db = await dbHelper.database;
    final profileMap = profile.toMap();
    // Ensure we force id = 1 to only ever maintain a single user profile row
    profileMap['id'] = 1;
    return await db.insert(
      'profile',
      profileMap,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> updateProfile(ProfileModel profile) async {
    final db = await dbHelper.database;
    final profileMap = profile.toMap();
    final id = profile.id ?? 1;
    profileMap['id'] = id;
    await db.update(
      'profile',
      profileMap,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> deleteProfile() async {
    final db = await dbHelper.database;
    await db.delete('profile');
  }
}

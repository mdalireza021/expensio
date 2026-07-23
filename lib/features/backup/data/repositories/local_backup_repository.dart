import 'dart:convert';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/repositories/backup_repository.dart';

class LocalBackupRepository implements BackupRepository {
  final DatabaseHelper _dbHelper;
  final FirebaseAuth _firebaseAuth;

  LocalBackupRepository({
    DatabaseHelper? dbHelper,
    FirebaseAuth? firebaseAuth,
  })  : _dbHelper = dbHelper ?? DatabaseHelper.instance,
        _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  @override
  Future<Result<String, Failure>> generateBackupJson() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return FailureResult(const AuthFailure('User must be authenticated to perform backups.'));
      }

      final db = await _dbHelper.database;

      // 1. Fetch data from all SQLite tables
      final List<Map<String, dynamic>> profileData = await db.query('profile');
      final List<Map<String, dynamic>> expensesData = await db.query('expenses');
      final List<Map<String, dynamic>> categoriesData = await db.query('categories');
      final List<Map<String, dynamic>> budgetsData = await db.query('budgets');
      final List<Map<String, dynamic>> paymentMethodsData = await db.query('payment_methods');

      // 2. Fetch SharedPreferences settings
      final prefs = await SharedPreferences.getInstance();
      final Map<String, dynamic> settingsData = {
        'is_dark_mode': prefs.getBool('is_dark_mode') ?? false,
        'currency': prefs.getString('currency') ?? '৳',
        'first_day_of_week': prefs.getString('first_day_of_week') ?? 'Monday',
        'default_payment_method_id': prefs.getInt('default_payment_method_id'),
        'default_category_id': prefs.getInt('default_category_id'),
      };

      // 3. Assemble JSON Payload
      final Map<String, dynamic> backupMap = {
        'metadata': {
          'app_version': '1.0.0', // Standard version placeholder
          'backup_version': '1.0',
          'created_time': DateTime.now().toIso8601String(),
          'database_version': 4,
          'user_uid': user.uid,
        },
        'data': {
          'profile': profileData.isNotEmpty ? profileData.first : null,
          'expenses': expensesData,
          'categories': categoriesData,
          'budgets': budgetsData,
          'payment_methods': paymentMethodsData,
          'settings': settingsData,
        }
      };

      // 4. Serialize to pretty JSON
      const encoder = JsonEncoder.withIndent('  ');
      final jsonString = encoder.convert(backupMap);

      return Success(jsonString);
    } catch (e) {
      return FailureResult(UnknownFailure('JSON conversion or database error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<String, Failure>> saveBackupFile(String jsonContent, {String? customDirectoryPath}) async {
    try {
      String? directoryPath = customDirectoryPath;

      // If no custom directory is specified, try the default Downloads directory
      if (directoryPath == null) {
        if (Platform.isAndroid || Platform.isIOS) {
          // On mobile, getDownloadsDirectory() might be null or unsupported
          try {
            final downloadsDir = await getDownloadsDirectory();
            directoryPath = downloadsDir?.path;
          } catch (_) {
            directoryPath = null;
          }
        } else {
          // On Desktop (Mac/Windows/Linux)
          final downloadsDir = await getDownloadsDirectory();
          directoryPath = downloadsDir?.path;
        }
      }

      // If we still don't have a path, we inform the caller to show a directory picker
      if (directoryPath == null || directoryPath.isEmpty) {
        return FailureResult(const CacheFailure('Downloads directory not available. Use directory picker.'));
      }

      final dir = Directory(directoryPath);
      if (!await dir.exists()) {
        return FailureResult(const CacheFailure('Target directory does not exist.'));
      }

      // Format filename: Expensio_Backup_YYYY_MM_DD_HH_MM_SS.json
      final timestamp = DateFormat('yyyy_MM_dd_HH_mm_ss').format(DateTime.now());
      final filename = 'Expensio_Backup_$timestamp.json';
      final file = File(p.join(directoryPath, filename));

      await file.writeAsString(jsonContent);

      return Success(file.path);
    } catch (e) {
      return FailureResult(UnknownFailure('File creation failed: ${e.toString()}'));
    }
  }
}

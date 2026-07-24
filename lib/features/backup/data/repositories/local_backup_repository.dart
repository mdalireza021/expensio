import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/repositories/backup_repository.dart';

class LocalBackupRepository implements BackupRepository {
  final DatabaseHelper _dbHelper;
  final AuthRepository _authRepository;

  LocalBackupRepository({
    required AuthRepository authRepository,
    DatabaseHelper? dbHelper,
  })  : _dbHelper = dbHelper ?? DatabaseHelper.instance,
        _authRepository = authRepository;

  @override
  Future<Result<String, Failure>> generateBackupJson() async {
    try {
      final userResult = await _authRepository.getCurrentUser();
      final user = userResult.fold((user) => user, (_) => null);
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

  @override
  Future<Result<String?, Failure>> selectBackupFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (result != null && result.files.single.path != null) {
        return Success(result.files.single.path);
      }
      return const Success(null); // Canceled by user
    } catch (e) {
      return FailureResult(UnknownFailure('File selection failed: ${e.toString()}'));
    }
  }

  @override
  Future<Result<Map<String, dynamic>, Failure>> readBackupFile(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return FailureResult(const CacheFailure('Backup file not found.'));
      }
      final jsonString = await file.readAsString();
      final Map<String, dynamic> data = jsonDecode(jsonString);
      return Success(data);
    } catch (e) {
      return FailureResult(UnknownFailure('Failed to read or parse JSON backup: ${e.toString()}'));
    }
  }

  @override
  Future<Result<Map<String, dynamic>, Failure>> validateBackup(Map<String, dynamic> backupData) async {
    try {
      // 1. Verify structure
      if (!backupData.containsKey('metadata') || !backupData.containsKey('data')) {
        return FailureResult(const ValidationFailure('Invalid backup structure: missing "metadata" or "data".'));
      }

      final metadata = backupData['metadata'];
      if (metadata is! Map<String, dynamic>) {
        return FailureResult(const ValidationFailure('Invalid metadata format.'));
      }

      // 2. Validate metadata fields
      final requiredFields = ['app_version', 'backup_version', 'database_version', 'user_uid', 'created_time'];
      for (final field in requiredFields) {
        if (!metadata.containsKey(field) || metadata[field] == null) {
          return FailureResult(ValidationFailure('Invalid metadata: missing required field "$field".'));
        }
      }

      // 3. User UID matching
      final userResult = await _authRepository.getCurrentUser();
      final currentUser = userResult.fold((user) => user, (_) => null);
      if (currentUser == null) {
        return FailureResult(const AuthFailure('User must be authenticated to validate backup.'));
      }
      final backupUid = metadata['user_uid'] as String;
      if (currentUser.uid != backupUid) {
        return FailureResult(ValidationFailure('Backup belongs to a different user account (UID mismatch).'));
      }

      // 4. Validate versions compatibility
      final dbVersion = metadata['database_version'];
      if (dbVersion is! int || dbVersion > 4) {
        return FailureResult(ValidationFailure('Unsupported database schema version ($dbVersion).'));
      }

      // 5. Data Section check
      final dataSection = backupData['data'];
      if (dataSection is! Map<String, dynamic>) {
        return FailureResult(const ValidationFailure('Invalid data section format.'));
      }

      return Success(backupData);
    } catch (e) {
      return FailureResult(UnknownFailure('Backup validation error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<void, Failure>> restoreDatabase(Map<String, dynamic> backupData, {required bool replaceMode}) async {
    try {
      final db = await _dbHelper.database;
      final data = backupData['data'] as Map<String, dynamic>;

      final profileMap = data['profile'];
      final expensesList = data['expenses'] as List?;
      final categoriesList = data['categories'] as List?;
      final budgetsList = data['budgets'] as List?;
      final paymentMethodsList = data['payment_methods'] as List?;

      // Wrap operations inside an SQLite Transaction
      await db.transaction((txn) async {
        if (replaceMode) {
          // Deletions inside transaction in reverse reference dependency order
          await txn.delete('expenses');
          await txn.delete('budgets');
          await txn.delete('categories');
          await txn.delete('payment_methods');
          await txn.delete('profile');

          // Profile
          if (profileMap != null) {
            await txn.insert('profile', Map<String, dynamic>.from(profileMap));
          }

          // Payment Methods
          if (paymentMethodsList != null) {
            for (final pm in paymentMethodsList) {
              await txn.insert('payment_methods', Map<String, dynamic>.from(pm));
            }
          }

          // Categories
          if (categoriesList != null) {
            for (final cat in categoriesList) {
              await txn.insert('categories', Map<String, dynamic>.from(cat));
            }
          }

          // Budgets
          if (budgetsList != null) {
            for (final b in budgetsList) {
              await txn.insert('budgets', Map<String, dynamic>.from(b));
            }
          }

          // Expenses
          if (expensesList != null) {
            for (final exp in expensesList) {
              await txn.insert('expenses', Map<String, dynamic>.from(exp));
            }
          }
        } else {
          // Merge Mode: update existing, add missing, skip duplicates
          // 1. Profile
          if (profileMap != null) {
            final pMap = Map<String, dynamic>.from(profileMap);
            final pId = pMap['id'];
            final existing = await txn.query('profile', where: 'id = ?', whereArgs: [pId]);
            if (existing.isNotEmpty) {
              await txn.update('profile', pMap, where: 'id = ?', whereArgs: [pId]);
            } else {
              await txn.insert('profile', pMap);
            }
          }

          // 2. Payment Methods (Merge: skip if id or name exists)
          if (paymentMethodsList != null) {
            for (final pm in paymentMethodsList) {
              final pmMap = Map<String, dynamic>.from(pm);
              final id = pmMap['id'];
              final name = pmMap['name'];
              final existing = await txn.query(
                'payment_methods',
                where: 'id = ? OR name = ?',
                whereArgs: [id, name],
              );
              if (existing.isEmpty) {
                await txn.insert('payment_methods', pmMap);
              }
            }
          }

          // 3. Categories (Merge: skip if id or name exists)
          if (categoriesList != null) {
            for (final cat in categoriesList) {
              final catMap = Map<String, dynamic>.from(cat);
              final id = catMap['id'];
              final name = catMap['name'];
              final existing = await txn.query(
                'categories',
                where: 'id = ? OR name = ?',
                whereArgs: [id, name],
              );
              if (existing.isEmpty) {
                await txn.insert('categories', catMap);
              }
            }
          }

          // 4. Budgets (Merge: skip if month matches)
          if (budgetsList != null) {
            for (final b in budgetsList) {
              final bMap = Map<String, dynamic>.from(b);
              final id = bMap['id'];
              final month = bMap['month'];
              final existing = await txn.query(
                'budgets',
                where: 'id = ? OR month = ?',
                whereArgs: [id, month],
              );
              if (existing.isEmpty) {
                await txn.insert('budgets', bMap);
              }
            }
          }

          // 5. Expenses (Merge: skip if id or signature match)
          if (expensesList != null) {
            for (final exp in expensesList) {
              final expMap = Map<String, dynamic>.from(exp);
              final id = expMap['id'];
              final existing = await txn.query(
                'expenses',
                where: 'id = ? OR (amount = ? AND expense_date = ? AND category_id = ? AND description = ?)',
                whereArgs: [
                  id,
                  expMap['amount'],
                  expMap['expense_date'],
                  expMap['category_id'],
                  expMap['description'],
                ],
              );
              if (existing.isEmpty) {
                await txn.insert('expenses', expMap);
              }
            }
          }
        }
      });

      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure('Database restore failed: ${e.toString()}'));
    }
  }

  @override
  Future<Result<void, Failure>> restoreSettings(Map<String, dynamic> settingsData) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (settingsData.containsKey('is_dark_mode')) {
        await prefs.setBool('is_dark_mode', settingsData['is_dark_mode'] as bool);
      }
      if (settingsData.containsKey('currency')) {
        await prefs.setString('currency', settingsData['currency'] as String);
      }
      if (settingsData.containsKey('first_day_of_week')) {
        await prefs.setString('first_day_of_week', settingsData['first_day_of_week'] as String);
      }
      if (settingsData.containsKey('default_payment_method_id') && settingsData['default_payment_method_id'] != null) {
        await prefs.setInt('default_payment_method_id', settingsData['default_payment_method_id'] as int);
      }
      if (settingsData.containsKey('default_category_id') && settingsData['default_category_id'] != null) {
        await prefs.setInt('default_category_id', settingsData['default_category_id'] as int);
      }

      return const Success(null);
    } catch (e) {
      return FailureResult(CacheFailure('Failed to restore settings: ${e.toString()}'));
    }
  }
}

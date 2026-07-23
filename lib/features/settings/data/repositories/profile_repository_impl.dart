import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/services/image_processor.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasource/profile_local_datasource.dart';
import '../models/profile_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileLocalDataSource localDataSource;
  final ImageProcessor imageProcessor;
  final FirebaseAuth _firebaseAuth;

  ProfileRepositoryImpl({
    required this.localDataSource,
    required this.imageProcessor,
    FirebaseAuth? firebaseAuth,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  String? get _currentUid => _firebaseAuth.currentUser?.uid;

  @override
  Future<Result<Profile?, Failure>> getProfile() async {
    try {
      final uid = _currentUid;
      if (uid == null) {
        return FailureResult(const AuthFailure('No authenticated user found.'));
      }
      final model = await localDataSource.getProfile(uid);
      return Success(model);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<int, Failure>> saveProfile(Profile profile) async {
    try {
      final uid = _currentUid;
      if (uid == null) {
        return FailureResult(const AuthFailure('No authenticated user found.'));
      }
      final model = ProfileModel.fromEntity(profile.copyWith(id: uid));
      final rowsAffected = await localDataSource.saveProfile(model);
      return Success(rowsAffected);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void, Failure>> updateProfile(Profile profile) async {
    try {
      final uid = _currentUid;
      if (uid == null) {
        return FailureResult(const AuthFailure('No authenticated user found.'));
      }
      final model = ProfileModel.fromEntity(profile.copyWith(id: uid));
      await localDataSource.updateProfile(model);
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void, Failure>> deleteProfile() async {
    try {
      final uid = _currentUid;
      if (uid == null) {
        return FailureResult(const AuthFailure('No authenticated user found.'));
      }
      final current = await localDataSource.getProfile(uid);
      if (current != null && current.avatarPath != null) {
        final file = File(current.avatarPath!);
        if (await file.exists()) {
          await file.delete();
        }
      }
      await localDataSource.deleteProfile(uid);
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<Profile, Failure>> resetProfile() async {
    try {
      final uid = _currentUid;
      if (uid == null) {
        return FailureResult(const AuthFailure('No authenticated user found.'));
      }
      final current = await localDataSource.getProfile(uid);
      if (current != null && current.avatarPath != null) {
        final file = File(current.avatarPath!);
        if (await file.exists()) {
          await oldFileDelete(file);
        }
      }
      await localDataSource.deleteProfile(uid);

      final defaultProfile = Profile(
        id: uid,
        fullName: '',
        email: _firebaseAuth.currentUser?.email ?? '',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      return Success(defaultProfile);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  Future<void> oldFileDelete(File file) async {
    try {
      await file.delete();
    } catch (_) {}
  }

  @override
  Future<Result<String, Failure>> updateAvatar(String sourcePath) async {
    try {
      final uid = _currentUid;
      if (uid == null) {
        return FailureResult(const AuthFailure('No authenticated user found.'));
      }

      final croppedPath = await imageProcessor.cropImage(sourcePath);
      final processedPath = await imageProcessor.compressImage(croppedPath);

      final appDir = await getApplicationDocumentsDirectory();
      final avatarsDir = Directory(p.join(appDir.path, 'avatars'));
      if (!await avatarsDir.exists()) {
        await avatarsDir.create(recursive: true);
      }

      final ext = p.extension(processedPath).isEmpty ? '.jpg' : p.extension(processedPath);
      final fileName = 'avatar_${uid}_${DateTime.now().millisecondsSinceEpoch}$ext';
      final destinationPath = p.join(avatarsDir.path, fileName);

      final sourceFile = File(processedPath);
      final destinationFile = await sourceFile.copy(destinationPath);

      final currentProfile = await localDataSource.getProfile(uid);
      if (currentProfile != null && currentProfile.avatarPath != null) {
        final oldFile = File(currentProfile.avatarPath!);
        await oldFileDelete(oldFile);
      }

      return Success(destinationFile.path);
    } catch (e) {
      return FailureResult(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Result<void, Failure>> removeAvatar() async {
    try {
      final uid = _currentUid;
      if (uid == null) {
        return FailureResult(const AuthFailure('No authenticated user found.'));
      }
      final currentProfile = await localDataSource.getProfile(uid);
      if (currentProfile != null) {
        if (currentProfile.avatarPath != null) {
          final oldFile = File(currentProfile.avatarPath!);
          await oldFileDelete(oldFile);
        }
        final updatedModel = ProfileModel.fromEntity(currentProfile.copyWith(
          avatarPath: null,
          updatedAt: DateTime.now(),
        ));
        await localDataSource.updateProfile(updatedModel);
      }
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }
}

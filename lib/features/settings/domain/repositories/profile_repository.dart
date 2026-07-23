import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../entities/profile.dart';

abstract class ProfileRepository {
  Future<Result<Profile?, Failure>> getProfile();
  Future<Result<int, Failure>> saveProfile(Profile profile);
  Future<Result<void, Failure>> updateProfile(Profile profile);
  Future<Result<void, Failure>> deleteProfile();
  Future<Result<Profile, Failure>> resetProfile();
  Future<Result<String, Failure>> updateAvatar(String sourcePath);
  Future<Result<void, Failure>> removeAvatar();
}

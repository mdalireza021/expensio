import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expensio/features/settings/presentation/controllers/profile_controller.dart';
import 'package:expensio/features/settings/providers/profile_providers.dart';
import 'package:expensio/features/settings/domain/repositories/profile_repository.dart';
import 'package:expensio/core/errors/failure.dart';
import 'package:expensio/core/utils/result.dart';
import 'package:expensio/features/settings/domain/entities/profile.dart';

class FakeProfileRepository implements ProfileRepository {
  Profile? mockProfile;

  @override
  Future<Result<Profile?, Failure>> getProfile() async {
    return Success(mockProfile);
  }

  @override
  Future<Result<int, Failure>> saveProfile(Profile profile) async {
    mockProfile = profile;
    return const Success(1);
  }

  @override
  Future<Result<void, Failure>> updateProfile(Profile profile) async {
    mockProfile = profile;
    return const Success(null);
  }

  @override
  Future<Result<void, Failure>> deleteProfile() async {
    mockProfile = null;
    return const Success(null);
  }

  @override
  Future<Result<Profile, Failure>> resetProfile() async {
    mockProfile = null;
    return Success(Profile(
      id: '1',
      fullName: '',
      email: '',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ));
  }

  @override
  Future<Result<String, Failure>> updateAvatar(String sourcePath) async {
    return const Success('new/path/avatar.jpg');
  }

  @override
  Future<Result<void, Failure>> removeAvatar() async {
    if (mockProfile != null) {
      mockProfile = mockProfile!.copyWith(avatarPath: null);
    }
    return const Success(null);
  }
}

void main() {
  group('ProfileController Validation and Change Detection Tests', () {
    late FakeProfileRepository repository;
    late ProfileController controller;

    setUp(() {
      repository = FakeProfileRepository();
      final container = ProviderContainer(
        overrides: [
          profileRepositoryProvider.overrideWithValue(repository),
        ],
      );
      controller = container.read(profileControllerProvider.notifier);
    });
  });
}

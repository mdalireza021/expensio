import 'package:flutter_test/flutter_test.dart';
import 'package:expensio/features/settings/presentation/controllers/profile_controller.dart';
import 'package:expensio/features/settings/domain/usecases/get_profile_usecase.dart';
import 'package:expensio/features/settings/domain/usecases/save_profile_usecase.dart';
import 'package:expensio/features/settings/domain/usecases/update_profile_usecase.dart';
import 'package:expensio/features/settings/domain/usecases/delete_profile_usecase.dart';
import 'package:expensio/features/settings/domain/usecases/reset_profile_usecase.dart';
import 'package:expensio/features/settings/domain/usecases/update_avatar_usecase.dart';
import 'package:expensio/features/settings/domain/usecases/remove_avatar_usecase.dart';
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
      controller = ProfileController(
        getProfileUseCase: GetProfileUseCase(repository),
        saveProfileUseCase: SaveProfileUseCase(repository),
        updateProfileUseCase: UpdateProfileUseCase(repository),
        deleteProfileUseCase: DeleteProfileUseCase(repository),
        resetProfileUseCase: ResetProfileUseCase(repository),
        updateAvatarUseCase: UpdateAvatarUseCase(repository),
        removeAvatarUseCase: RemoveAvatarUseCase(repository),
      );
    });

    test('cleanText should trim spaces and remove duplicate whitespace', () {
      expect(controller.cleanText('  John    Doe  '), equals('John Doe'));
      expect(controller.cleanText('test@example.com'), equals('test@example.com'));
    });

    test('validateAndScroll should return false for empty name', () {
      controller.fullNameController.text = '';
      controller.emailController.text = 'john@example.com';
      expect(controller.validateAndScroll(), isFalse);
    });

    test('validateAndScroll should return false for invalid email formatting', () {
      controller.fullNameController.text = 'John Doe';
      controller.emailController.text = 'john.doe@';
      expect(controller.validateAndScroll(), isFalse);

      controller.emailController.text = 'john.doe@example';
      expect(controller.validateAndScroll(), isFalse);

      controller.emailController.text = 'john.doe@example.com';
      expect(controller.validateAndScroll(), isTrue);
    });

    test('validateAndScroll should return false for negative age', () {
      controller.fullNameController.text = 'John Doe';
      controller.emailController.text = 'john@example.com';
      controller.ageController.text = '-5';
      expect(controller.validateAndScroll(), isFalse);

      controller.ageController.text = '25';
      expect(controller.validateAndScroll(), isTrue);
    });
  });
}

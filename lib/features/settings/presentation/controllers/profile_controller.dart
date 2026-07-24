import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/services/app_notification_service.dart';
import '../../domain/entities/profile.dart';
import '../../providers/profile_providers.dart';

part 'profile_controller.g.dart';

class ProfileState {
  final Profile? profile;
  final bool isLoading;
  final bool isSaving;
  final String? errorMessage;
  final String? avatarPath;
  final String? selectedGender;
  final String? selectedCurrency;
  final String? selectedLanguage;
  final String? selectedTimezone;

  ProfileState({
    this.profile,
    this.isLoading = false,
    this.isSaving = false,
    this.errorMessage,
    this.avatarPath,
    this.selectedGender,
    this.selectedCurrency = '৳',
    this.selectedLanguage,
    this.selectedTimezone,
  });

  ProfileState copyWith({
    Profile? profile,
    bool? isLoading,
    bool? isSaving,
    String? errorMessage,
    String? avatarPath,
    String? selectedGender,
    String? selectedCurrency,
    String? selectedLanguage,
    String? selectedTimezone,
    bool clearAvatar = false,
    bool clearGender = false,
    bool clearLanguage = false,
    bool clearTimezone = false,
  }) {
    return ProfileState(
      profile: profile ?? this.profile,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage ?? this.errorMessage,
      avatarPath: clearAvatar ? null : (avatarPath ?? this.avatarPath),
      selectedGender: clearGender ? null : (selectedGender ?? this.selectedGender),
      selectedCurrency: selectedCurrency ?? this.selectedCurrency,
      selectedLanguage: clearLanguage ? null : (selectedLanguage ?? this.selectedLanguage),
      selectedTimezone: clearTimezone ? null : (selectedTimezone ?? this.selectedTimezone),
    );
  }
}

@riverpod
class ProfileController extends _$ProfileController {
  @override
  ProfileState build() {
    Future.microtask(() => loadProfile());
    return ProfileState(isLoading: true);
  }

  Future<void> loadProfile() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final getProfile = ref.read(getProfileUseCaseProvider);
    final result = await getProfile();

    result.fold(
      (loadedProfile) {
        state = state.copyWith(
          profile: loadedProfile,
          isLoading: false,
          avatarPath: loadedProfile?.avatarPath,
          selectedGender: loadedProfile?.gender,
          selectedCurrency: loadedProfile?.currency ?? '৳',
          selectedLanguage: loadedProfile?.language,
          selectedTimezone: loadedProfile?.timezone,
        );
      },
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
      },
    );
  }

  void updateGender(String? gender) {
    state = state.copyWith(selectedGender: gender, clearGender: gender == null);
  }

  void updateCurrency(String? currency) {
    state = state.copyWith(selectedCurrency: currency);
  }

  void updateLanguage(String? language) {
    state = state.copyWith(selectedLanguage: language, clearLanguage: language == null);
  }

  void updateTimezone(String? timezone) {
    state = state.copyWith(selectedTimezone: timezone, clearTimezone: timezone == null);
  }

  Future<void> pickAvatar(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (image == null) return;

      state = state.copyWith(isLoading: true);
      final updateAvatar = ref.read(updateAvatarUseCaseProvider);
      final result = await updateAvatar(image.path);

      result.fold(
        (newPath) {
          state = state.copyWith(avatarPath: newPath, isLoading: false);
          AppNotificationService.showSuccess(
            title: 'Success',
            message: 'Avatar selected successfully',
          );
        },
        (failure) {
          state = state.copyWith(isLoading: false);
          AppNotificationService.showError(
            title: 'Error',
            message: 'Failed to process avatar: ${failure.message}',
          );
        },
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
      AppNotificationService.showError(
        title: 'Error',
        message: 'Camera or Gallery permission denied: $e',
      );
    }
  }

  Future<void> removeAvatar() async {
    state = state.copyWith(clearAvatar: true);
    AppNotificationService.showInfo(
      title: 'Avatar Removed',
      message: 'Avatar will be removed from your profile when you save.',
    );
  }

  Future<void> saveProfile(Profile profile) async {
    state = state.copyWith(isSaving: true);

    final isNew = state.profile == null;
    final now = DateTime.now();

    final newOrUpdatedProfile = profile.copyWith(
      id: state.profile?.id ?? profile.id,
      avatarPath: state.avatarPath,
      createdAt: isNew ? now : state.profile!.createdAt,
      updatedAt: now,
    );

    final saveProfileUseCaseVal = ref.read(saveProfileUseCaseProvider);
    final updateProfileUseCaseVal = ref.read(updateProfileUseCaseProvider);
    final removeAvatarUseCaseVal = ref.read(removeAvatarUseCaseProvider);

    final result = isNew
        ? await saveProfileUseCaseVal(newOrUpdatedProfile)
        : await updateProfileUseCaseVal(newOrUpdatedProfile);

    await result.fold(
      (success) async {
        if (state.avatarPath == null && !isNew && state.profile?.avatarPath != null) {
          await removeAvatarUseCaseVal();
        }
        await loadProfile();
        AppNotificationService.showSuccess(
          title: 'Success',
          message: 'Profile saved successfully',
        );
      },
      (failure) async {
        state = state.copyWith(isSaving: false);
        AppNotificationService.showError(
          title: 'Error',
          message: 'Failed to save profile: ${failure.message}',
        );
      },
    );
  }

  Future<void> resetProfile() async {
    final resetProfileUseCaseVal = ref.read(resetProfileUseCaseProvider);
    final result = await resetProfileUseCaseVal();

    result.fold(
      (resettedProfile) {
        state = state.copyWith(
          profile: null,
          clearAvatar: true,
          clearGender: true,
          clearLanguage: true,
          clearTimezone: true,
        );
        AppNotificationService.showInfo(
          title: 'Profile Reset',
          message: 'All profile fields have been cleared.',
        );
      },
      (failure) {
        AppNotificationService.showError(
          title: 'Error',
          message: 'Failed to reset profile: ${failure.message}',
        );
      },
    );
  }

  Future<void> deleteProfile() async {
    final deleteProfileUseCaseVal = ref.read(deleteProfileUseCaseProvider);
    final result = await deleteProfileUseCaseVal();

    result.fold(
      (success) {
        state = state.copyWith(
          profile: null,
          clearAvatar: true,
          clearGender: true,
          clearLanguage: true,
          clearTimezone: true,
        );
        AppNotificationService.showSuccess(
          title: 'Profile Deleted',
          message: 'Your profile has been permanently deleted.',
        );
      },
      (failure) {
        AppNotificationService.showError(
          title: 'Error',
          message: 'Failed to delete profile: ${failure.message}',
        );
      },
    );
  }
}

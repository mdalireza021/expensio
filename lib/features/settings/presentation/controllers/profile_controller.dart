import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/services/app_notification_service.dart';
import '../../domain/entities/profile.dart';
import '../providers/profile_providers.dart';

part 'profile_controller.g.dart';

class ProfileState {
  final Profile? profile;
  final bool isLoading;
  final bool isSaving;
  final String? errorMessage;
  final bool hasUnsavedChanges;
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
    this.hasUnsavedChanges = false,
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
    bool? hasUnsavedChanges,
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
      hasUnsavedChanges: hasUnsavedChanges ?? this.hasUnsavedChanges,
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
  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final dobController = TextEditingController();
  final ageController = TextEditingController();
  final occupationController = TextEditingController();
  final companyController = TextEditingController();
  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final countryController = TextEditingController();
  final postalCodeController = TextEditingController();
  final bioController = TextEditingController();

  final fullNameFocus = FocusNode();
  final emailFocus = FocusNode();
  final phoneFocus = FocusNode();
  final dobFocus = FocusNode();
  final ageFocus = FocusNode();
  final occupationFocus = FocusNode();
  final companyFocus = FocusNode();
  final addressFocus = FocusNode();
  final cityFocus = FocusNode();
  final stateFocus = FocusNode();
  final countryFocus = FocusNode();
  final postalCodeFocus = FocusNode();
  final bioFocus = FocusNode();

  final formKey = GlobalKey<FormState>();

  @override
  ProfileState build() {
    ref.onDispose(() {
      fullNameController.dispose();
      emailController.dispose();
      phoneController.dispose();
      dobController.dispose();
      ageController.dispose();
      occupationController.dispose();
      companyController.dispose();
      addressController.dispose();
      cityController.dispose();
      stateController.dispose();
      countryController.dispose();
      postalCodeController.dispose();
      bioController.dispose();

      fullNameFocus.dispose();
      emailFocus.dispose();
      phoneFocus.dispose();
      dobFocus.dispose();
      ageFocus.dispose();
      occupationFocus.dispose();
      companyFocus.dispose();
      addressFocus.dispose();
      cityFocus.dispose();
      stateFocus.dispose();
      countryFocus.dispose();
      postalCodeFocus.dispose();
      bioFocus.dispose();
    });

    // Fetch profile asynchronously on startup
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
          hasUnsavedChanges: false,
        );

        if (loadedProfile != null) {
          _populateFields(loadedProfile);
        } else {
          _clearFields();
        }

        _setupChangeListeners();
      },
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
      },
    );
  }

  void _populateFields(Profile p) {
    fullNameController.text = p.fullName;
    emailController.text = p.email;
    phoneController.text = p.phoneNumber ?? '';
    dobController.text = p.dateOfBirth ?? '';
    ageController.text = p.age != null ? p.age.toString() : '';
    occupationController.text = p.occupation ?? '';
    companyController.text = p.company ?? '';
    addressController.text = p.homeAddress ?? '';
    cityController.text = p.city ?? '';
    stateController.text = p.state ?? '';
    countryController.text = p.country ?? '';
    postalCodeController.text = p.postalCode ?? '';
    bioController.text = p.bio ?? '';
  }

  void _clearFields() {
    fullNameController.clear();
    emailController.clear();
    phoneController.clear();
    dobController.clear();
    ageController.clear();
    occupationController.clear();
    companyController.clear();
    addressController.clear();
    cityController.clear();
    stateController.clear();
    countryController.clear();
    postalCodeController.clear();
    bioController.clear();
  }

  void _setupChangeListeners() {
    final controllers = [
      fullNameController,
      emailController,
      phoneController,
      dobController,
      ageController,
      occupationController,
      companyController,
      addressController,
      cityController,
      stateController,
      countryController,
      postalCodeController,
      bioController,
    ];
    for (var c in controllers) {
      c.removeListener(_onFieldChanged);
      c.addListener(_onFieldChanged);
    }
  }

  void _onFieldChanged() {
    if (state.isLoading) return;
    state = state.copyWith(hasUnsavedChanges: _hasUnsavedChanges());
  }

  void updateGender(String? gender) {
    state = state.copyWith(selectedGender: gender, clearGender: gender == null);
    _onFieldChanged();
  }

  void updateCurrency(String? currency) {
    state = state.copyWith(selectedCurrency: currency);
    _onFieldChanged();
  }

  void updateLanguage(String? language) {
    state = state.copyWith(selectedLanguage: language, clearLanguage: language == null);
    _onFieldChanged();
  }

  void updateTimezone(String? timezone) {
    state = state.copyWith(selectedTimezone: timezone, clearTimezone: timezone == null);
    _onFieldChanged();
  }

  String cleanText(String text) {
    return text.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  bool _hasUnsavedChanges() {
    final currentProfile = state.profile;
    if (currentProfile == null) {
      return fullNameController.text.isNotEmpty ||
          emailController.text.isNotEmpty ||
          phoneController.text.isNotEmpty ||
          dobController.text.isNotEmpty ||
          ageController.text.isNotEmpty ||
          occupationController.text.isNotEmpty ||
          companyController.text.isNotEmpty ||
          addressController.text.isNotEmpty ||
          cityController.text.isNotEmpty ||
          stateController.text.isNotEmpty ||
          countryController.text.isNotEmpty ||
          postalCodeController.text.isNotEmpty ||
          bioController.text.isNotEmpty ||
          state.avatarPath != null ||
          state.selectedGender != null ||
          state.selectedCurrency != '৳' ||
          state.selectedLanguage != null ||
          state.selectedTimezone != null;
    }

    return cleanText(fullNameController.text) != currentProfile.fullName ||
        cleanText(emailController.text) != currentProfile.email ||
        (cleanText(phoneController.text).isEmpty ? null : cleanText(phoneController.text)) != currentProfile.phoneNumber ||
        (dobController.text.isEmpty ? null : dobController.text) != currentProfile.dateOfBirth ||
        (ageController.text.isEmpty ? null : int.tryParse(ageController.text)) != currentProfile.age ||
        state.selectedGender != currentProfile.gender ||
        (cleanText(occupationController.text).isEmpty ? null : cleanText(occupationController.text)) != currentProfile.occupation ||
        (cleanText(companyController.text).isEmpty ? null : cleanText(companyController.text)) != currentProfile.company ||
        (cleanText(addressController.text).isEmpty ? null : cleanText(addressController.text)) != currentProfile.homeAddress ||
        (cleanText(cityController.text).isEmpty ? null : cleanText(cityController.text)) != currentProfile.city ||
        (cleanText(stateController.text).isEmpty ? null : cleanText(stateController.text)) != currentProfile.state ||
        (cleanText(countryController.text).isEmpty ? null : cleanText(countryController.text)) != currentProfile.country ||
        (cleanText(postalCodeController.text).isEmpty ? null : cleanText(postalCodeController.text)) != currentProfile.postalCode ||
        state.selectedCurrency != currentProfile.currency ||
        state.selectedLanguage != currentProfile.language ||
        state.selectedTimezone != currentProfile.timezone ||
        (cleanText(bioController.text).isEmpty ? null : cleanText(bioController.text)) != currentProfile.bio ||
        state.avatarPath != currentProfile.avatarPath;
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
          _onFieldChanged();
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
    _onFieldChanged();
    AppNotificationService.showInfo(
      title: 'Avatar Removed',
      message: 'Avatar will be removed from your profile when you save.',
    );
  }

  bool validateAndScroll() {
    if (fullNameController.text.trim().isEmpty) {
      fullNameFocus.requestFocus();
      return false;
    }
    final email = emailController.text.trim();
    if (email.isEmpty) {
      emailFocus.requestFocus();
      return false;
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      emailFocus.requestFocus();
      return false;
    }
    final ageText = ageController.text.trim();
    if (ageText.isNotEmpty) {
      final age = int.tryParse(ageText);
      if (age == null || age < 0) {
        ageFocus.requestFocus();
        return false;
      }
    }
    if (bioController.text.length > 300) {
      bioFocus.requestFocus();
      return false;
    }
    return true;
  }

  Future<void> saveProfile() async {
    if (!formKey.currentState!.validate() || !validateAndScroll()) {
      AppNotificationService.showWarning(
        title: 'Validation Error',
        message: 'Please correct the highlighted fields.',
      );
      return;
    }

    state = state.copyWith(isSaving: true);

    final isNew = state.profile == null;
    final now = DateTime.now();

    final newOrUpdatedProfile = Profile(
      id: state.profile?.id,
      avatarPath: state.avatarPath,
      fullName: cleanText(fullNameController.text),
      email: cleanText(emailController.text),
      phoneNumber: cleanText(phoneController.text).isEmpty ? null : cleanText(phoneController.text),
      dateOfBirth: dobController.text.isEmpty ? null : dobController.text,
      age: ageController.text.isEmpty ? null : int.tryParse(ageController.text),
      gender: state.selectedGender,
      occupation: cleanText(occupationController.text).isEmpty ? null : cleanText(occupationController.text),
      company: cleanText(companyController.text).isEmpty ? null : cleanText(companyController.text),
      homeAddress: cleanText(addressController.text).isEmpty ? null : cleanText(addressController.text),
      city: cleanText(cityController.text).isEmpty ? null : cleanText(cityController.text),
      state: cleanText(stateController.text).isEmpty ? null : cleanText(stateController.text),
      country: cleanText(countryController.text).isEmpty ? null : cleanText(countryController.text),
      postalCode: cleanText(postalCodeController.text).isEmpty ? null : cleanText(postalCodeController.text),
      currency: state.selectedCurrency,
      language: state.selectedLanguage,
      timezone: state.selectedTimezone,
      bio: cleanText(bioController.text).isEmpty ? null : cleanText(bioController.text),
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
        _clearFields();
        state = state.copyWith(
          profile: null,
          clearAvatar: true,
          clearGender: true,
          clearLanguage: true,
          clearTimezone: true,
          hasUnsavedChanges: false,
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
        _clearFields();
        state = state.copyWith(
          profile: null,
          clearAvatar: true,
          clearGender: true,
          clearLanguage: true,
          clearTimezone: true,
          hasUnsavedChanges: false,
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

  Future<void> discardChanges() async {
    await loadProfile();
    AppNotificationService.showInfo(
      title: 'Discarded',
      message: 'Unsaved changes discarded.',
    );
  }
}

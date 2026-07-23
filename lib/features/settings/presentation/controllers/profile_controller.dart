import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../domain/entities/profile.dart';
import '../../domain/usecases/get_profile_usecase.dart';
import '../../domain/usecases/save_profile_usecase.dart';
import '../../domain/usecases/update_profile_usecase.dart';
import '../../domain/usecases/delete_profile_usecase.dart';
import '../../domain/usecases/reset_profile_usecase.dart';
import '../../domain/usecases/update_avatar_usecase.dart';
import '../../domain/usecases/remove_avatar_usecase.dart';

class ProfileController extends GetxController {
  final GetProfileUseCase getProfileUseCase;
  final SaveProfileUseCase saveProfileUseCase;
  final UpdateProfileUseCase updateProfileUseCase;
  final DeleteProfileUseCase deleteProfileUseCase;
  final ResetProfileUseCase resetProfileUseCase;
  final UpdateAvatarUseCase updateAvatarUseCase;
  final RemoveAvatarUseCase removeAvatarUseCase;

  ProfileController({
    required this.getProfileUseCase,
    required this.saveProfileUseCase,
    required this.updateProfileUseCase,
    required this.deleteProfileUseCase,
    required this.resetProfileUseCase,
    required this.updateAvatarUseCase,
    required this.removeAvatarUseCase,
  });

  // State Variables
  final isLoading = false.obs;
  final isSaving = false.obs;
  final errorMessage = RxnString();
  final profile = Rxn<Profile>();
  final hasUnsavedChanges = false.obs;

  // Form Key
  final formKey = GlobalKey<FormState>();

  // Text Controllers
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

  // Focus Nodes for scrolling on invalid fields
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

  // Observables for Dropdowns & Selectors
  final avatarPath = RxnString();
  final selectedGender = RxnString();
  final selectedCurrency = RxnString();
  final selectedLanguage = RxnString();
  final selectedTimezone = RxnString();

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  @override
  void onClose() {
    // Dispose controllers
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

    // Dispose Focus Nodes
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

    super.onClose();
  }

  Future<void> loadProfile() async {
    isLoading.value = true;
    errorMessage.value = null;

    final result = await getProfileUseCase();
    result.fold(
      (loadedProfile) {
        profile.value = loadedProfile;
        if (loadedProfile != null) {
          _populateFields(loadedProfile);
        } else {
          _clearFields();
        }
        hasUnsavedChanges.value = false;
        _setupChangeListeners();
      },
      (failure) {
        errorMessage.value = failure.message;
      },
    );
    isLoading.value = false;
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

    avatarPath.value = p.avatarPath;
    selectedGender.value = p.gender;
    selectedCurrency.value = p.currency;
    selectedLanguage.value = p.language;
    selectedTimezone.value = p.timezone;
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

    avatarPath.value = null;
    selectedGender.value = null;
    selectedCurrency.value = '৳';
    selectedLanguage.value = null;
    selectedTimezone.value = null;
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
      c.addListener(_onFieldChanged);
    }
    // Set up listeners for GetX observables
    ever(avatarPath, (_) => _onFieldChanged());
    ever(selectedGender, (_) => _onFieldChanged());
    ever(selectedCurrency, (_) => _onFieldChanged());
    ever(selectedLanguage, (_) => _onFieldChanged());
    ever(selectedTimezone, (_) => _onFieldChanged());
  }

  void _onFieldChanged() {
    if (isLoading.value) return;
    hasUnsavedChanges.value = _hasUnsavedChanges();
  }

  String cleanText(String text) {
    return text.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  bool _hasUnsavedChanges() {
    final currentProfile = profile.value;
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
          avatarPath.value != null ||
          selectedGender.value != null ||
          selectedCurrency.value != null ||
          selectedLanguage.value != null ||
          selectedTimezone.value != null;
    }

    return cleanText(fullNameController.text) != currentProfile.fullName ||
        cleanText(emailController.text) != currentProfile.email ||
        (cleanText(phoneController.text).isEmpty ? null : cleanText(phoneController.text)) != currentProfile.phoneNumber ||
        (dobController.text.isEmpty ? null : dobController.text) != currentProfile.dateOfBirth ||
        (ageController.text.isEmpty ? null : int.tryParse(ageController.text)) != currentProfile.age ||
        selectedGender.value != currentProfile.gender ||
        (cleanText(occupationController.text).isEmpty ? null : cleanText(occupationController.text)) != currentProfile.occupation ||
        (cleanText(companyController.text).isEmpty ? null : cleanText(companyController.text)) != currentProfile.company ||
        (cleanText(addressController.text).isEmpty ? null : cleanText(addressController.text)) != currentProfile.homeAddress ||
        (cleanText(cityController.text).isEmpty ? null : cleanText(cityController.text)) != currentProfile.city ||
        (cleanText(stateController.text).isEmpty ? null : cleanText(stateController.text)) != currentProfile.state ||
        (cleanText(countryController.text).isEmpty ? null : cleanText(countryController.text)) != currentProfile.country ||
        (cleanText(postalCodeController.text).isEmpty ? null : cleanText(postalCodeController.text)) != currentProfile.postalCode ||
        selectedCurrency.value != currentProfile.currency ||
        selectedLanguage.value != currentProfile.language ||
        selectedTimezone.value != currentProfile.timezone ||
        (cleanText(bioController.text).isEmpty ? null : cleanText(bioController.text)) != currentProfile.bio ||
        avatarPath.value != currentProfile.avatarPath;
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
      if (image == null) {
        return;
      }

      isLoading.value = true;
      final result = await updateAvatarUseCase(image.path);
      result.fold(
        (newPath) {
          avatarPath.value = newPath;
          Get.snackbar(
            'Success',
            'Avatar selected successfully',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green.withValues(alpha: 0.1),
            colorText: Colors.green,
          );
        },
        (failure) {
          Get.snackbar(
            'Error',
            'Failed to process avatar: ${failure.message}',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.withValues(alpha: 0.1),
            colorText: Colors.red,
          );
        },
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Camera or Gallery permission was denied or failed to select: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.1),
        colorText: Colors.red,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> removeAvatar() async {
    avatarPath.value = null;
    Get.snackbar(
      'Avatar Removed',
      'Avatar will be removed from your profile when you save.',
      snackPosition: SnackPosition.BOTTOM,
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
      Get.snackbar(
        'Validation Error',
        'Please correct the highlighted fields.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.1),
        colorText: Colors.red,
      );
      return;
    }

    isSaving.value = true;
    errorMessage.value = null;

    final isNew = profile.value == null;
    final now = DateTime.now();

    final newOrUpdatedProfile = Profile(
      id: 1, // Fixed single profile ID
      avatarPath: avatarPath.value,
      fullName: cleanText(fullNameController.text),
      email: cleanText(emailController.text),
      phoneNumber: cleanText(phoneController.text).isEmpty ? null : cleanText(phoneController.text),
      dateOfBirth: dobController.text.isEmpty ? null : dobController.text,
      age: ageController.text.isEmpty ? null : int.tryParse(ageController.text),
      gender: selectedGender.value,
      occupation: cleanText(occupationController.text).isEmpty ? null : cleanText(occupationController.text),
      company: cleanText(companyController.text).isEmpty ? null : cleanText(companyController.text),
      homeAddress: cleanText(addressController.text).isEmpty ? null : cleanText(addressController.text),
      city: cleanText(cityController.text).isEmpty ? null : cleanText(cityController.text),
      state: cleanText(stateController.text).isEmpty ? null : cleanText(stateController.text),
      country: cleanText(countryController.text).isEmpty ? null : cleanText(countryController.text),
      postalCode: cleanText(postalCodeController.text).isEmpty ? null : cleanText(postalCodeController.text),
      currency: selectedCurrency.value,
      language: selectedLanguage.value,
      timezone: selectedTimezone.value,
      bio: cleanText(bioController.text).isEmpty ? null : cleanText(bioController.text),
      createdAt: isNew ? now : profile.value!.createdAt,
      updatedAt: now,
    );

    // Call save or update use case
    final result = isNew
        ? await saveProfileUseCase(newOrUpdatedProfile)
        : await updateProfileUseCase(newOrUpdatedProfile);

    result.fold(
      (success) async {
        // If avatar was saved as null, explicitly trigger repository file removal
        if (avatarPath.value == null && !isNew && profile.value?.avatarPath != null) {
          await removeAvatarUseCase();
        }
        await loadProfile();
        Get.snackbar(
          'Success',
          'Profile saved successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withValues(alpha: 0.1),
          colorText: Colors.green,
        );
      },
      (failure) {
        Get.snackbar(
          'Error',
          'Failed to save profile: ${failure.message}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withValues(alpha: 0.1),
          colorText: Colors.red,
        );
      },
    );

    isSaving.value = false;
  }

  Future<void> resetProfile() async {
    final result = await resetProfileUseCase();
    result.fold(
      (resettedProfile) {
        profile.value = null;
        _clearFields();
        hasUnsavedChanges.value = false;
        Get.snackbar(
          'Profile Reset',
          'All profile fields have been cleared.',
          snackPosition: SnackPosition.BOTTOM,
        );
      },
      (failure) {
        Get.snackbar(
          'Error',
          'Failed to reset profile: ${failure.message}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withValues(alpha: 0.1),
          colorText: Colors.red,
        );
      },
    );
  }

  Future<void> deleteProfile() async {
    final result = await deleteProfileUseCase();
    result.fold(
      (success) {
        profile.value = null;
        _clearFields();
        hasUnsavedChanges.value = false;
        Get.snackbar(
          'Profile Deleted',
          'Your profile has been permanently deleted.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withValues(alpha: 0.1),
          colorText: Colors.red,
        );
      },
      (failure) {
        Get.snackbar(
          'Error',
          'Failed to delete profile: ${failure.message}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withValues(alpha: 0.1),
          colorText: Colors.red,
        );
      },
    );
  }

  Future<void> discardChanges() async {
    await loadProfile();
    Get.snackbar(
      'Discarded',
      'Unsaved changes discarded.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}

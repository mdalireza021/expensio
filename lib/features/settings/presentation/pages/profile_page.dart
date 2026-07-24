import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../../core/services/app_notification_service.dart';
import '../../domain/entities/profile.dart';
import '../controllers/profile_controller.dart';
import '../widgets/gender_selector.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/profile_card.dart';
import '../widgets/profile_date_picker.dart';
import '../widgets/profile_dropdown.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_text_field.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _formKey = GlobalKey<FormState>();

  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dobController = TextEditingController();
  final _ageController = TextEditingController();
  final _occupationController = TextEditingController();
  final _companyController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _countryController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _bioController = TextEditingController();

  final _fullNameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _dobFocus = FocusNode();
  final _ageFocus = FocusNode();
  final _occupationFocus = FocusNode();
  final _companyFocus = FocusNode();
  final _addressFocus = FocusNode();
  final _cityFocus = FocusNode();
  final _stateFocus = FocusNode();
  final _countryFocus = FocusNode();
  final _postalCodeFocus = FocusNode();
  final _bioFocus = FocusNode();

  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _bioController.addListener(_onBioChanged);
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    _ageController.dispose();
    _occupationController.dispose();
    _companyController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    _postalCodeController.dispose();
    _bioController.dispose();

    _fullNameFocus.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    _dobFocus.dispose();
    _ageFocus.dispose();
    _occupationFocus.dispose();
    _companyFocus.dispose();
    _addressFocus.dispose();
    _cityFocus.dispose();
    _stateFocus.dispose();
    _countryFocus.dispose();
    _postalCodeFocus.dispose();
    _bioFocus.dispose();
    super.dispose();
  }

  void _onBioChanged() {
    setState(() {});
  }

  void _populateFields(Profile p) {
    _fullNameController.text = p.fullName;
    _emailController.text = p.email;
    _phoneController.text = p.phoneNumber ?? '';
    _dobController.text = p.dateOfBirth ?? '';
    _ageController.text = p.age != null ? p.age.toString() : '';
    _occupationController.text = p.occupation ?? '';
    _companyController.text = p.company ?? '';
    _addressController.text = p.homeAddress ?? '';
    _cityController.text = p.city ?? '';
    _stateController.text = p.state ?? '';
    _countryController.text = p.country ?? '';
    _postalCodeController.text = p.postalCode ?? '';
    _bioController.text = p.bio ?? '';
  }

  void _clearFields() {
    _fullNameController.clear();
    _emailController.clear();
    _phoneController.clear();
    _dobController.clear();
    _ageController.clear();
    _occupationController.clear();
    _companyController.clear();
    _addressController.clear();
    _cityController.clear();
    _stateController.clear();
    _countryController.clear();
    _postalCodeController.clear();
    _bioController.clear();
  }

  String _cleanText(String text) {
    return text.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  bool _hasUnsavedChanges(ProfileState profileState) {
    final profile = profileState.profile;
    if (profile == null) {
      return _fullNameController.text.isNotEmpty ||
          _emailController.text.isNotEmpty ||
          _phoneController.text.isNotEmpty ||
          _dobController.text.isNotEmpty ||
          _ageController.text.isNotEmpty ||
          _occupationController.text.isNotEmpty ||
          _companyController.text.isNotEmpty ||
          _addressController.text.isNotEmpty ||
          _cityController.text.isNotEmpty ||
          _stateController.text.isNotEmpty ||
          _countryController.text.isNotEmpty ||
          _postalCodeController.text.isNotEmpty ||
          _bioController.text.isNotEmpty ||
          profileState.avatarPath != null ||
          profileState.selectedGender != null ||
          profileState.selectedCurrency != '৳' ||
          profileState.selectedLanguage != null ||
          profileState.selectedTimezone != null;
    }

    return _cleanText(_fullNameController.text) != profile.fullName ||
        _cleanText(_emailController.text) != profile.email ||
        (_cleanText(_phoneController.text).isEmpty ? null : _cleanText(_phoneController.text)) != profile.phoneNumber ||
        (_dobController.text.isEmpty ? null : _dobController.text) != profile.dateOfBirth ||
        (_ageController.text.isEmpty ? null : int.tryParse(_ageController.text)) != profile.age ||
        profileState.selectedGender != profile.gender ||
        (_cleanText(_occupationController.text).isEmpty ? null : _cleanText(_occupationController.text)) != profile.occupation ||
        (_cleanText(_companyController.text).isEmpty ? null : _cleanText(_companyController.text)) != profile.company ||
        (_cleanText(_addressController.text).isEmpty ? null : _cleanText(_addressController.text)) != profile.homeAddress ||
        (_cleanText(_cityController.text).isEmpty ? null : _cleanText(_cityController.text)) != profile.city ||
        (_cleanText(_stateController.text).isEmpty ? null : _cleanText(_stateController.text)) != profile.state ||
        (_cleanText(_countryController.text).isEmpty ? null : _cleanText(_countryController.text)) != profile.country ||
        (_cleanText(_postalCodeController.text).isEmpty ? null : _cleanText(_postalCodeController.text)) != profile.postalCode ||
        profileState.selectedCurrency != profile.currency ||
        profileState.selectedLanguage != profile.language ||
        profileState.selectedTimezone != profile.timezone ||
        (_cleanText(_bioController.text).isEmpty ? null : _cleanText(_bioController.text)) != profile.bio ||
        profileState.avatarPath != profile.avatarPath;
  }

  bool _validateAndScroll() {
    if (_fullNameController.text.trim().isEmpty) {
      _fullNameFocus.requestFocus();
      return false;
    }
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _emailFocus.requestFocus();
      return false;
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      _emailFocus.requestFocus();
      return false;
    }
    final ageText = _ageController.text.trim();
    if (ageText.isNotEmpty) {
      final age = int.tryParse(ageText);
      if (age == null || age < 0) {
        _ageFocus.requestFocus();
        return false;
      }
    }
    if (_bioController.text.length > 300) {
      _bioFocus.requestFocus();
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final profileState = ref.watch(profileControllerProvider);
    final controller = ref.read(profileControllerProvider.notifier);

    // Initial populate
    if (!profileState.isLoading && !_initialized) {
      _initialized = true;
      if (profileState.profile != null) {
        _populateFields(profileState.profile!);
      }
    }

    ref.listen<ProfileState>(profileControllerProvider, (previous, next) {
      if (next.profile != previous?.profile && next.profile != null) {
        _populateFields(next.profile!);
      } else if (next.profile == null && previous?.profile != null) {
        _clearFields();
      }
    });

    final currencies = [
      {'value': '৳', 'name': 'Bangladeshi Taka (৳)'},
      {'value': '\$', 'name': 'USD (\$)'},
      {'value': '€', 'name': 'EUR (€)'},
      {'value': '£', 'name': 'GBP (£)'},
      {'value': '¥', 'name': 'JPY (¥)'},
      {'value': 'C\$', 'name': 'CAD (C\$)'},
      {'value': 'A\$', 'name': 'AUD (A\$)'},
    ];

    final languages = [
      'English',
      'Spanish',
      'French',
      'German',
      'Japanese',
      'Chinese',
    ];

    final timezones = [
      'UTC',
      'GMT',
      'EST',
      'CST',
      'MST',
      'PST',
      'CET',
      'IST',
      'JST',
    ];

    final showLoading = profileState.isLoading;
    final hasUnsavedChanges = _hasUnsavedChanges(profileState);

    return PopScope(
      canPop: !hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _showDiscardConfirmationDialog(context);
        if (shouldPop) {
          ref.read(profileControllerProvider.notifier).loadProfile();
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        }
      },
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'Manage Profile',
          actions: [
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (value) async {
                if (value == 'reset') {
                  final confirm = await _showResetConfirmationDialog(context);
                  if (confirm) {
                    await controller.resetProfile();
                  }
                } else if (value == 'delete') {
                  final confirm = await _showDeleteConfirmationDialog(context);
                  if (confirm) {
                    await controller.deleteProfile();
                  }
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'reset',
                  child: Row(
                    children: [
                      Icon(Icons.refresh_rounded, size: 20, color: Colors.orange),
                      const SizedBox(width: 8),
                      Text('Reset Profile'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline_rounded, size: 20, color: Colors.red),
                      const SizedBox(width: 8),
                      Text('Delete Profile', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        body: showLoading
            ? const LoadingWidget(message: 'Loading Profile...')
            : SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Profile Header
                              ProfileHeader(
                                avatarPath: profileState.avatarPath,
                                fullName: _fullNameController.text,
                                email: _emailController.text,
                                occupation: _occupationController.text,
                              ),

                              // Interactive Avatar Picker
                              ProfileAvatar(
                                avatarPath: profileState.avatarPath,
                                fullName: _fullNameController.text,
                                onPickImage: controller.pickAvatar,
                                onRemoveImage: controller.removeAvatar,
                              ),
                              const SizedBox(height: 24),

                              // Section 1: Personal Info
                              ProfileCard(
                                title: 'Personal Information',
                                child: Column(
                                  children: [
                                    ProfileTextField(
                                      label: 'Full Name',
                                      hintText: 'Enter your full name',
                                      controller: _fullNameController,
                                      focusNode: _fullNameFocus,
                                      nextFocusNode: _emailFocus,
                                      isRequired: true,
                                      prefixIcon: Icons.person_outline_rounded,
                                    ),
                                    ProfileTextField(
                                      label: 'Email Address',
                                      hintText: 'Enter your email address',
                                      controller: _emailController,
                                      focusNode: _emailFocus,
                                      nextFocusNode: _phoneFocus,
                                      isRequired: true,
                                      readOnly: true,
                                      keyboardType: TextInputType.emailAddress,
                                      prefixIcon: Icons.email_outlined,
                                    ),
                                    ProfileTextField(
                                      label: 'Phone Number',
                                      hintText: 'Enter your phone number',
                                      controller: _phoneController,
                                      focusNode: _phoneFocus,
                                      nextFocusNode: _ageFocus,
                                      keyboardType: TextInputType.phone,
                                      prefixIcon: Icons.phone_android_outlined,
                                    ),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: ProfileDatePicker(
                                            label: 'Date of Birth',
                                            hintText: 'Select Date',
                                            controller: _dobController,
                                            focusNode: _dobFocus,
                                            prefixIcon: Icons.calendar_month_outlined,
                                            onDateSelected: (date) {
                                              final now = DateTime.now();
                                              int age = now.year - date.year;
                                              if (now.month < date.month ||
                                                  (now.month == date.month && now.day < date.day)) {
                                                age--;
                                              }
                                              _ageController.text = age.toString();
                                              setState(() {});
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: ProfileTextField(
                                            label: 'Age',
                                            hintText: 'Age',
                                            controller: _ageController,
                                            focusNode: _ageFocus,
                                            nextFocusNode: _occupationFocus,
                                            keyboardType: TextInputType.number,
                                            prefixIcon: Icons.cake_outlined,
                                          ),
                                        ),
                                      ],
                                    ),
                                    GenderSelector(
                                      selectedGender: profileState.selectedGender,
                                      onChanged: (val) {
                                        controller.updateGender(val);
                                        setState(() {});
                                      },
                                    ),
                                    ProfileTextField(
                                      label: 'Occupation',
                                      hintText: 'e.g. Software Engineer',
                                      controller: _occupationController,
                                      focusNode: _occupationFocus,
                                      nextFocusNode: _companyFocus,
                                      prefixIcon: Icons.work_outline_rounded,
                                    ),
                                    ProfileTextField(
                                      label: 'Company',
                                      hintText: 'Enter your company name',
                                      controller: _companyController,
                                      focusNode: _companyFocus,
                                      nextFocusNode: _addressFocus,
                                      prefixIcon: Icons.business_outlined,
                                    ),
                                  ],
                                ),
                              ),

                              // Section 2: Address Info
                              ProfileCard(
                                title: 'Address Details',
                                child: Column(
                                  children: [
                                    ProfileTextField(
                                      label: 'Home Address',
                                      hintText: 'Enter street name, building number',
                                      controller: _addressController,
                                      focusNode: _addressFocus,
                                      nextFocusNode: _cityFocus,
                                      prefixIcon: Icons.home_outlined,
                                    ),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ProfileTextField(
                                            label: 'City',
                                            hintText: 'City',
                                            controller: _cityController,
                                            focusNode: _cityFocus,
                                            nextFocusNode: _stateFocus,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: ProfileTextField(
                                            label: 'State / Region',
                                            hintText: 'State',
                                            controller: _stateController,
                                            focusNode: _stateFocus,
                                            nextFocusNode: _countryFocus,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ProfileTextField(
                                            label: 'Country',
                                            hintText: 'Country',
                                            controller: _countryController,
                                            focusNode: _countryFocus,
                                            nextFocusNode: _postalCodeFocus,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: ProfileTextField(
                                            label: 'Postal Code',
                                            hintText: 'Postal',
                                            controller: _postalCodeController,
                                            focusNode: _postalCodeFocus,
                                            nextFocusNode: _bioFocus,
                                            keyboardType: TextInputType.text,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              // Section 3: Preferences
                              ProfileCard(
                                title: 'Regional Preferences',
                                child: Column(
                                  children: [
                                    ProfileDropdown<String>(
                                      label: 'Preferred Currency',
                                      hintText: 'Choose currency',
                                      value: profileState.selectedCurrency,
                                      items: currencies.map((c) {
                                        return DropdownMenuItem<String>(
                                          value: c['value'],
                                          child: Text(c['name']!),
                                        );
                                      }).toList(),
                                      onChanged: (val) {
                                        controller.updateCurrency(val);
                                        setState(() {});
                                      },
                                      prefixIcon: Icons.attach_money_rounded,
                                    ),
                                    ProfileDropdown<String>(
                                      label: 'Preferred Language',
                                      hintText: 'Choose language',
                                      value: profileState.selectedLanguage,
                                      items: languages.map((l) {
                                        return DropdownMenuItem<String>(
                                          value: l,
                                          child: Text(l),
                                        );
                                      }).toList(),
                                      onChanged: (val) {
                                        controller.updateLanguage(val);
                                        setState(() {});
                                      },
                                      prefixIcon: Icons.translate_rounded,
                                    ),
                                    ProfileDropdown<String>(
                                      label: 'Timezone',
                                      hintText: 'Choose timezone',
                                      value: profileState.selectedTimezone,
                                      items: timezones.map((tz) {
                                        return DropdownMenuItem<String>(
                                          value: tz,
                                          child: Text(tz),
                                        );
                                      }).toList(),
                                      onChanged: (val) {
                                        controller.updateTimezone(val);
                                        setState(() {});
                                      },
                                      prefixIcon: Icons.access_time_rounded,
                                    ),
                                  ],
                                ),
                              ),

                              // Section 4: Bio
                              ProfileCard(
                                title: 'About You',
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    ProfileTextField(
                                      label: 'Short Bio',
                                      hintText: 'Tell us a bit about yourself...',
                                      controller: _bioController,
                                      focusNode: _bioFocus,
                                      maxLines: 4,
                                      maxLength: 300,
                                    ),
                                    Align(
                                      alignment: Alignment.bottomRight,
                                      child: Text(
                                        '${_bioController.text.length} / 300',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: _bioController.text.length > 300
                                              ? Colors.red
                                              : (isDark
                                                  ? AppColors.textSecondaryDark
                                                  : AppColors.textSecondaryLight),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Save/Discard Sticky Action Bar
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.bgDark : AppColors.surfaceLight,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, -4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          if (hasUnsavedChanges) ...[
                            Expanded(
                              child: OutlinedButton(
                                onPressed: profileState.isSaving
                                    ? null
                                    : () async {
                                        final discard = await _showDiscardConfirmationDialog(context);
                                        if (discard) {
                                          await controller.loadProfile();
                                          setState(() {
                                            _initialized = false;
                                          });
                                        }
                                      },
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  side: BorderSide(color: theme.colorScheme.primary),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text('Discard'),
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: (!hasUnsavedChanges || profileState.isSaving)
                                  ? null
                                  : () async {
                                      if (_formKey.currentState!.validate() && _validateAndScroll()) {
                                        final profile = Profile(
                                          id: profileState.profile?.id,
                                          avatarPath: profileState.avatarPath,
                                          fullName: _cleanText(_fullNameController.text),
                                          email: _cleanText(_emailController.text),
                                          phoneNumber: _cleanText(_phoneController.text).isEmpty
                                              ? null
                                              : _cleanText(_phoneController.text),
                                          dateOfBirth: _dobController.text.isEmpty ? null : _dobController.text,
                                          age: _ageController.text.isEmpty
                                              ? null
                                              : int.tryParse(_ageController.text),
                                          gender: profileState.selectedGender,
                                          occupation: _cleanText(_occupationController.text).isEmpty
                                              ? null
                                              : _cleanText(_occupationController.text),
                                          company: _cleanText(_companyController.text).isEmpty
                                              ? null
                                              : _cleanText(_companyController.text),
                                          homeAddress: _cleanText(_addressController.text).isEmpty
                                              ? null
                                              : _cleanText(_addressController.text),
                                          city: _cleanText(_cityController.text).isEmpty
                                              ? null
                                              : _cleanText(_cityController.text),
                                          state: _cleanText(_stateController.text).isEmpty
                                              ? null
                                              : _cleanText(_stateController.text),
                                          country: _cleanText(_countryController.text).isEmpty
                                              ? null
                                              : _cleanText(_countryController.text),
                                          postalCode: _cleanText(_postalCodeController.text).isEmpty
                                              ? null
                                              : _cleanText(_postalCodeController.text),
                                          currency: profileState.selectedCurrency,
                                          language: profileState.selectedLanguage,
                                          timezone: profileState.selectedTimezone,
                                          bio: _cleanText(_bioController.text).isEmpty
                                              ? null
                                              : _cleanText(_bioController.text),
                                          createdAt: profileState.profile?.createdAt ?? DateTime.now(),
                                          updatedAt: DateTime.now(),
                                        );
                                        await controller.saveProfile(profile);
                                      } else {
                                        AppNotificationService.showWarning(
                                          title: 'Validation Error',
                                          message: 'Please correct the highlighted fields.',
                                        );
                                      }
                                    },
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                backgroundColor: theme.colorScheme.primary,
                                disabledBackgroundColor: theme.colorScheme.primary.withValues(alpha: 0.4),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: profileState.isSaving
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      ),
                                    )
                                  : const Text('Save Profile'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Future<bool> _showDiscardConfirmationDialog(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Unsaved Changes'),
          content: const Text('You have unsaved changes. Do you want to discard them and leave?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep Editing'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Discard', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  Future<bool> _showResetConfirmationDialog(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Reset Profile'),
          content: const Text('This will clear all details in your profile. Are you sure?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Reset', style: TextStyle(color: Colors.orange)),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  Future<bool> _showDeleteConfirmationDialog(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Profile'),
          content: const Text('Are you sure you want to permanently delete your profile? This cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../controllers/profile_controller.dart';
import '../widgets/gender_selector.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/profile_card.dart';
import '../widgets/profile_date_picker.dart';
import '../widgets/profile_dropdown.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_text_field.dart';

class ProfilePage extends GetView<ProfileController> {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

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

    return Obx(() {
      final showLoading = controller.isLoading.value;

      return PopScope(
        canPop: !controller.hasUnsavedChanges.value,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;
          final shouldPop = await _showDiscardConfirmationDialog(context);
          if (shouldPop) {
            controller.hasUnsavedChanges.value = false;
            Get.back();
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
                        SizedBox(width: 8),
                        Text('Reset Profile'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline_rounded, size: 20, color: Colors.red),
                        SizedBox(width: 8),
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
                            key: controller.formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Profile Header display cards
                                ProfileHeader(
                                  avatarPath: controller.avatarPath.value,
                                  fullName: controller.fullNameController.text,
                                  email: controller.emailController.text,
                                  occupation: controller.occupationController.text,
                                ),

                                // Interactive Avatar Picker
                                ProfileAvatar(
                                  avatarPath: controller.avatarPath.value,
                                  fullName: controller.fullNameController.text,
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
                                        controller: controller.fullNameController,
                                        focusNode: controller.fullNameFocus,
                                        nextFocusNode: controller.emailFocus,
                                        isRequired: true,
                                        prefixIcon: Icons.person_outline_rounded,
                                      ),
                                      ProfileTextField(
                                        label: 'Email Address',
                                        hintText: 'Enter your email address',
                                        controller: controller.emailController,
                                        focusNode: controller.emailFocus,
                                        nextFocusNode: controller.phoneFocus,
                                        isRequired: true,
                                        readOnly: true,
                                        keyboardType: TextInputType.emailAddress,
                                        prefixIcon: Icons.email_outlined,
                                      ),
                                      ProfileTextField(
                                        label: 'Phone Number',
                                        hintText: 'Enter your phone number',
                                        controller: controller.phoneController,
                                        focusNode: controller.phoneFocus,
                                        nextFocusNode: controller.ageFocus,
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
                                              controller: controller.dobController,
                                              focusNode: controller.dobFocus,
                                              prefixIcon: Icons.calendar_month_outlined,
                                              onDateSelected: (date) {
                                                // Automatically calculate age
                                                final now = DateTime.now();
                                                int age = now.year - date.year;
                                                if (now.month < date.month ||
                                                    (now.month == date.month && now.day < date.day)) {
                                                  age--;
                                                }
                                                controller.ageController.text = age.toString();
                                              },
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: ProfileTextField(
                                              label: 'Age',
                                              hintText: 'Age',
                                              controller: controller.ageController,
                                              focusNode: controller.ageFocus,
                                              nextFocusNode: controller.occupationFocus,
                                              keyboardType: TextInputType.number,
                                              prefixIcon: Icons.cake_outlined,
                                            ),
                                          ),
                                        ],
                                      ),
                                      GenderSelector(
                                        selectedGender: controller.selectedGender.value,
                                        onChanged: (val) => controller.selectedGender.value = val,
                                      ),
                                      ProfileTextField(
                                        label: 'Occupation',
                                        hintText: 'e.g. Software Engineer',
                                        controller: controller.occupationController,
                                        focusNode: controller.occupationFocus,
                                        nextFocusNode: controller.companyFocus,
                                        prefixIcon: Icons.work_outline_rounded,
                                      ),
                                      ProfileTextField(
                                        label: 'Company',
                                        hintText: 'Enter your company name',
                                        controller: controller.companyController,
                                        focusNode: controller.companyFocus,
                                        nextFocusNode: controller.addressFocus,
                                        prefixIcon: Icons.business_outlined,
                                      ),
                                    ],
                                  ),
                                ),

                                // Section 2: Address Info
                                ProfileCard(
                                  title: 'Address details',
                                  child: Column(
                                    children: [
                                      ProfileTextField(
                                        label: 'Home Address',
                                        hintText: 'Enter street name, building number',
                                        controller: controller.addressController,
                                        focusNode: controller.addressFocus,
                                        nextFocusNode: controller.cityFocus,
                                        prefixIcon: Icons.home_outlined,
                                      ),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: ProfileTextField(
                                              label: 'City',
                                              hintText: 'City',
                                              controller: controller.cityController,
                                              focusNode: controller.cityFocus,
                                              nextFocusNode: controller.stateFocus,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: ProfileTextField(
                                              label: 'State / Region',
                                              hintText: 'State',
                                              controller: controller.stateController,
                                              focusNode: controller.stateFocus,
                                              nextFocusNode: controller.countryFocus,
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
                                              controller: controller.countryController,
                                              focusNode: controller.countryFocus,
                                              nextFocusNode: controller.postalCodeFocus,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: ProfileTextField(
                                              label: 'Postal Code',
                                              hintText: 'Postal',
                                              controller: controller.postalCodeController,
                                              focusNode: controller.postalCodeFocus,
                                              nextFocusNode: controller.bioFocus,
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
                                        value: controller.selectedCurrency.value,
                                        items: currencies.map((c) {
                                          return DropdownMenuItem<String>(
                                            value: c['value'],
                                            child: Text(c['name']!),
                                          );
                                        }).toList(),
                                        onChanged: null,
                                        prefixIcon: Icons.attach_money_rounded,
                                      ),
                                      ProfileDropdown<String>(
                                        label: 'Preferred Language',
                                        hintText: 'Choose language',
                                        value: controller.selectedLanguage.value,
                                        items: languages.map((l) {
                                          return DropdownMenuItem<String>(
                                            value: l,
                                            child: Text(l),
                                          );
                                        }).toList(),
                                        onChanged: (val) => controller.selectedLanguage.value = val,
                                        prefixIcon: Icons.translate_rounded,
                                      ),
                                      ProfileDropdown<String>(
                                        label: 'Timezone',
                                        hintText: 'Choose timezone',
                                        value: controller.selectedTimezone.value,
                                        items: timezones.map((tz) {
                                          return DropdownMenuItem<String>(
                                            value: tz,
                                            child: Text(tz),
                                          );
                                        }).toList(),
                                        onChanged: (val) => controller.selectedTimezone.value = val,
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
                                        controller: controller.bioController,
                                        focusNode: controller.bioFocus,
                                        maxLines: 4,
                                        maxLength: 300,
                                      ),
                                      // Custom character counter
                                      Align(
                                        alignment: Alignment.bottomRight,
                                        child: Text(
                                          '${controller.bioController.text.length} / 300',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: controller.bioController.text.length > 300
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
                      // Save/Discard Sticky Action Bar at the Bottom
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
                            if (controller.hasUnsavedChanges.value) ...[
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: controller.isSaving.value
                                      ? null
                                      : () async {
                                          final discard = await _showDiscardConfirmationDialog(context);
                                          if (discard) {
                                            await controller.discardChanges();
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
                                onPressed: (!controller.hasUnsavedChanges.value || controller.isSaving.value)
                                    ? null
                                    : () => controller.saveProfile(),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  backgroundColor: theme.colorScheme.primary,
                                  disabledBackgroundColor: theme.colorScheme.primary.withValues(alpha: 0.4),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: controller.isSaving.value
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
    });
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

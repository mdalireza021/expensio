import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/widgets/loading_dialog.dart';
import '../../../category/presentation/controllers/category_controller.dart';
import '../../../expense/presentation/controllers/expense_controller.dart';
import '../controllers/settings_controller.dart';
import '../controllers/profile_controller.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../backup/presentation/controllers/backup_controller.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final settingsState = ref.watch(settingsControllerProvider);
    final profileState = ref.watch(profileControllerProvider);
    final categoriesState = ref.watch(categoryControllerProvider);
    final expenseState = ref.watch(expenseControllerProvider);

    final categories = categoriesState.valueOrNull ?? [];
    final paymentMethods = expenseState.valueOrNull?.paymentMethods ?? [];

    final profile = profileState.profile;
    final fullName = profile?.fullName ?? 'Set up Profile';
    final email = profile?.email ?? 'Tap to manage personal details';
    final avatarPath = profile?.avatarPath;
    final occupation = profile?.occupation;

    final imageFile = avatarPath != null ? File(avatarPath) : null;
    final fileExists = imageFile != null && imageFile.existsSync();

    final currencies = [
      {'symbol': '৳', 'name': 'Bangladeshi Taka (৳)'},
      {'symbol': '\$', 'name': 'USD (\$)'},
      {'symbol': '€', 'name': 'EUR (€)'},
      {'symbol': '£', 'name': 'GBP (£)'},
      {'symbol': '¥', 'name': 'JPY (¥)'},
      {'symbol': 'C\$', 'name': 'CAD (C\$)'},
      {'symbol': 'A\$', 'name': 'AUD (A\$)'},
    ];

    final days = ['Monday', 'Sunday'];

    return Scaffold(
      appBar: const CustomAppBar(title: 'Settings'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // User Profile Section
              GestureDetector(
                onTap: () => context.push('/profile'),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 24),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: theme.colorScheme.primary.withValues(alpha: 0.2),
                            width: 2,
                          ),
                        ),
                        child: ClipOval(
                          child: fileExists
                              ? Image.file(
                                  imageFile,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      _buildAvatarPlaceholder(fullName, theme),
                                )
                              : _buildAvatarPlaceholder(fullName, theme),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              fullName,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              email,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? AppColors.textSecondaryDark
                                    : AppColors.textSecondaryLight,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (occupation != null && occupation.trim().isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  occupation,
                                  style: TextStyle(
                                    color: theme.colorScheme.primary,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                    ],
                  ),
                ),
              ),

              // Theme Options
              Text(
                'Theme Preferences',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                ),
                child: SwitchListTile(
                  title: const Text('Dark Mode', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    settingsState.isDarkMode ? 'Theme set to dark mode' : 'Theme set to light mode',
                    style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                  ),
                  value: settingsState.isDarkMode,
                  activeThumbColor: theme.colorScheme.primary,
                  onChanged: (val) => ref.read(settingsControllerProvider.notifier).toggleDarkMode(val),
                ),
              ),
              const SizedBox(height: 24),

              // Regional Settings
              Text(
                'Regional Configurations',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                ),
                child: Column(
                  children: [
                    // Currency Dropdown
                    _buildDropdownRow(
                      theme,
                      label: 'Currency Symbol',
                      value: settingsState.currencySymbol,
                      items: currencies.map((c) {
                        return DropdownMenuItem<String>(
                          value: c['symbol'],
                          child: Text(c['name']!),
                        );
                      }).toList(),
                      onChanged: null,
                    ),
                    const Divider(height: 24),
                    // First Day of Week
                    _buildDropdownRow(
                      theme,
                      label: 'First Day of Week',
                      value: settingsState.firstDayOfWeek,
                      items: days.map((d) {
                        return DropdownMenuItem<String>(
                          value: d,
                          child: Text(d),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          ref.read(settingsControllerProvider.notifier).setFirstDayOfWeek(val);
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Default Entry Fallbacks
              Text(
                'Default Seeding Templates',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                ),
                child: Column(
                  children: [
                    // Default Category
                    _buildDropdownRow<int?>(
                      theme,
                      label: 'Default Category',
                      value: settingsState.defaultCategoryId,
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('None (Select manually)'),
                        ),
                        ...categories.map((c) {
                          return DropdownMenuItem<int?>(
                            value: c.id,
                            child: Text(c.name),
                          );
                        }),
                      ],
                      onChanged: (val) => ref.read(settingsControllerProvider.notifier).setDefaultCategory(val),
                    ),
                    const Divider(height: 24),
                    // Default Payment Method
                    _buildDropdownRow<int?>(
                      theme,
                      label: 'Default Payment Method',
                      value: settingsState.defaultPaymentMethodId,
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('None (Select manually)'),
                        ),
                        ...paymentMethods.map((pm) {
                          return DropdownMenuItem<int?>(
                            value: pm.id,
                            child: Text(pm.name),
                          );
                        }),
                      ],
                      onChanged: (val) => ref.read(settingsControllerProvider.notifier).setDefaultPaymentMethod(val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Budgeting Section
              Text(
                'Budgeting Preferences',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                ),
                child: ListTile(
                  title: const Text('Manage Monthly Budgets', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    'Set and view limits for specific months',
                    style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  onTap: () => context.push('/budgets'),
                ),
              ),
              const SizedBox(height: 24),

              // Data Management Section
              Text(
                'Data Management',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                ),
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('Backup Data', style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                        'Export all local app data to a JSON file',
                        style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                      onTap: () => context.push('/backup'),
                    ),
                    Divider(height: 1, color: isDark ? AppColors.borderDark : AppColors.borderLight),
                    ListTile(
                      title: const Text('Restore Data', style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                        'Import and recover data from a JSON backup file',
                        style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                      onTap: () async {
                        ValueNotifier<String>? currentDialogNotifier;
                        await ref.read(backupControllerProvider.notifier).pickAndValidateBackupFile(
                          onProgress: (message) {
                            if (currentDialogNotifier == null) {
                              currentDialogNotifier = LoadingDialog.show(context, initialMessage: message);
                            } else {
                              currentDialogNotifier!.value = message;
                            }
                          },
                          onError: (title, message) {
                            if (currentDialogNotifier != null) {
                              LoadingDialog.hide(context);
                            }
                            showDialog(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                  title: Row(
                                    children: [
                                      const Icon(Icons.error_outline_rounded, color: Colors.red, size: 28),
                                      const SizedBox(width: 10),
                                      Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                  content: Text(message),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.of(context).pop(),
                                      child: const Text('OK'),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                          onSuccess: () {
                            if (currentDialogNotifier != null) {
                              LoadingDialog.hide(context);
                            }
                            context.push('/restore');
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),

              // Logout Button
              ElevatedButton.icon(
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Confirm Logout'),
                      content: const Text('Are you sure you want to sign out of your account?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          child: const Text('Logout', style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    ref.read(authControllerProvider.notifier).logout();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark ? const Color(0xFF2C1616) : const Color(0xFFFFEBEE),
                  foregroundColor: Colors.red,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Sign Out', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownRow<T>(
    ThemeData theme, {
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?>? onChanged,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            value: value,
            items: items,
            onChanged: onChanged,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarPlaceholder(String name, ThemeData theme) {
    final initials = name.trim().isEmpty || name == 'Set up Profile'
        ? 'EX'
        : name
            .trim()
            .split(' ')
            .take(2)
            .map((word) => word[0].toUpperCase())
            .join('');

    return Container(
      color: theme.colorScheme.primary.withValues(alpha: 0.1),
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            color: theme.colorScheme.primary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

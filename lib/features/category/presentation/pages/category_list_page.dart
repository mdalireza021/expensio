import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/app_notification_service.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../domain/entities/category.dart';
import '../controllers/category_controller.dart';

class CategoryListPage extends ConsumerWidget {
  const CategoryListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final categoriesState = ref.watch(categoryControllerProvider);

    return Scaffold(
      appBar: const CustomAppBar(title: 'Categories'),
      body: categoriesState.when(
        loading: () => const LoadingWidget(message: 'Loading categories...'),
        error: (err, stack) => AppErrorWidget(
          errorMessage: err.toString().replaceFirst('Exception: ', ''),
          onRetry: () => ref.read(categoryControllerProvider.notifier).loadCategories(),
        ),
        data: (categories) {
          if (categories.isEmpty) {
            return const EmptyWidget(
              title: 'No Categories',
              description: 'Tap the + button to create a custom category.',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? AppColors.borderDark : AppColors.borderLight,
                      width: 1,
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: Container(
                      height: 48,
                      width: 48,
                      decoration: BoxDecoration(
                        color: Color(category.colorValue).withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        IconData(category.iconCode, fontFamily: 'MaterialIcons'),
                        color: Color(category.colorValue),
                      ),
                    ),
                    title: Text(
                      category.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.2,
                      ),
                    ),
                    trailing: category.isDefault
                        ? Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: (isDark ? AppColors.borderDark : AppColors.borderLight),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'System',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_rounded, size: 20),
                                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                onPressed: () => _showCategorySheet(context, ref, category: category),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, size: 20),
                                color: theme.colorScheme.error,
                                onPressed: () => _confirmDelete(context, ref, category),
                              ),
                            ],
                          ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () => _showCategorySheet(context, ref),
        label: const Text('Add Category', style: TextStyle(fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.add_rounded),
      ),
    );
  }

  void _showCategorySheet(BuildContext context, WidgetRef ref, {Category? category}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isEdit = category != null;

    final nameController = TextEditingController(text: category?.name ?? '');
    int selectedColorVal = category?.colorValue ?? AppColors.categoryColors.first.toARGB32();
    int selectedIconCode = category?.iconCode ?? Icons.shopping_bag.codePoint;

    final icons = [
      Icons.shopping_bag.codePoint,
      Icons.restaurant.codePoint,
      Icons.directions_car.codePoint,
      Icons.medical_services.codePoint,
      Icons.sports_esports.codePoint,
      Icons.receipt_long.codePoint,
      Icons.school.codePoint,
      Icons.flight.codePoint,
      Icons.attach_money.codePoint,
      Icons.trending_up.codePoint,
      Icons.home.codePoint,
      Icons.pets.codePoint,
      Icons.work.codePoint,
      Icons.fitness_center.codePoint,
      Icons.local_grocery_store.codePoint,
      Icons.movie.codePoint,
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 32,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isEdit ? 'Edit Category' : 'New Category',
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      hintText: 'Category Name',
                      prefixIcon: Icon(Icons.label_outline_rounded),
                    ),
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Select Icon',
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 48,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: icons.length,
                      itemBuilder: (context, idx) {
                        final code = icons[idx];
                        final isSelected = selectedIconCode == code;
                        return GestureDetector(
                          onTap: () => setState(() => selectedIconCode = code),
                          child: Container(
                            margin: const EdgeInsets.only(right: 12),
                            width: 44,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? theme.colorScheme.primary.withValues(alpha: 0.15)
                                  : Colors.transparent,
                              border: Border.all(
                                color: isSelected
                                    ? theme.colorScheme.primary
                                    : (isDark ? AppColors.borderDark : AppColors.borderLight),
                                width: 1.5,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              IconData(code, fontFamily: 'MaterialIcons'),
                              size: 20,
                              color: isSelected
                                  ? theme.colorScheme.primary
                                  : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Select Color',
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: AppColors.categoryColors.length,
                      itemBuilder: (context, idx) {
                        final color = AppColors.categoryColors[idx];
                        final isSelected = selectedColorVal == color.toARGB32();
                        return GestureDetector(
                          onTap: () => setState(() => selectedColorVal = color.toARGB32()),
                          child: Container(
                            margin: const EdgeInsets.only(right: 12),
                            width: 36,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? (isDark ? Colors.white : Colors.black)
                                    : Colors.transparent,
                                width: 2.5,
                              ),
                            ),
                            child: isSelected
                                ? Icon(
                                    Icons.check,
                                    size: 16,
                                    color: color.computeLuminance() > 0.5 ? Colors.black : Colors.white,
                                  )
                                : null,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    text: isEdit ? 'Save Changes' : 'Create Category',
                    onPressed: () {
                      final name = nameController.text.trim();
                      if (name.isEmpty) {
                        AppNotificationService.showWarning(
                          title: 'Field Required',
                          message: 'Please enter category name',
                        );
                        return;
                      }

                      final catNotifier = ref.read(categoryControllerProvider.notifier);
                      if (isEdit) {
                        catNotifier.updateCategory(category.copyWith(
                          name: name,
                          iconCode: selectedIconCode,
                          colorValue: selectedColorVal,
                        ));
                      } else {
                        catNotifier.addCategory(
                          name: name,
                          iconCode: selectedIconCode,
                          colorValue: selectedColorVal,
                        );
                      }
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, Category category) {
    if (category.id == null) return;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          title: const Text('Delete Category'),
          content: Text('Are you sure you want to delete "${category.name}"? All expenses associated with this category will be deleted too.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.error,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              onPressed: () {
                ref.read(categoryControllerProvider.notifier).deleteCategory(category.id!);
                Navigator.of(context).pop();
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}

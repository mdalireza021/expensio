import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/presentation/controllers/settings_controller.dart';
import 'features/category/presentation/bindings/category_binding.dart';
import 'features/expense/presentation/bindings/expense_binding.dart';
import 'features/budget/presentation/bindings/budget_binding.dart';

void main() async {
  // Ensure Flutter engine is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize SettingsController and wait for preferences loading
  final settingsController = Get.put(SettingsController());
  await settingsController.initPreferences();

  runApp(const ExpensioApp());
}

class ExpensioApp extends StatelessWidget {
  const ExpensioApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsController = Get.find<SettingsController>();

    return Obx(() {
      // Rebuild the GetMaterialApp when initialization completes
      if (!settingsController.isInitialized.value) {
        return const MaterialApp(
          home: Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          ),
        );
      }

      return GetMaterialApp(
        title: 'Expensio',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: settingsController.isDarkMode.value ? ThemeMode.dark : ThemeMode.light,
        initialRoute: AppRoutes.dashboard,
        getPages: AppRoutes.routes,
        // Make sure Category, Expense, & Budget bindings are active globally or on load
        initialBinding: BindingsBuilder(() {
          CategoryBinding().dependencies();
          ExpenseBinding().dependencies();
          BudgetBinding().dependencies();
        }),
      );
    });
  }
}

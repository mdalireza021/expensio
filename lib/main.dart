import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/presentation/controllers/settings_controller.dart';
import 'features/category/presentation/bindings/category_binding.dart';
import 'features/expense/presentation/bindings/expense_binding.dart';
import 'features/budget/presentation/bindings/budget_binding.dart';
import 'features/auth/presentation/bindings/auth_binding.dart';
import 'features/settings/presentation/bindings/profile_binding.dart';

void main() async {
  // Ensure Flutter engine is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase safely (in case config files aren't added yet)
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase initialization failed: $e. Make sure google-services.json / GoogleService-Info.plist are configured.');
  }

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
        initialRoute: AppRoutes.splash, // Redirect initial traffic to the SplashPage
        getPages: AppRoutes.routes,
        // Make sure Auth, Category, Expense, & Budget bindings are active globally
        initialBinding: BindingsBuilder(() {
          AuthBinding().dependencies();
          ProfileBinding().dependencies();
          CategoryBinding().dependencies();
          ExpenseBinding().dependencies();
          BudgetBinding().dependencies();
        }),
      );
    });
  }
}

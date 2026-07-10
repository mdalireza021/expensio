import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsController extends GetxController {
  late final SharedPreferences _prefs;

  final isInitialized = false.obs;

  // Saved Settings States
  final isDarkMode = false.obs;
  final currencySymbol = '\$'.obs;
  final firstDayOfWeek = 'Monday'.obs;
  final defaultPaymentMethodId = RxnInt();
  final defaultCategoryId = RxnInt();

  @override
  void onInit() {
    super.onInit();
    initPreferences();
  }

  Future<void> initPreferences() async {
    _prefs = await SharedPreferences.getInstance();

    // Load values or set defaults
    isDarkMode.value = _prefs.getBool('is_dark_mode') ?? false;
    currencySymbol.value = _prefs.getString('currency') ?? '\$';
    firstDayOfWeek.value = _prefs.getString('first_day_of_week') ?? 'Monday';
    
    final savedPmId = _prefs.getInt('default_payment_method_id');
    if (savedPmId != null) defaultPaymentMethodId.value = savedPmId;

    final savedCatId = _prefs.getInt('default_category_id');
    if (savedCatId != null) defaultCategoryId.value = savedCatId;

    // Apply active theme immediately on startup
    _applyTheme(isDarkMode.value);

    isInitialized.value = true;
  }

  // Preference Writers
  Future<void> toggleDarkMode(bool val) async {
    isDarkMode.value = val;
    await _prefs.setBool('is_dark_mode', val);
    _applyTheme(val);
  }

  Future<void> setCurrency(String currency) async {
    currencySymbol.value = currency;
    await _prefs.setString('currency', currency);
  }

  Future<void> setFirstDayOfWeek(String day) async {
    firstDayOfWeek.value = day;
    await _prefs.setString('first_day_of_week', day);
  }

  Future<void> setDefaultPaymentMethod(int? pmId) async {
    defaultPaymentMethodId.value = pmId;
    if (pmId != null) {
      await _prefs.setInt('default_payment_method_id', pmId);
    } else {
      await _prefs.remove('default_payment_method_id');
    }
  }

  Future<void> setDefaultCategory(int? catId) async {
    defaultCategoryId.value = catId;
    if (catId != null) {
      await _prefs.setInt('default_category_id', catId);
    } else {
      await _prefs.remove('default_category_id');
    }
  }

  void _applyTheme(bool isDark) {
    Get.changeThemeMode(isDark ? ThemeMode.dark : ThemeMode.light);
  }
}

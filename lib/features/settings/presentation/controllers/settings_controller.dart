import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/providers/core_providers.dart';

part 'settings_controller.g.dart';

class SettingsState {
  final bool isInitialized;
  final bool isDarkMode;
  final String currencySymbol;
  final String firstDayOfWeek;
  final int? defaultPaymentMethodId;
  final int? defaultCategoryId;

  SettingsState({
    this.isInitialized = false,
    this.isDarkMode = false,
    this.currencySymbol = '৳',
    this.firstDayOfWeek = 'Monday',
    this.defaultPaymentMethodId,
    this.defaultCategoryId,
  });

  SettingsState copyWith({
    bool? isInitialized,
    bool? isDarkMode,
    String? currencySymbol,
    String? firstDayOfWeek,
    int? defaultPaymentMethodId,
    int? defaultCategoryId,
    bool clearDefaultPaymentMethod = false,
    bool clearDefaultCategory = false,
  }) {
    return SettingsState(
      isInitialized: isInitialized ?? this.isInitialized,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      firstDayOfWeek: firstDayOfWeek ?? this.firstDayOfWeek,
      defaultPaymentMethodId: clearDefaultPaymentMethod ? null : (defaultPaymentMethodId ?? this.defaultPaymentMethodId),
      defaultCategoryId: clearDefaultCategory ? null : (defaultCategoryId ?? this.defaultCategoryId),
    );
  }
}

@riverpod
class SettingsController extends _$SettingsController {
  late final SharedPreferences _prefs;

  @override
  SettingsState build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    final isDark = _prefs.getBool('is_dark_mode') ?? false;
    final currency = _prefs.getString('currency') ?? '৳';
    final firstDay = _prefs.getString('first_day_of_week') ?? 'Monday';
    final defaultPmId = _prefs.getInt('default_payment_method_id');
    final defaultCatId = _prefs.getInt('default_category_id');

    return SettingsState(
      isInitialized: true,
      isDarkMode: isDark,
      currencySymbol: currency,
      firstDayOfWeek: firstDay,
      defaultPaymentMethodId: defaultPmId,
      defaultCategoryId: defaultCatId,
    );
  }

  Future<void> initPreferences() async {
    final isDark = _prefs.getBool('is_dark_mode') ?? false;
    final currency = _prefs.getString('currency') ?? '৳';
    final firstDay = _prefs.getString('first_day_of_week') ?? 'Monday';
    final defaultPmId = _prefs.getInt('default_payment_method_id');
    final defaultCatId = _prefs.getInt('default_category_id');

    state = SettingsState(
      isInitialized: true,
      isDarkMode: isDark,
      currencySymbol: currency,
      firstDayOfWeek: firstDay,
      defaultPaymentMethodId: defaultPmId,
      defaultCategoryId: defaultCatId,
    );
  }

  Future<void> toggleDarkMode(bool val) async {
    await _prefs.setBool('is_dark_mode', val);
    state = state.copyWith(isDarkMode: val);
  }

  Future<void> setCurrency(String currency) async {
    await _prefs.setString('currency', currency);
    state = state.copyWith(currencySymbol: currency);
  }

  Future<void> setFirstDayOfWeek(String day) async {
    await _prefs.setString('first_day_of_week', day);
    state = state.copyWith(firstDayOfWeek: day);
  }

  Future<void> setDefaultPaymentMethod(int? pmId) async {
    if (pmId != null) {
      await _prefs.setInt('default_payment_method_id', pmId);
      state = state.copyWith(defaultPaymentMethodId: pmId, clearDefaultPaymentMethod: false);
    } else {
      await _prefs.remove('default_payment_method_id');
      state = state.copyWith(clearDefaultPaymentMethod: true);
    }
  }

  Future<void> setDefaultCategory(int? catId) async {
    if (catId != null) {
      await _prefs.setInt('default_category_id', catId);
      state = state.copyWith(defaultCategoryId: catId, clearDefaultCategory: false);
    } else {
      await _prefs.remove('default_category_id');
      state = state.copyWith(clearDefaultCategory: true);
    }
  }
}

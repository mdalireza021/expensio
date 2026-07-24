import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SharedPreferences _prefs;

  SettingsRepositoryImpl(this._prefs);

  @override
  bool isDarkMode() {
    return _prefs.getBool('is_dark_mode') ?? false;
  }

  @override
  Future<void> setDarkMode(bool value) async {
    await _prefs.setBool('is_dark_mode', value);
  }

  @override
  String getCurrencySymbol() {
    return _prefs.getString('currency') ?? '৳';
  }

  @override
  Future<void> setCurrencySymbol(String symbol) async {
    await _prefs.setString('currency', symbol);
  }

  @override
  String getFirstDayOfWeek() {
    return _prefs.getString('first_day_of_week') ?? 'Monday';
  }

  @override
  Future<void> setFirstDayOfWeek(String day) async {
    await _prefs.setString('first_day_of_week', day);
  }

  @override
  int? getDefaultPaymentMethodId() {
    return _prefs.getInt('default_payment_method_id');
  }

  @override
  Future<void> setDefaultPaymentMethodId(int? id) async {
    if (id != null) {
      await _prefs.setInt('default_payment_method_id', id);
    } else {
      await _prefs.remove('default_payment_method_id');
    }
  }

  @override
  int? getDefaultCategoryId() {
    return _prefs.getInt('default_category_id');
  }

  @override
  Future<void> setDefaultCategoryId(int? id) async {
    if (id != null) {
      await _prefs.setInt('default_category_id', id);
    } else {
      await _prefs.remove('default_category_id');
    }
  }

  @override
  bool isRememberMe() {
    return _prefs.getBool('auth_remember_me') ?? false;
  }

  @override
  Future<void> setRememberMe(bool value) async {
    await _prefs.setBool('auth_remember_me', value);
  }

  @override
  String getRememberedEmail() {
    return _prefs.getString('auth_remembered_email') ?? '';
  }

  @override
  Future<void> setRememberedEmail(String email) async {
    await _prefs.setString('auth_remembered_email', email);
  }

  @override
  Future<void> removeRememberedEmail() async {
    await _prefs.remove('auth_remembered_email');
  }
}

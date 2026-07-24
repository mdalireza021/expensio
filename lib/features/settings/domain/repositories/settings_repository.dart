abstract class SettingsRepository {
  bool isDarkMode();
  Future<void> setDarkMode(bool value);

  String getCurrencySymbol();
  Future<void> setCurrencySymbol(String symbol);

  String getFirstDayOfWeek();
  Future<void> setFirstDayOfWeek(String day);

  int? getDefaultPaymentMethodId();
  Future<void> setDefaultPaymentMethodId(int? id);

  int? getDefaultCategoryId();
  Future<void> setDefaultCategoryId(int? id);

  // Authentication preferences
  bool isRememberMe();
  Future<void> setRememberMe(bool value);

  String getRememberedEmail();
  Future<void> setRememberedEmail(String email);
  Future<void> removeRememberedEmail();
}

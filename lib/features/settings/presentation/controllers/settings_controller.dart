import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../providers/settings_providers.dart';
import '../../domain/repositories/settings_repository.dart';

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
  late final SettingsRepository _settingsRepository;

  @override
  SettingsState build() {
    _settingsRepository = ref.watch(settingsRepositoryProvider);
    final isDark = _settingsRepository.isDarkMode();
    final currency = _settingsRepository.getCurrencySymbol();
    final firstDay = _settingsRepository.getFirstDayOfWeek();
    final defaultPmId = _settingsRepository.getDefaultPaymentMethodId();
    final defaultCatId = _settingsRepository.getDefaultCategoryId();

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
    final isDark = _settingsRepository.isDarkMode();
    final currency = _settingsRepository.getCurrencySymbol();
    final firstDay = _settingsRepository.getFirstDayOfWeek();
    final defaultPmId = _settingsRepository.getDefaultPaymentMethodId();
    final defaultCatId = _settingsRepository.getDefaultCategoryId();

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
    await _settingsRepository.setDarkMode(val);
    state = state.copyWith(isDarkMode: val);
  }

  Future<void> setCurrency(String currency) async {
    await _settingsRepository.setCurrencySymbol(currency);
    state = state.copyWith(currencySymbol: currency);
  }

  Future<void> setFirstDayOfWeek(String day) async {
    await _settingsRepository.setFirstDayOfWeek(day);
    state = state.copyWith(firstDayOfWeek: day);
  }

  Future<void> setDefaultPaymentMethod(int? pmId) async {
    await _settingsRepository.setDefaultPaymentMethodId(pmId);
    if (pmId != null) {
      state = state.copyWith(defaultPaymentMethodId: pmId, clearDefaultPaymentMethod: false);
    } else {
      state = state.copyWith(clearDefaultPaymentMethod: true);
    }
  }

  Future<void> setDefaultCategory(int? catId) async {
    await _settingsRepository.setDefaultCategoryId(catId);
    if (catId != null) {
      state = state.copyWith(defaultCategoryId: catId, clearDefaultCategory: false);
    } else {
      state = state.copyWith(clearDefaultCategory: true);
    }
  }
}

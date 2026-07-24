import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/services/app_notification_service.dart';
import '../../../settings/domain/entities/profile.dart';
import '../../../settings/domain/repositories/settings_repository.dart';
import '../../../settings/providers/profile_providers.dart';
import '../../../settings/providers/settings_providers.dart';
import '../../domain/entities/app_user.dart';
import '../../providers/auth_providers.dart';

part 'auth_controller.g.dart';

class AuthControllerState {
  final bool isLoading;
  final bool isPasswordVisible;
  final bool rememberMe;
  final String rememberedEmail;
  final AppUser? user;

  AuthControllerState({
    this.isLoading = false,
    this.isPasswordVisible = false,
    this.rememberMe = false,
    this.rememberedEmail = '',
    this.user,
  });

  AuthControllerState copyWith({
    bool? isLoading,
    bool? isPasswordVisible,
    bool? rememberMe,
    String? rememberedEmail,
    AppUser? user,
  }) {
    return AuthControllerState(
      isLoading: isLoading ?? this.isLoading,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
      rememberMe: rememberMe ?? this.rememberMe,
      rememberedEmail: rememberedEmail ?? this.rememberedEmail,
      user: user ?? this.user,
    );
  }
}

@riverpod
class AuthController extends _$AuthController {
  bool _isDisposed = false;

  @override
  AuthControllerState build() {
    final settingsRepo = ref.watch(settingsRepositoryProvider);
    final remember = settingsRepo.isRememberMe();
    final email = remember ? settingsRepo.getRememberedEmail() : '';

    ref.onDispose(() {
      _isDisposed = true;
    });

    return AuthControllerState(
      rememberMe: remember,
      rememberedEmail: email,
    );
  }

  void togglePasswordVisibility() {
    state = state.copyWith(isPasswordVisible: !state.isPasswordVisible);
  }

  void toggleRememberMe(bool value) {
    state = state.copyWith(rememberMe: value);
  }

  Future<void> _ensureProfileInitialized(AppUser user) async {
    final getProfile = ref.read(getProfileUseCaseProvider);
    final saveProfile = ref.read(saveProfileUseCaseProvider);

    final result = await getProfile();
    await result.fold(
      (profile) async {
        if (profile == null) {
          final now = DateTime.now();
          final newProfile = Profile(
            id: user.uid,
            fullName: user.displayName ?? user.email.split('@').first,
            email: user.email,
            createdAt: now,
            updatedAt: now,
          );
          await saveProfile(newProfile);
        }
      },
      (failure) async {
        final now = DateTime.now();
        final newProfile = Profile(
          id: user.uid,
          fullName: user.displayName ?? user.email.split('@').first,
          email: user.email,
          createdAt: now,
          updatedAt: now,
          currency: '৳',
        );
        await saveProfile(newProfile);
      },
    );
  }

  Future<void> login({required String email, required String password}) async {
    if (email.isEmpty || password.isEmpty) {
      AppNotificationService.showWarning(
        title: 'Input Required',
        message: 'Please enter email and password.',
      );
      return;
    }

    state = state.copyWith(isLoading: true);

    final loginUseCase = ref.read(loginUseCaseProvider);
    final result = await loginUseCase(email, password);

    result.fold(
      (user) async {
        final settingsRepo = ref.read(settingsRepositoryProvider);
        if (!_isDisposed && state.rememberMe) {
          await settingsRepo.setRememberMe(true);
          await settingsRepo.setRememberedEmail(email);
        } else if (!_isDisposed) {
          await settingsRepo.setRememberMe(false);
          await settingsRepo.removeRememberedEmail();
        }

        await _ensureProfileInitialized(user);

        AppNotificationService.showSuccess(
          title: 'Welcome Back',
          message: 'Successfully logged in!',
        );
      },
      (failure) {
        AppNotificationService.showError(
          title: 'Login Failed',
          message: failure.message,
        );
      },
    );

    if (!_isDisposed) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true);

    final logoutUseCase = ref.read(logoutUseCaseProvider);
    final result = await logoutUseCase();

    result.fold(
      (success) {
        AppNotificationService.showInfo(
          title: 'Logged Out',
          message: 'You have been signed out.',
        );
      },
      (failure) {
        AppNotificationService.showError(
          title: 'Logout Failed',
          message: failure.message,
        );
      },
    );

    if (!_isDisposed) {
      state = state.copyWith(isLoading: false);
    }
  }
}

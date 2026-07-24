import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/services/app_notification_service.dart';
import '../../../settings/presentation/providers/profile_providers.dart';
import '../../../settings/domain/entities/profile.dart';
import '../../domain/entities/app_user.dart';
import '../providers/auth_providers.dart';

part 'auth_controller.g.dart';

class AuthControllerState {
  final bool isLoading;
  final bool isPasswordVisible;
  final bool rememberMe;
  final AppUser? user;

  AuthControllerState({
    this.isLoading = false,
    this.isPasswordVisible = false,
    this.rememberMe = false,
    this.user,
  });

  AuthControllerState copyWith({
    bool? isLoading,
    bool? isPasswordVisible,
    bool? rememberMe,
    AppUser? user,
  }) {
    return AuthControllerState(
      isLoading: isLoading ?? this.isLoading,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
      rememberMe: rememberMe ?? this.rememberMe,
      user: user ?? this.user,
    );
  }
}

@riverpod
class AuthController extends _$AuthController {
  late final SharedPreferences _prefs;
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool _isDisposed = false;

  @override
  AuthControllerState build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    final remember = _prefs.getBool('auth_remember_me') ?? false;
    if (remember) {
      emailController.text = _prefs.getString('auth_remembered_email') ?? '';
    }

    ref.onDispose(() {
      _isDisposed = true;
      emailController.dispose();
      passwordController.dispose();
    });

    return AuthControllerState(rememberMe: remember);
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
        );
        await saveProfile(newProfile);
      },
    );
  }

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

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
        if (!_isDisposed && state.rememberMe) {
          await _prefs.setBool('auth_remember_me', true);
          await _prefs.setString('auth_remembered_email', email);
        } else if (!_isDisposed) {
          await _prefs.setBool('auth_remember_me', false);
          await _prefs.remove('auth_remembered_email');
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
        if (!_isDisposed) {
          if (!state.rememberMe) {
            emailController.clear();
          }
          passwordController.clear();
        }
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

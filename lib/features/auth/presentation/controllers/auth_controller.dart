import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/services/app_notification_service.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/observe_auth_state_usecase.dart';
import '../../../settings/presentation/controllers/profile_controller.dart';
import '../../../settings/domain/usecases/get_profile_usecase.dart';
import '../../../settings/domain/usecases/save_profile_usecase.dart';
import '../../../settings/domain/entities/profile.dart';

class AuthController extends GetxController {
  final LoginUseCase loginUseCase;
  final LogoutUseCase logoutUseCase;
  final ObserveAuthStateUseCase observeAuthStateUseCase;
  final GetProfileUseCase getProfileUseCase;
  final SaveProfileUseCase saveProfileUseCase;

  AuthController({
    required this.loginUseCase,
    required this.logoutUseCase,
    required this.observeAuthStateUseCase,
    required this.getProfileUseCase,
    required this.saveProfileUseCase,
  });

  final rxUser = Rxn<AppUser>();
  final isLoading = false.obs;
  final isPasswordVisible = false.obs;
  final rememberMe = false.obs;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  late final SharedPreferences _prefs;

  @override
  void onInit() {
    super.onInit();
    _initRememberMe();
    _listenToAuthChanges();
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  Future<void> _initRememberMe() async {
    _prefs = await SharedPreferences.getInstance();
    rememberMe.value = _prefs.getBool('auth_remember_me') ?? false;
    if (rememberMe.value) {
      emailController.text = _prefs.getString('auth_remembered_email') ?? '';
    }
  }

  void _listenToAuthChanges() {
    observeAuthStateUseCase().listen((user) async {
      rxUser.value = user;
      if (user != null) {
        // Logged in: check and initialize profile
        await _ensureProfileInitialized(user);
        // Redirect to dashboard
        Get.offAllNamed('/');
      } else {
        // Logged out: redirect to login page
        Get.offAllNamed('/login');
      }
    });
  }

  Future<void> _ensureProfileInitialized(AppUser user) async {
    final result = await getProfileUseCase();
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
          await saveProfileUseCase(newProfile);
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
        await saveProfileUseCase(newProfile);
      },
    );

    // Refresh profile in ProfileController if it's already registered
    if (Get.isRegistered<ProfileController>()) {
      await Get.find<ProfileController>().loadProfile();
    }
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

    isLoading.value = true;

    final result = await loginUseCase(email, password);
    result.fold(
      (user) async {
        if (rememberMe.value) {
          await _prefs.setBool('auth_remember_me', true);
          await _prefs.setString('auth_remembered_email', email);
        } else {
          await _prefs.setBool('auth_remember_me', false);
          await _prefs.remove('auth_remembered_email');
        }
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

    isLoading.value = false;
  }

  Future<void> logout() async {
    isLoading.value = true;
    final result = await logoutUseCase();
    result.fold(
      (success) {
        if (!rememberMe.value) {
          emailController.clear();
        }
        passwordController.clear();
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
    isLoading.value = false;
  }
}



import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Auth mode toggle
enum AuthMode { login, register }

class AuthController extends GetxController {
  // ── Singleton access ─────────────────────────────────────────
  static AuthController get to => Get.find();

  // ── Mode ─────────────────────────────────────────────────────
  final Rx<AuthMode> mode = AuthMode.login.obs;
  bool get isLogin    => mode.value == AuthMode.login;
  bool get isRegister => mode.value == AuthMode.register;

  void switchToLogin()    => mode.value = AuthMode.login;
  void switchToRegister() => mode.value = AuthMode.register;
  void toggleMode() =>
      mode.value = isLogin ? AuthMode.register : AuthMode.login;

  // ── Text Controllers ─────────────────────────────────────────
  final TextEditingController nameCtrl     = TextEditingController();
  final TextEditingController emailCtrl    = TextEditingController();
  final TextEditingController passwordCtrl = TextEditingController();
  final TextEditingController confirmCtrl  = TextEditingController();

  // ── Focus Nodes ──────────────────────────────────────────────
  final FocusNode nameFocus     = FocusNode();
  final FocusNode emailFocus    = FocusNode();
  final FocusNode passwordFocus = FocusNode();
  final FocusNode confirmFocus  = FocusNode();

  // ── Field active states (for animated borders) ───────────────
  final RxBool isNameFocused     = false.obs;
  final RxBool isEmailFocused    = false.obs;
  final RxBool isPasswordFocused = false.obs;
  final RxBool isConfirmFocused  = false.obs;

  // ── Reactive field values ────────────────────────────────────
  final RxString name            = ''.obs;
  final RxString email           = ''.obs;
  final RxString password        = ''.obs;
  final RxString confirmPassword = ''.obs;

  // ── Validation errors ─────────────────────────────────────────
  final RxString nameError     = ''.obs;
  final RxString emailError    = ''.obs;
  final RxString passwordError = ''.obs;
  final RxString confirmError  = ''.obs;

  // ── UI state ──────────────────────────────────────────────────
  final RxBool isLoading         = false.obs;
  final RxBool isPasswordVisible = false.obs;
  final RxBool isConfirmVisible  = false.obs;
  final RxBool rememberMe        = false.obs;
  final RxBool acceptTerms       = false.obs;

  // ── Social auth loading ───────────────────────────────────────
  final RxBool isGoogleLoading = false.obs;
  final RxBool isAppleLoading  = false.obs;

  // ── Getters ───────────────────────────────────────────────────
  bool get isFormValid {
    if (isLogin) {
      return email.value.isNotEmpty && password.value.isNotEmpty;
    } else {
      return name.value.isNotEmpty &&
          email.value.isNotEmpty &&
          password.value.isNotEmpty &&
          confirmPassword.value.isNotEmpty &&
          acceptTerms.value;
    }
  }

  // ── Lifecycle ─────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    _attachListeners();
  }

  void _attachListeners() {
    nameCtrl.addListener(() => name.value = nameCtrl.text);
    emailCtrl.addListener(() => email.value = emailCtrl.text);
    passwordCtrl.addListener(() => password.value = passwordCtrl.text);
    confirmCtrl.addListener(() => confirmPassword.value = confirmCtrl.text);

    nameFocus.addListener(() => isNameFocused.value = nameFocus.hasFocus);
    emailFocus.addListener(() => isEmailFocused.value = emailFocus.hasFocus);
    passwordFocus.addListener(() => isPasswordFocused.value = passwordFocus.hasFocus);
    confirmFocus.addListener(() => isConfirmFocused.value = confirmFocus.hasFocus);
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    passwordCtrl.dispose();
    confirmCtrl.dispose();
    nameFocus.dispose();
    emailFocus.dispose();
    passwordFocus.dispose();
    confirmFocus.dispose();
    super.onClose();
  }

  // ── Toggle password visibility ────────────────────────────────
  void togglePasswordVisibility() =>
      isPasswordVisible.value = !isPasswordVisible.value;

  void toggleConfirmVisibility() =>
      isConfirmVisible.value = !isConfirmVisible.value;

  // ── Validation ────────────────────────────────────────────────
  bool _validateFields() {
    bool valid = true;

    if (isRegister && name.value.trim().isEmpty) {
      nameError.value = 'Full name is required';
      valid = false;
    } else {
      nameError.value = '';
    }

    if (!GetUtils.isEmail(email.value.trim())) {
      emailError.value = 'Enter a valid email address';
      valid = false;
    } else {
      emailError.value = '';
    }

    if (password.value.length < 8) {
      passwordError.value = 'Password must be at least 8 characters';
      valid = false;
    } else {
      passwordError.value = '';
    }

    if (isRegister && confirmPassword.value != password.value) {
      confirmError.value = 'Passwords do not match';
      valid = false;
    } else {
      confirmError.value = '';
    }

    return valid;
  }

  // ── Clear fields on mode switch ───────────────────────────────
  void _clearFields() {
    nameCtrl.clear();
    emailCtrl.clear();
    passwordCtrl.clear();
    confirmCtrl.clear();
    nameError.value = '';
    emailError.value = '';
    passwordError.value = '';
    confirmError.value = '';
  }

  void onModeSwitch(AuthMode newMode) {
    _clearFields();
    mode.value = newMode;
  }

  // ── LOGIN ─────────────────────────────────────────────────────
  Future<void> login() async {
    if (!_validateFields()) return;
    try {
      isLoading.value = true;
      // TODO: Replace with your API call
      // e.g. await AuthService.login(email: email.value, password: password.value);
      await Future.delayed(const Duration(seconds: 2)); // remove in production

      // TODO: Navigate to home
      // Get.offAllNamed(Routes.home);
    } catch (e) {
      // TODO: Handle error
      Get.snackbar(
        'Login Failed',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFF4E6A).withOpacity(0.9),
        colorText: Colors.white,
        borderRadius: 12,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isLoading.value = false;
    }
  }

  // ── REGISTER ──────────────────────────────────────────────────
  Future<void> register() async {
    if (!_validateFields()) return;
    try {
      isLoading.value = true;
      // TODO: Replace with your API call
      // e.g. await AuthService.register(name: name.value, email: email.value, password: password.value);
      await Future.delayed(const Duration(seconds: 2)); // remove in production

      // TODO: Navigate to verify email or home
      // Get.offAllNamed(Routes.verifyEmail);
    } catch (e) {
      Get.snackbar(
        'Registration Failed',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFF4E6A).withOpacity(0.9),
        colorText: Colors.white,
        borderRadius: 12,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isLoading.value = false;
    }
  }

  // ── FORGOT PASSWORD ───────────────────────────────────────────
  Future<void> forgotPassword() async {
    if (!GetUtils.isEmail(email.value.trim())) {
      Get.snackbar(
        'Enter Email',
        'Please enter your email address first',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFFB84D).withOpacity(0.9),
        colorText: Colors.white,
        borderRadius: 12,
        margin: const EdgeInsets.all(16),
      );
      return;
    }
    // TODO: Implement forgot password API call
    // e.g. await AuthService.forgotPassword(email: email.value);
  }

  // ── GOOGLE SIGN IN ────────────────────────────────────────────
  Future<void> signInWithGoogle() async {
    try {
      isGoogleLoading.value = true;
      // TODO: Implement Google Sign In
      // e.g. await AuthService.googleSignIn();
      await Future.delayed(const Duration(seconds: 2)); // remove in production
    } catch (e) {
      Get.snackbar('Google Sign In Failed', e.toString());
    } finally {
      isGoogleLoading.value = false;
    }
  }

  // ── APPLE SIGN IN ─────────────────────────────────────────────
  Future<void> signInWithApple() async {
    try {
      isAppleLoading.value = true;
      // TODO: Implement Apple Sign In
      // e.g. await AuthService.appleSignIn();
      await Future.delayed(const Duration(seconds: 2)); // remove in production
    } catch (e) {
      Get.snackbar('Apple Sign In Failed', e.toString());
    } finally {
      isAppleLoading.value = false;
    }
  }
}
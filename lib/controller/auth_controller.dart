import 'dart:convert';
import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subcare/core/app_strings.dart';
import 'package:subcare/model/api_response.dart';
import 'package:subcare/model/user_model.dart';
import 'package:subcare/views/home_screen.dart';

/// Auth mode toggle
enum AuthMode { login, register }

class AuthController extends GetxController {
  // ── Singleton access ─────────────────────────────────────────
  static AuthController get to => Get.find();

  // ── Mode ─────────────────────────────────────────────────────
  final Rx<AuthMode> mode = AuthMode.login.obs;
  bool get isLogin => mode.value == AuthMode.login;
  bool get isRegister => mode.value == AuthMode.register;

  void switchToLogin() => mode.value = AuthMode.login;
  void switchToRegister() => mode.value = AuthMode.register;
  void toggleMode() =>
      mode.value = isLogin ? AuthMode.register : AuthMode.login;

  // ── Text Controllers ─────────────────────────────────────────
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController phoneCtrl = TextEditingController();
  final TextEditingController passwordCtrl = TextEditingController();
  final TextEditingController confirmCtrl = TextEditingController();

  // ── Focus Nodes ──────────────────────────────────────────────
  final FocusNode nameFocus = FocusNode();
  final FocusNode emailFocus = FocusNode();
  final FocusNode phoneFocus = FocusNode();
  final FocusNode passwordFocus = FocusNode();
  final FocusNode confirmFocus = FocusNode();

  // ── Field active states (for animated borders) ───────────────
  final RxBool isNameFocused = false.obs;
  final RxBool isEmailFocused = false.obs;
  final RxBool isPhoneFocused = false.obs;
  final RxBool isPasswordFocused = false.obs;
  final RxBool isConfirmFocused = false.obs;

  // ── Reactive field values ────────────────────────────────────
  final RxString name = ''.obs;
  final RxString email = ''.obs;
  final RxString phone = ''.obs;
  final RxString password = ''.obs;
  final RxString confirmPassword = ''.obs;

  // ── Validation errors ─────────────────────────────────────────
  final RxString nameError = ''.obs;
  final RxString emailError = ''.obs;
  final RxString phoneError = ''.obs;
  final RxString passwordError = ''.obs;
  final RxString confirmError = ''.obs;

  // ── UI state ──────────────────────────────────────────────────
  final RxBool isLoading = false.obs;
  final RxBool isPasswordVisible = false.obs;
  final RxBool isConfirmVisible = false.obs;
  final RxBool rememberMe = false.obs;
  final RxBool acceptTerms = false.obs;

  // ── Social auth loading ───────────────────────────────────────
  final RxBool isGoogleLoading = false.obs;
  final RxBool isAppleLoading = false.obs;

  // ── Getters ───────────────────────────────────────────────────
  bool get isFormValid {
    if (isLogin) {
      return email.value.isNotEmpty && password.value.isNotEmpty;
    } else {
      return name.value.isNotEmpty &&
          email.value.isNotEmpty &&
          phone.value.isNotEmpty &&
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
    phoneCtrl.addListener(() => phone.value = phoneCtrl.text);
    passwordCtrl.addListener(() => password.value = passwordCtrl.text);
    confirmCtrl.addListener(() => confirmPassword.value = confirmCtrl.text);

    nameFocus.addListener(() => isNameFocused.value = nameFocus.hasFocus);
    emailFocus.addListener(() => isEmailFocused.value = emailFocus.hasFocus);
    phoneFocus.addListener(() => isPhoneFocused.value = phoneFocus.hasFocus);
    passwordFocus.addListener(
      () => isPasswordFocused.value = passwordFocus.hasFocus,
    );
    confirmFocus.addListener(
      () => isConfirmFocused.value = confirmFocus.hasFocus,
    );
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    passwordCtrl.dispose();
    confirmCtrl.dispose();
    nameFocus.dispose();
    emailFocus.dispose();
    phoneFocus.dispose();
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

    if (isRegister && phone.value.trim().isEmpty) {
      phoneError.value = 'Phone number is required';
      valid = false;
    } else {
      phoneError.value = '';
    }

    if (password.value.length < 6) {
      passwordError.value = 'Password must be at least 6 characters';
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

    if (isRegister && !acceptTerms.value) {
      Get.snackbar(
        'Terms of Service',
        'Please accept the Terms of Service and Privacy Policy to continue.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFFB84D).withOpacity(0.9),
        colorText: Colors.white,
        borderRadius: 12,
        margin: const EdgeInsets.all(16),
      );
      valid = false;
    }

    return valid;
  }

  // ── Clear fields on mode switch ───────────────────────────────
  void _clearFields() {
    nameCtrl.clear();
    emailCtrl.clear();
    phoneCtrl.clear();
    passwordCtrl.clear();
    confirmCtrl.clear();
    nameError.value = '';
    emailError.value = '';
    phoneError.value = '';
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

      final url = Uri.parse(loginUrl); // TODO: Replace with your actual URL

      final requestBody = {
        "email": email.value.trim(),
        "password": password.value,
      };

      developer.log(
        'Login Request: $url | Email: ${email.value.trim()}',
        name: 'AuthController',
      );

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      developer.log(
        'Login Response: ${response.statusCode} | Body: ${response.body}',
        name: 'AuthController',
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonResponse = jsonDecode(response.body);

        final apiResponse = ApiResponse<UserModel>.fromJson(
          jsonResponse,
          (data) => UserModel.fromJson(data as Map<String, dynamic>),
        );

        if (apiResponse.status && apiResponse.data != null) {
          // Save token to SharedPreferences
          final prefs = await SharedPreferences.getInstance();
          if (apiResponse.data!.token != null) {
            await prefs.setString('auth_token', apiResponse.data!.token!);
          }

          Get.snackbar('Success', apiResponse.message);
          Get.to(() => HomeScreen());

          // TODO: Navigate to home
          // Get.offAllNamed('/home');
        } else {
          throw Exception(
            apiResponse.message.isNotEmpty
                ? apiResponse.message
                : 'Login failed',
          );
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      developer.log(
        'Login Exception',
        name: 'AuthController',
        error: e,
        stackTrace: stackTrace,
      );
      Get.snackbar(
        'Login Failed',
        e.toString().replaceAll('Exception: ', ''),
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

      final url = Uri.parse(registerurl); // TODO: Replace with your actual URL

      final requestBody = {
        "name": name.value.trim(),
        "email": email.value.trim(),
        "phone": phone.value.trim(),
        "password": password.value,
      };

      developer.log(
        'Register Request: $url | Email: ${email.value.trim()}',
        name: 'AuthController',
      );

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      developer.log(
        'Register Response: ${response.statusCode} | Body: ${response.body}',
        name: 'AuthController',
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonResponse = jsonDecode(response.body);

        // Map response to ApiResponse and pass UserModel.fromJson as a factory
        final apiResponse = ApiResponse<UserModel>.fromJson(
          jsonResponse,
          (data) => UserModel.fromJson(data as Map<String, dynamic>),
        );

        if (apiResponse.status && apiResponse.data != null) {
          // Example of success handling
          Get.snackbar('Success', apiResponse.message);

          // TODO: Navigate to verify email or home
          // Get.offAllNamed(Routes.verifyEmail);
        } else {
          throw Exception(
            apiResponse.message.isNotEmpty
                ? apiResponse.message
                : 'Registration failed',
          );
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      developer.log(
        'Register Exception',
        name: 'AuthController',
        error: e,
        stackTrace: stackTrace,
      );
      Get.snackbar(
        'Registration Failed',
        e.toString().replaceAll('Exception: ', ''),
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

  // ── AUTO LOGIN (Call this in Splash Screen) ───────────────────
  Future<void> checkLoginStatus() async {
    developer.log('Checking login status...', name: 'AuthController');
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    // Give some time for splash screen to render
    await Future.delayed(const Duration(seconds: 2));

    if (token != null && token.isNotEmpty) {
      developer.log('Token found, routing to Home', name: 'AuthController');
      // Token exists, route to Home
      // Get.offAllNamed('/home');
    } else {
      developer.log('No token found, routing to Login', name: 'AuthController');
      // No token, route to Login
      // Get.offAllNamed('/login');
    }
  }
}

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:get/get.dart';
import 'package:subcare/controller/auth_controller.dart';
import 'package:subcare/core/app_strings.dart';
import 'package:subcare/core/app_theme.dart';
import 'package:subcare/views/home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with TickerProviderStateMixin {
  late final AuthController _c;

  // ── Animation Controllers ────────────────────────────────────
  late final AnimationController _orbCtrl; // background orb drift
  late final AnimationController _entryCtrl; // initial screen entry
  late final AnimationController _modeCtrl; // login ↔ register morph
  late final AnimationController _shimmerCtrl; // button shimmer

  // ── Entry animations ─────────────────────────────────────────
  late final Animation<double> _entryOpacity;
  late final Animation<Offset> _entrySlide;

  // ── Mode switch animations ───────────────────────────────────
  late final Animation<double> _fieldsFade;
  late final Animation<Offset> _fieldsSlide;

  // ── Orb positions ────────────────────────────────────────────
  late final Animation<double> _orb1X;
  late final Animation<double> _orb1Y;
  late final Animation<double> _orb2X;
  late final Animation<double> _orb2Y;

  // ── Shimmer ──────────────────────────────────────────────────
  late final Animation<double> _shimmerAnim;

  @override
  void initState() {
    super.initState();
    _c = Get.put(AuthController());

    // Orb drift (looping)
    _orbCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);

    _orb1X = Tween<double>(
      begin: -0.05,
      end: 0.08,
    ).animate(CurvedAnimation(parent: _orbCtrl, curve: Curves.easeInOut));
    _orb1Y = Tween<double>(
      begin: -0.05,
      end: 0.06,
    ).animate(CurvedAnimation(parent: _orbCtrl, curve: Curves.easeInOut));
    _orb2X = Tween<double>(begin: 0.06, end: -0.06).animate(
      CurvedAnimation(
        parent: _orbCtrl,
        curve: const Interval(0.2, 1.0, curve: Curves.easeInOut),
      ),
    );
    _orb2Y = Tween<double>(begin: 0.04, end: -0.07).animate(
      CurvedAnimation(
        parent: _orbCtrl,
        curve: const Interval(0.1, 1.0, curve: Curves.easeInOut),
      ),
    );

    // Screen entry
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _entryOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entryCtrl,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
      ),
    );
    _entrySlide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic));

    // Mode morph
    _modeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _fieldsFade = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _modeCtrl, curve: Curves.easeOut));
    _fieldsSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _modeCtrl, curve: Curves.easeOutCubic));
    _modeCtrl.value = 1.0;

    // Shimmer
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
    _shimmerAnim = Tween<double>(
      begin: -1.5,
      end: 2.5,
    ).animate(CurvedAnimation(parent: _shimmerCtrl, curve: Curves.linear));

    _entryCtrl.forward();
  }

  @override
  void dispose() {
    _orbCtrl.dispose();
    _entryCtrl.dispose();
    _modeCtrl.dispose();
    _shimmerCtrl.dispose();
    super.dispose();
  }

  Future<void> _switchMode(AuthMode mode) async {
    await _modeCtrl.reverse();
    _c.onModeSwitch(mode);
    await _modeCtrl.forward();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppTheme.bgDeep,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // ── Animated background ───────────────────────────────
          _buildBackground(size),

          // ── Scrollable content ────────────────────────────────
          SafeArea(
            child: AnimatedBuilder(
              animation: _entryCtrl,
              builder: (context, child) => FadeTransition(
                opacity: _entryOpacity,
                child: SlideTransition(position: _entrySlide, child: child),
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 36),
                    _buildLogoSection(),
                    const SizedBox(height: 32),
                    _buildCard(),
                    // const SizedBox(height: 24),
                    // _buildSocialSection(),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════
  //  BACKGROUND  –  animated gradient orbs
  // ══════════════════════════════════════════════════════════════
  Widget _buildBackground(Size size) {
    return AnimatedBuilder(
      animation: _orbCtrl,
      builder: (context, _) => SizedBox(
        width: size.width,
        height: size.height,
        child: CustomPaint(
          painter: _BackgroundPainter(
            orb1X: _orb1X.value,
            orb1Y: _orb1Y.value,
            orb2X: _orb2X.value,
            orb2Y: _orb2Y.value,
          ),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════
  //  LOGO SECTION
  // ══════════════════════════════════════════════════════════════
  Widget _buildLogoSection() {
    return Column(
      children: [
        // Logo mark
        Image.asset(AppStrings.appLogo, width: 150, height: 150),

        // const SizedBox(height: 4),

        // Text(
        //   'Subscription management, simplified.',
        //   style: AppTheme.bodyMedium.copyWith(fontSize: 12.5),
        // ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════════
  //  MAIN CARD
  // ══════════════════════════════════════════════════════════════
  Widget _buildCard() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: AppTheme.cardGradient,
        border: Border.all(color: AppTheme.border, width: 1),
        boxShadow: AppTheme.cardShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Tab switcher pill
                _buildTabSwitcher(),

                const SizedBox(height: 28),

                // Heading
                _buildHeading(),

                const SizedBox(height: 24),

                // Fields
                _buildFields(),

                const SizedBox(height: 24),

                // Submit button
                _buildSubmitButton(),

                // Forgot password (login only)
                if (_c.isLogin) ...[
                  const SizedBox(height: 16),
                  _buildForgotPassword(),
                ],

                // Terms (register only)
                if (_c.isRegister) ...[
                  const SizedBox(height: 16),
                  _buildTermsRow(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════
  //  TAB SWITCHER  –  sliding pill
  // ══════════════════════════════════════════════════════════════
  Widget _buildTabSwitcher() {
    return Obx(() {
      final isLogin = _c.isLogin;
      return Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppTheme.bgDeep,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.border),
        ),
        child: Stack(
          children: [
            // Sliding indicator
            AnimatedAlign(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeInOutCubic,
              alignment: isLogin ? Alignment.centerLeft : Alignment.centerRight,
              child: FractionallySizedBox(
                widthFactor: 0.5,
                child: Container(
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    gradient: AppTheme.brandGradient,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.blue.withOpacity(0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Labels row
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _switchMode(AuthMode.login),
                    behavior: HitTestBehavior.opaque,
                    child: Center(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isLogin ? Colors.white : AppTheme.textHint,
                        ),
                        child: const Text('Sign In'),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _switchMode(AuthMode.register),
                    behavior: HitTestBehavior.opaque,
                    child: Center(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: !isLogin ? Colors.white : AppTheme.textHint,
                        ),
                        child: const Text('Create Account'),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  // ══════════════════════════════════════════════════════════════
  //  HEADING
  // ══════════════════════════════════════════════════════════════
  Widget _buildHeading() {
    return Obx(
      () => AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.15),
              end: Offset.zero,
            ).animate(anim),
            child: child,
          ),
        ),
        child: Column(
          key: ValueKey(_c.mode.value),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _c.isLogin ? 'Welcome back 👋' : 'Create account',
              style: AppTheme.headingLarge,
            ),
            const SizedBox(height: 4),
            Text(
              _c.isLogin
                  ? 'Sign in to manage your subscriptions'
                  : 'Join Subcare and take control of your subs',
              style: AppTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════
  //  FORM FIELDS
  // ══════════════════════════════════════════════════════════════
  Widget _buildFields() {
    return AnimatedBuilder(
      animation: _modeCtrl,
      builder: (context, child) => FadeTransition(
        opacity: _fieldsFade,
        child: SlideTransition(position: _fieldsSlide, child: child),
      ),
      child: Obx(
        () => Column(
          children: [
            // Name field (register only) with animated reveal
            AnimatedSize(
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeInOutCubic,
              child: _c.isRegister
                  ? Column(
                      children: [
                        _buildField(
                          controller: _c.nameCtrl,
                          focusNode: _c.nameFocus,
                          isFocused: _c.isNameFocused,
                          hint: 'Full name',
                          icon: Icons.person_outline_rounded,
                          error: _c.nameError,
                          textInputAction: TextInputAction.next,
                          onSubmitted: (_) => _c.emailFocus.requestFocus(),
                        ),
                        const SizedBox(height: 14),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),

            // Email
            _buildField(
              controller: _c.emailCtrl,
              focusNode: _c.emailFocus,
              isFocused: _c.isEmailFocused,
              hint: 'Email address',
              icon: Icons.mail_outline_rounded,
              error: _c.emailError,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              onSubmitted: (_) => _c.isRegister
                  ? _c.phoneFocus.requestFocus()
                  : _c.passwordFocus.requestFocus(),
            ),

            // Phone (register only)
            AnimatedSize(
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeInOutCubic,
              child: _c.isRegister
                  ? Column(
                      children: [
                        const SizedBox(height: 14),
                        _buildField(
                          controller: _c.phoneCtrl,
                          focusNode: _c.phoneFocus,
                          isFocused: _c.isPhoneFocused,
                          hint: 'Phone number',
                          icon: Icons.phone_outlined,
                          error: _c.phoneError,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          onSubmitted: (_) => _c.passwordFocus.requestFocus(),
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),

            const SizedBox(height: 14),

            _buildField(
              controller: _c.passwordCtrl,
              focusNode: _c.passwordFocus,
              isFocused: _c.isPasswordFocused,
              hint: 'Password',
              icon: Icons.lock_outline_rounded,
              error: _c.passwordError,
              isPassword: true,
              isVisible: _c.isPasswordVisible,
              onToggleVisibility: _c.togglePasswordVisibility,
              textInputAction: _c.isRegister
                  ? TextInputAction.next
                  : TextInputAction.done,
              onSubmitted: (_) =>
                  _c.isRegister ? _c.confirmFocus.requestFocus() : _c.login(),
            ),

            // Confirm password (register only)
            AnimatedSize(
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeInOutCubic,
              child: _c.isRegister
                  ? Column(
                      children: [
                        const SizedBox(height: 14),
                        _buildField(
                          controller: _c.confirmCtrl,
                          focusNode: _c.confirmFocus,
                          isFocused: _c.isConfirmFocused,
                          hint: 'Confirm password',
                          icon: Icons.lock_outline_rounded,
                          error: _c.confirmError,
                          isPassword: true,
                          isVisible: _c.isConfirmVisible,
                          onToggleVisibility: _c.toggleConfirmVisibility,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _c.register(),
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  // ── Single field with animated gradient border ────────────────
  Widget _buildField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required RxBool isFocused,
    required String hint,
    required IconData icon,
    required RxString error,
    bool isPassword = false,
    RxBool? isVisible,
    VoidCallback? onToggleVisibility,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    ValueChanged<String>? onSubmitted,
  }) {
    return Obx(() {
      final focused = isFocused.value;
      final hasError = error.value.isNotEmpty;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: AppTheme.bgCardLight,
              border: Border.all(
                color: hasError
                    ? AppTheme.error.withOpacity(0.7)
                    : focused
                    ? AppTheme.blue.withOpacity(0.6)
                    : AppTheme.border,
                width: focused || hasError ? 1.5 : 1,
              ),
              boxShadow: focused && !hasError
                  ? [
                      BoxShadow(
                        color: AppTheme.blue.withOpacity(0.12),
                        blurRadius: 16,
                        spreadRadius: 0,
                      ),
                    ]
                  : [],
            ),
            child: Row(
              children: [
                // Icon with gradient on focus
                Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      icon,
                      size: 20,
                      color: hasError
                          ? AppTheme.error
                          : focused
                          ? AppTheme.blue
                          : AppTheme.textHint,
                    ),
                  ),
                ),

                // Text input
                Expanded(
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    obscureText: isPassword && !(isVisible?.value ?? false),
                    keyboardType: keyboardType,
                    textInputAction: textInputAction,
                    onSubmitted: onSubmitted,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w400,
                    ),
                    cursorColor: AppTheme.blue,
                    cursorWidth: 1.5,
                    decoration: InputDecoration(
                      hintText: hint,
                      hintStyle: const TextStyle(
                        color: AppTheme.textHint,
                        fontSize: 14,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 16,
                      ),
                    ),
                  ),
                ),

                // Password toggle
                if (isPassword && onToggleVisibility != null)
                  GestureDetector(
                    onTap: onToggleVisibility,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Icon(
                        (isVisible?.value ?? false)
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                        color: AppTheme.textHint,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Error message
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: hasError
                ? Padding(
                    padding: const EdgeInsets.only(top: 6, left: 4),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: AppTheme.error,
                          size: 13,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          error.value,
                          style: const TextStyle(
                            color: AppTheme.error,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      );
    });
  }

  // ══════════════════════════════════════════════════════════════
  //  SUBMIT BUTTON  –  gradient with shimmer sweep
  // ══════════════════════════════════════════════════════════════
  Widget _buildSubmitButton() {
    return Obx(() {
      final loading = _c.isLoading.value;
      final isLogin = _c.isLogin;

      return GestureDetector(
        onTap: loading ? null : (isLogin ? _c.login : _c.register),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 54,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: loading
                ? const LinearGradient(
                    colors: [Color(0xFF1A3A6A), Color(0xFF0D4A3A)],
                  )
                : AppTheme.buttonGradient,
            boxShadow: loading ? [] : AppTheme.buttonShadow,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              children: [
                // Shimmer sweep
                if (!loading)
                  AnimatedBuilder(
                    animation: _shimmerAnim,
                    builder: (context, _) => Positioned.fill(
                      child: CustomPaint(
                        painter: _ShimmerPainter(position: _shimmerAnim.value),
                      ),
                    ),
                  ),

                // Label / loader
                Center(
                  child: loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isLogin ? 'Sign In' : 'Create Account',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  // ══════════════════════════════════════════════════════════════
  //  FORGOT PASSWORD
  // ══════════════════════════════════════════════════════════════
  Widget _buildForgotPassword() {
    return Center(
      child: GestureDetector(
        onTap: _c.forgotPassword,
        child: RichText(
          text: TextSpan(
            text: 'Forgot your password? ',
            style: AppTheme.bodyMedium.copyWith(fontSize: 13),
            children: const [
              TextSpan(
                text: 'Reset it',
                style: TextStyle(
                  color: AppTheme.blue,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════
  //  TERMS ROW
  // ══════════════════════════════════════════════════════════════
  Widget _buildTermsRow() {
    return Obx(
      () => GestureDetector(
        onTap: () => _c.acceptTerms.value = !_c.acceptTerms.value,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Custom checkbox
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                gradient: _c.acceptTerms.value ? AppTheme.brandGradient : null,
                color: _c.acceptTerms.value ? null : AppTheme.bgCardLight,
                border: Border.all(
                  color: _c.acceptTerms.value
                      ? Colors.transparent
                      : AppTheme.border,
                  width: 1.5,
                ),
              ),
              child: _c.acceptTerms.value
                  ? const Icon(
                      Icons.check_rounded,
                      size: 13,
                      color: Colors.white,
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: RichText(
                text: TextSpan(
                  text: 'I agree to the ',
                  style: AppTheme.bodyMedium.copyWith(fontSize: 12.5),
                  children: [
                    TextSpan(
                      text: 'Terms of Service',
                      style: const TextStyle(
                        color: AppTheme.blue,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          // TODO: open terms
                        },
                    ),
                    const TextSpan(text: ' and '),
                    TextSpan(
                      text: 'Privacy Policy',
                      style: const TextStyle(
                        color: AppTheme.blue,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          // TODO: open privacy
                        },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════
  //  SOCIAL AUTH SECTION
  // ══════════════════════════════════════════════════════════════
  Widget _buildSocialSection() {
    return Column(
      children: [
        // Divider
        Row(
          children: [
            Expanded(
              child: Container(
                height: 1,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.transparent, AppTheme.border],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text(
                'or continue with',
                style: AppTheme.caption.copyWith(fontSize: 12),
              ),
            ),
            Expanded(
              child: Container(
                height: 1,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.border, Colors.transparent],
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Google & Apple buttons
        Row(
          children: [
            Expanded(
              child: _buildSocialButton(
                label: 'Google',
                icon: _googleIcon(),
                isLoading: _c.isGoogleLoading,
                onTap: _c.signInWithGoogle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSocialButton(
                label: 'Apple',
                icon: const Icon(
                  Icons.apple_rounded,
                  color: Colors.white,
                  size: 22,
                ),
                isLoading: _c.isAppleLoading,
                onTap: _c.signInWithApple,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSocialButton({
    required String label,
    required Widget icon,
    required RxBool isLoading,
    required VoidCallback onTap,
  }) {
    return Obx(
      () => GestureDetector(
        onTap: isLoading.value ? null : onTap,
        child: Container(
          height: 50,
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppTheme.border),
          ),
          child: Center(
            child: isLoading.value
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(AppTheme.blue),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(width: 22, height: 22, child: icon),
                      const SizedBox(width: 8),
                      Text(
                        label,
                        style: AppTheme.labelMedium.copyWith(
                          color: AppTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _googleIcon() {
    return CustomPaint(painter: _GoogleIconPainter());
  }
}

// ══════════════════════════════════════════════════════════════
//  BACKGROUND PAINTER  –  gradient orbs
// ══════════════════════════════════════════════════════════════
class _BackgroundPainter extends CustomPainter {
  final double orb1X, orb1Y, orb2X, orb2Y;
  const _BackgroundPainter({
    required this.orb1X,
    required this.orb1Y,
    required this.orb2X,
    required this.orb2Y,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Base fill
    canvas.drawRect(Offset.zero & size, Paint()..color = AppTheme.bgDeep);

    // Orb 1  – blue, top-right
    final c1 = Offset(
      size.width * (0.75 + orb1X),
      size.height * (0.18 + orb1Y),
    );
    canvas.drawCircle(
      c1,
      size.width * 0.55,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppTheme.blue.withOpacity(0.18),
            AppTheme.blue.withOpacity(0.0),
          ],
        ).createShader(Rect.fromCircle(center: c1, radius: size.width * 0.55)),
    );

    // Orb 2  – teal, bottom-left
    final c2 = Offset(
      size.width * (0.20 + orb2X),
      size.height * (0.72 + orb2Y),
    );
    canvas.drawCircle(
      c2,
      size.width * 0.50,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppTheme.teal.withOpacity(0.14),
            AppTheme.teal.withOpacity(0.0),
          ],
        ).createShader(Rect.fromCircle(center: c2, radius: size.width * 0.50)),
    );
  }

  @override
  bool shouldRepaint(_BackgroundPainter old) =>
      old.orb1X != orb1X ||
      old.orb1Y != orb1Y ||
      old.orb2X != orb2X ||
      old.orb2Y != orb2Y;
}

// ══════════════════════════════════════════════════════════════
//  SHIMMER PAINTER  –  button shine sweep
// ══════════════════════════════════════════════════════════════
class _ShimmerPainter extends CustomPainter {
  final double position;
  const _ShimmerPainter({required this.position});

  @override
  void paint(Canvas canvas, Size size) {
    final shimmerWidth = size.width * 0.35;
    final left = position * size.width - shimmerWidth / 2;

    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          Colors.white.withOpacity(0.12),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTWH(left, 0, shimmerWidth, size.height));

    canvas.drawRect(Rect.fromLTWH(left, 0, shimmerWidth, size.height), paint);
  }

  @override
  bool shouldRepaint(_ShimmerPainter old) => old.position != position;
}

// ══════════════════════════════════════════════════════════════
//  GOOGLE ICON PAINTER (no external SVG dependency)
// ══════════════════════════════════════════════════════════════
class _GoogleIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;

    // Simplified colorful G icon using arcs
    const sweeps = [
      [0.0, math.pi * 0.5, Color(0xFF4285F4)], // blue
      [math.pi * 0.5, math.pi * 0.5, Color(0xFF34A853)], // green
      [math.pi, math.pi * 0.5, Color(0xFFFBBC05)], // yellow
      [math.pi * 1.5, math.pi * 0.5, Color(0xFFEA4335)], // red
    ];

    for (final s in sweeps) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        s[0] as double,
        s[1] as double,
        false,
        Paint()
          ..color = s[2] as Color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }

    // White inner mask
    canvas.drawCircle(c, r * 0.6, Paint()..color = Colors.transparent);
  }

  @override
  bool shouldRepaint(_GoogleIconPainter _) => false;
}

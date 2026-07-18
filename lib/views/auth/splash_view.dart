import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subcare/core/app_strings.dart';
import 'package:subcare/views/auth/auth_screen.dart';
import 'package:subcare/views/home_screen.dart';
import 'package:subcare/views/payment/payment_screen.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SubcareSplashScreenState();
}

class _SubcareSplashScreenState extends State<SplashView>
    with TickerProviderStateMixin {
  // ── Controllers ──────────────────────────────────────
  late final AnimationController _glowPulse;
  late final AnimationController _logoEntry;
  late final AnimationController _textEntry;
  late final AnimationController _taglineEntry;
  late final AnimationController _loaderEntry;
  late final AnimationController _ringRotate;
  late final AnimationController _exitCtrl;

  // ── Logo animations ──────────────────────────────────
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<Offset> _logoSlide;

  // ── Text animations ──────────────────────────────────
  late final Animation<double> _textOpacity;
  late final Animation<Offset> _textSlide;

  // ── Tagline animations ────────────────────────────────
  late final Animation<double> _taglineOpacity;
  late final Animation<Offset> _taglineSlide;

  // ── Loader ────────────────────────────────────────────
  late final Animation<double> _loaderOpacity;
  late final Animation<double> _ringAngle;

  // ── Glow pulse ────────────────────────────────────────
  late final Animation<double> _glowRadius;
  late final Animation<double> _glowOpacity;

  // ── Exit ─────────────────────────────────────────────
  late final Animation<double> _exitOpacity;

  @override
  void initState() {
    super.initState();
    _buildAnimations();
    _startSequence();
  }

  void _buildAnimations() {
    // Glow pulse (looping)
    _glowPulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _glowRadius = Tween<double>(
      begin: 120,
      end: 200,
    ).animate(CurvedAnimation(parent: _glowPulse, curve: Curves.easeInOut));
    _glowOpacity = Tween<double>(
      begin: 0.18,
      end: 0.38,
    ).animate(CurvedAnimation(parent: _glowPulse, curve: Curves.easeInOut));

    // Logo entry
    _logoEntry = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _logoScale = Tween<double>(
      begin: 0.55,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _logoEntry, curve: Curves.easeOutBack));
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoEntry,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );
    _logoSlide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _logoEntry, curve: Curves.easeOutCubic));

    // Text entry
    _textEntry = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _textOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _textEntry, curve: Curves.easeOut));
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _textEntry, curve: Curves.easeOutCubic));

    // Tagline entry
    _taglineEntry = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _taglineOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _taglineEntry, curve: Curves.easeOut));
    _taglineSlide = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _taglineEntry, curve: Curves.easeOutCubic),
        );

    // Loader entry
    _loaderEntry = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _loaderOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _loaderEntry, curve: Curves.easeOut));

    // Ring rotation (looping)
    _ringRotate = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
    _ringAngle = Tween<double>(
      begin: 0,
      end: 2 * math.pi,
    ).animate(CurvedAnimation(parent: _ringRotate, curve: Curves.linear));

    // Exit fade-out
    _exitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _exitOpacity = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _exitCtrl, curve: Curves.easeInCubic));
  }

  Future<void> _startSequence() async {
    // 1 – logo pops in
    await Future.delayed(const Duration(milliseconds: 200));
    _logoEntry.forward();

    // 2 – brand name
    await Future.delayed(const Duration(milliseconds: 550));
    _textEntry.forward();

    // 3 – tagline
    await Future.delayed(const Duration(milliseconds: 300));
    _taglineEntry.forward();

    // 4 – loader indicator
    await Future.delayed(const Duration(milliseconds: 400));
    _loaderEntry.forward();

    // 5 – hold then exit
    await Future.delayed(const Duration(milliseconds: 1800));
    _glowPulse.stop();
    _ringRotate.stop();
    await _exitCtrl.forward();

    _onSplashComplete();
  }

  Future<void> _onSplashComplete() async {
    Get.to(() => PaymentTestScreen());
    // final prefs = await SharedPreferences.getInstance();
    // final token = prefs.getString('auth_token');

    // if (token != null && token.isNotEmpty) {
    //   Get.offAll(() => HomeScreen());
    // } else {
    //   Get.offAll(() => const AuthScreen());
    // }
  }

  @override
  void dispose() {
    _glowPulse.dispose();
    _logoEntry.dispose();
    _textEntry.dispose();
    _taglineEntry.dispose();
    _loaderEntry.dispose();
    _ringRotate.dispose();
    _exitCtrl.dispose();
    super.dispose();
  }

  // ── Brand colours ─────────────────────────────────────
  static const Color _blue = Color(0xFF1A7FE8);
  static const Color _teal = Color(0xFF2ECFB8);
  static const Color _darkBg = Color(0xFF050810);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: _darkBg,
      body: AnimatedBuilder(
        animation: _exitOpacity,
        builder: (context, child) =>
            Opacity(opacity: _exitOpacity.value, child: child),
        child: Stack(
          children: [
            // ── Radial background gradient ──────────────
            _buildBackground(size),

            // ── Ambient glow behind logo ────────────────
            _buildGlow(size),

            // ── Particle dots (decorative) ──────────────
            ..._buildParticles(size),

            // ── Main content ────────────────────────────
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo
                  _buildLogo(),

                  const SizedBox(height: 32),

                  // Brand name
                  // _buildBrandName(),

                  // const SizedBox(height: 10),

                  // Tagline
                  _buildTagline(),
                ],
              ),
            ),

            // ── Loader at bottom ─────────────────────────
            _buildLoader(size),

            // ── Version badge ────────────────────────────
            _buildVersionBadge(),
          ],
        ),
      ),
    );
  }

  // ── Background ─────────────────────────────────────────
  Widget _buildBackground(Size size) {
    return Container(
      width: size.width,
      height: size.height,
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.2),
          radius: 1.4,
          colors: [Color(0xFF0D1B3E), Color(0xFF050810), Color(0xFF000000)],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
    );
  }

  // ── Ambient glow ───────────────────────────────────────
  Widget _buildGlow(Size size) {
    return AnimatedBuilder(
      animation: _glowPulse,
      builder: (context, _) => Center(
        child: Transform.translate(
          offset: const Offset(0, -40),
          child: Container(
            width: _glowRadius.value * 2,
            height: _glowRadius.value * 2,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  _blue.withOpacity(_glowOpacity.value),
                  _teal.withOpacity(_glowOpacity.value * 0.4),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Decorative particles ───────────────────────────────
  List<Widget> _buildParticles(Size size) {
    final particles = [
      _Particle(x: 0.12, y: 0.18, r: 2.5, opacity: 0.25, color: _blue),
      _Particle(x: 0.85, y: 0.14, r: 1.8, opacity: 0.20, color: _teal),
      _Particle(x: 0.08, y: 0.72, r: 3.0, opacity: 0.18, color: _teal),
      _Particle(x: 0.90, y: 0.65, r: 2.2, opacity: 0.22, color: _blue),
      _Particle(x: 0.55, y: 0.08, r: 1.5, opacity: 0.15, color: _blue),
      _Particle(x: 0.25, y: 0.88, r: 2.0, opacity: 0.18, color: _teal),
      _Particle(x: 0.72, y: 0.92, r: 1.6, opacity: 0.14, color: _blue),
    ];

    return particles
        .map(
          (p) => Positioned(
            left: p.x * size.width,
            top: p.y * size.height,
            child: Container(
              width: p.r * 2,
              height: p.r * 2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: p.color.withOpacity(p.opacity),
              ),
            ),
          ),
        )
        .toList();
  }

  // ── Logo ───────────────────────────────────────────────
  Widget _buildLogo() {
    return AnimatedBuilder(
      animation: _logoEntry,
      builder: (context, child) => FadeTransition(
        opacity: _logoOpacity,
        child: SlideTransition(
          position: _logoSlide,
          child: ScaleTransition(scale: _logoScale, child: child),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer soft ring
          AnimatedBuilder(
            animation: _glowPulse,
            builder: (_, __) => Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: _blue.withOpacity(_glowOpacity.value * 0.5),
                  width: 1,
                ),
              ),
            ),
          ),

          // Logo image — swap path with your actual asset
          Container(
            width: 130,
            height: 130,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: _blue.withOpacity(0.35),
                  blurRadius: 40,
                  spreadRadius: 4,
                ),
                BoxShadow(
                  color: _teal.withOpacity(0.20),
                  blurRadius: 60,
                  spreadRadius: -4,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              // ── REPLACE with your asset ──────────────────
              child: Image.asset(AppStrings.appLogo),
            ),
          ),
        ],
      ),
    );
  }

  // ── Brand name ─────────────────────────────────────────
  Widget _buildBrandName() {
    return AnimatedBuilder(
      animation: _textEntry,
      builder: (context, child) => FadeTransition(
        opacity: _textOpacity,
        child: SlideTransition(position: _textSlide, child: child),
      ),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: 'Sub',
              style: TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: -0.5,
                shadows: [
                  Shadow(color: _blue.withOpacity(0.5), blurRadius: 12),
                ],
              ),
            ),
            TextSpan(
              text: 'care',
              style: TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.w800,
                foreground: Paint()
                  ..shader = const LinearGradient(
                    colors: [Color(0xFF1A7FE8), Color(0xFF2ECFB8)],
                  ).createShader(const Rect.fromLTWH(0, 0, 120, 50)),
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Tagline ────────────────────────────────────────────
  Widget _buildTagline() {
    return AnimatedBuilder(
      animation: _taglineEntry,
      builder: (context, child) => FadeTransition(
        opacity: _taglineOpacity,
        child: SlideTransition(position: _taglineSlide, child: child),
      ),
      child: Text(
        'Subscription management, simplified.',
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
          color: Colors.white.withOpacity(0.45),
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  // ── Animated ring loader ───────────────────────────────
  Widget _buildLoader(Size size) {
    return Positioned(
      bottom: size.height * 0.10,
      left: 0,
      right: 0,
      child: AnimatedBuilder(
        animation: Listenable.merge([_loaderEntry, _ringRotate]),
        builder: (context, _) => FadeTransition(
          opacity: _loaderOpacity,
          child: Center(
            child: SizedBox(
              width: 36,
              height: 36,
              child: CustomPaint(
                painter: _RingLoaderPainter(
                  angle: _ringAngle.value,
                  colorStart: _blue,
                  colorEnd: _teal,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Version badge ──────────────────────────────────────
  Widget _buildVersionBadge() {
    return Positioned(
      bottom: 24,
      left: 0,
      right: 0,
      child: AnimatedBuilder(
        animation: _taglineEntry,
        builder: (_, child) =>
            Opacity(opacity: _taglineOpacity.value * 0.5, child: child),
        child: Text(
          'A PrabalStudios Product',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            color: Colors.white.withOpacity(0.9),
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════
//  PLACEHOLDER LOGO (remove once real asset is added)
// ══════════════════════════════════════════════════════
class _PlaceholderLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A7FE8), Color(0xFF2ECFB8)],
        ),
      ),
      child: const Center(
        child: Text(
          'S',
          style: TextStyle(
            fontSize: 64,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════
//  RING LOADER PAINTER
// ══════════════════════════════════════════════════════
class _RingLoaderPainter extends CustomPainter {
  final double angle;
  final Color colorStart;
  final Color colorEnd;

  const _RingLoaderPainter({
    required this.angle,
    required this.colorStart,
    required this.colorEnd,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 3;

    // Track ring
    final trackPaint = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    // Gradient arc
    final rect = Rect.fromCircle(center: center, radius: radius);
    final gradient = SweepGradient(
      startAngle: 0,
      endAngle: 2 * math.pi,
      colors: [colorStart, colorEnd, Colors.transparent],
      stops: const [0.0, 0.65, 1.0],
      transform: GradientRotation(angle),
    );

    final arcPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, angle, 1.8 * math.pi, false, arcPaint);

    // Glowing dot at arc head
    final dotAngle = angle + 1.8 * math.pi;
    final dotOffset = Offset(
      center.dx + radius * math.cos(dotAngle),
      center.dy + radius * math.sin(dotAngle),
    );
    final dotPaint = Paint()
      ..color = colorEnd
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(dotOffset, 4, dotPaint);
  }

  @override
  bool shouldRepaint(_RingLoaderPainter old) => old.angle != angle;
}

// ══════════════════════════════════════════════════════
//  HELPER DATA CLASS
// ══════════════════════════════════════════════════════
class _Particle {
  final double x, y, r, opacity;
  final Color color;
  const _Particle({
    required this.x,
    required this.y,
    required this.r,
    required this.opacity,
    required this.color,
  });
}

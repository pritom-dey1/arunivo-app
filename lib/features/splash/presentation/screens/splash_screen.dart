import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/main_shell.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/screens/auth_screen.dart';
import '../../../dashboard/presentation/screens/doctor_dashboard_screen.dart';

/// Premium animated splash screen for Arunivo.
///
/// Features smooth logo entrance (fade + subtle scale + elevation),
/// brand tagline reveal, refined pulsing loader dots, and graceful
/// transition to the main navigation shell upon resource initialization.
class SplashScreen extends StatefulWidget {
  final Duration minDisplayDuration;
  final Widget? targetScreen;

  const SplashScreen({
    super.key,
    this.minDisplayDuration = const Duration(milliseconds: 3000),
    this.targetScreen,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _pulseController;

  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<Offset> _logoSlide;

  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;

  late final Animation<double> _loaderFade;

  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();

    // 1. Entrance animation controller (1100ms smooth choreographed reveal)
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    // Staggered logo animations
    _logoFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
    );

    _logoScale = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.75, curve: Curves.easeOutCubic),
      ),
    );

    _logoSlide = Tween<Offset>(begin: const Offset(0.0, 0.08), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.0, 0.75, curve: Curves.easeOutCubic),
          ),
        );

    // Staggered tagline & location animations
    _textFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.4, 0.85, curve: Curves.easeOut),
    );

    _textSlide = Tween<Offset>(begin: const Offset(0.0, 0.15), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.4, 0.85, curve: Curves.easeOutCubic),
          ),
        );

    // Loader fade animation
    _loaderFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.7, 1.0, curve: Curves.easeIn),
    );

    // 2. Refined loader dots pulsing controller
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    // 3. Kick off entrance and background initialization
    _entranceController.forward();
    _startInitialization();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Pre-cache logo image for seamless rendering
    precacheImage(const AssetImage('assets/images/arunivo_logo.png'), context);
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _startInitialization() async {
    final stopwatch = Stopwatch()..start();
    bool hasPendingOtp = false;

    try {
      // Simulate/perform essential startup checks (session check, cached prefs)
      await _initializeResources();
      final pendingOtp =
          await AuthController.instance.sessionStorage.getPendingOtpState();
      hasPendingOtp = pendingOtp != null;
    } catch (_) {
      // Initialization failures fall through gracefully to home shell
    }

    if (!hasPendingOtp) {
      final elapsed = stopwatch.elapsedMilliseconds;
      final remaining = widget.minDisplayDuration.inMilliseconds - elapsed;

      if (remaining > 0) {
        await Future.delayed(Duration(milliseconds: remaining));
      }
    }

    if (!mounted || _isNavigating) return;
    _navigateToHome();
  }

  Future<void> _initializeResources() async {
    try {
      await AuthController.instance.initialize();
    } catch (_) {
      // Offline or network error gracefully defaults to unauthenticated
    }
  }

  void _navigateToHome() {
    _isNavigating = true;
    final isAuth = AuthController.instance.isAuthenticated;
    final user = AuthController.instance.currentUser;
    final defaultDestination = isAuth
        ? (user?.isDoctor == true
            ? const DoctorDashboardScreen()
            : const MainShell())
        : const AuthScreen();
    final destination = widget.targetScreen ?? defaultDestination;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (context, animation, secondaryAnimation) => destination,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            ),
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        children: [
          // Subtle ambient radial background glow matching brand colors
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.15),
                  radius: 1.1,
                  colors: [
                    AppColors.primaryContainer.withValues(alpha: 0.35),
                    AppColors.secondaryContainer.withValues(alpha: 0.15),
                    AppColors.surface,
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),

          // Central Branded Content
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(flex: 3),

                    // Animated Logo Container
                    SlideTransition(
                      position: _logoSlide,
                      child: ScaleTransition(
                        scale: _logoScale,
                        child: FadeTransition(
                          opacity: _logoFade,
                          child: Container(
                            width: 132,
                            height: 132,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: AppSpacing.roundedXl,
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x0F2668E0),
                                  blurRadius: 28,
                                  offset: Offset(0, 10),
                                ),
                                BoxShadow(
                                  color: Color(0x08111E2F),
                                  blurRadius: 10,
                                  offset: Offset(0, 2),
                                ),
                              ],
                              border: Border.all(
                                color: AppColors.borderLight,
                                width: 1.2,
                              ),
                            ),
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: ClipRRect(
                              borderRadius: AppSpacing.roundedLg,
                              child: Image.asset(
                                'assets/images/arunivo_logo.png',
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Center(
                                    child: Icon(
                                      Icons.local_hospital_rounded,
                                      size: 54,
                                      color: AppColors.primary,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // Animated Tagline & Location
                    SlideTransition(
                      position: _textSlide,
                      child: FadeTransition(
                        opacity: _textFade,
                        child: Column(
                          children: [
                            Text(
                              'Healthcare Connected',
                              style: AppTypography.headlineSmall.copyWith(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.secondaryContainer,
                                borderRadius: AppSpacing.roundedFull,
                                border: Border.all(
                                  color: AppColors.secondary.withValues(
                                    alpha: 0.25,
                                  ),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.location_on_rounded,
                                    size: 13,
                                    color: AppColors.secondaryDark,
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Text(
                                    'Bangladesh',
                                    style: AppTypography.labelSmall.copyWith(
                                      color: AppColors.onSecondaryContainer,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const Spacer(flex: 3),

                    // Refined Animated Loading Indicator
                    FadeTransition(
                      opacity: _loaderFade,
                      child: _AnimatedPulseDots(controller: _pulseController),
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Version & Verification Label
                    FadeTransition(
                      opacity: _loaderFade,
                      child: Text(
                        'Version 1.0.0 (Early MVP)',
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.textMuted,
                          fontSize: 10,
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Refined triple-dot animated loader that pulses with wave dynamics
class _AnimatedPulseDots extends StatelessWidget {
  final AnimationController controller;

  const _AnimatedPulseDots({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildDot(0, AppColors.primary),
            const SizedBox(width: AppSpacing.sm),
            _buildDot(0.2, AppColors.secondary),
            const SizedBox(width: AppSpacing.sm),
            _buildDot(0.4, AppColors.navy),
          ],
        );
      },
    );
  }

  Widget _buildDot(double delayOffset, Color color) {
    final progress = (controller.value - delayOffset) % 1.0;
    // Sine wave wave curve
    final scale = 0.6 + 0.5 * (1.0 - (progress - 0.5).abs() * 2.0);
    final opacity = (0.35 + 0.65 * (1.0 - (progress - 0.5).abs() * 2.0)).clamp(
      0.2,
      1.0,
    );

    return Opacity(
      opacity: opacity,
      child: Transform.scale(
        scale: scale,
        child: Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ),
    );
  }
}

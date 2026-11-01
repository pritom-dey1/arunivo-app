import 'dart:async';
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/main_shell.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../domain/models/auth_user.dart';
import '../../../dashboard/presentation/screens/doctor_dashboard_screen.dart';
import '../controllers/auth_controller.dart';

/// Premium 6-digit OTP verification screen for Arunivo.
///
/// Features:
/// - Matching frosted glassmorphism & dark futuristic healthcare aesthetics.
/// - 6 individual PIN digit fields with automatic advance, backspace, and paste support.
/// - Masked email display and safe email-correction navigation.
/// - Server-driven resend countdown timer.
/// - Clear inline error messages and rate-limit handling.
/// - Role-aware routing for patients vs. doctors awaiting professional verification.
class OtpVerificationScreen extends StatefulWidget {
  final String userId;
  final String maskedEmail;
  final int initialCooldownSeconds;
  final bool emailDeliveryFailed;

  const OtpVerificationScreen({
    super.key,
    required this.userId,
    required this.maskedEmail,
    this.initialCooldownSeconds = 60,
    this.emailDeliveryFailed = false,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  late int _cooldownSeconds;
  Timer? _countdownTimer;

  bool _isSubmitting = false;
  bool _isResending = false;
  String? _errorMessage;
  String? _successNotice;

  @override
  void initState() {
    super.initState();
    _cooldownSeconds = widget.initialCooldownSeconds;
    _startCooldownTimer();

    // Auto-focus first digit field after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNodes[0].requestFocus();
      }
    });
  }

  void _startCooldownTimer() {
    _countdownTimer?.cancel();
    if (_cooldownSeconds <= 0) return;

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_cooldownSeconds > 0) {
        setState(() => _cooldownSeconds--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _currentOtp => _controllers.map((c) => c.text).join();

  void _onDigitChanged(int index, String value) {
    if (value.length > 1) {
      // Handles pasting the full 6-digit code
      final digits = value.replaceAll(RegExp(r'\D'), '');
      if (digits.length >= 6) {
        for (int i = 0; i < 6; i++) {
          _controllers[i].text = digits[i];
        }
        _focusNodes[5].requestFocus();
        _handleVerify();
        return;
      }
    }

    if (value.isNotEmpty) {
      _controllers[index].text = value.substring(value.length - 1);
      if (index < 5) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
        if (_currentOtp.length == 6) {
          _handleVerify();
        }
      }
    }
  }

  Future<void> _handleVerify() async {
    final code = _currentOtp;
    if (code.length != 6) {
      setState(() => _errorMessage = 'Please enter all 6 digits of the verification code.');
      return;
    }

    if (_isSubmitting) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await AuthController.instance.verifyOtp(code);
      if (!mounted) return;

      final user = AuthController.instance.currentUser;
      _onVerificationSuccess(user);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isSubmitting = false;
      });
    }
  }

  void _onVerificationSuccess(AuthUser? user) {
    if (user != null && user.isDoctor) {
      // Doctor account: notify about pending administrative verification
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: const RoundedRectangleBorder(borderRadius: AppSpacing.roundedLg),
          title: Row(
            children: [
              const Icon(Icons.verified_user_rounded, color: AppColors.secondary),
              const SizedBox(width: AppSpacing.sm),
              const Text('Email Verified!'),
            ],
          ),
          content: Text(
            'Welcome, Dr. ${user.fullName}.\n\n'
            'Your email is verified. Arunivo requires BMDC registration review '
            'before approved clinical doctor privileges are activated.\n\n'
            'You may explore the platform while your profile is under review.',
            style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
          ),
          actions: [
            AppButton(
              label: 'Enter Arunivo',
              onPressed: () {
                Navigator.of(ctx).pop();
                _navigateToHome();
              },
            ),
          ],
        ),
      );
    } else {
      _navigateToHome();
    }
  }

  void _navigateToHome() {
    final user = AuthController.instance.currentUser;
    final destination =
        user?.isDoctor == true ? const DoctorDashboardScreen() : const MainShell();

    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (context, animation, secondaryAnimation) => destination,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
            child: child,
          );
        },
      ),
      (route) => false,
    );
  }

  Future<void> _handleResend() async {
    if (_cooldownSeconds > 0 || _isResending) return;

    setState(() {
      _isResending = true;
      _errorMessage = null;
      _successNotice = null;
    });

    try {
      final result = await AuthController.instance.resendOtp();
      if (!mounted) return;

      setState(() {
        _isResending = false;
        _cooldownSeconds = result.resendCooldownSeconds;
        _successNotice = result.message;
        for (final c in _controllers) {
          c.clear();
        }
      });
      _startCooldownTimer();
      _focusNodes[0].requestFocus();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isResending = false;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF020B1E),
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // Background artwork
          Positioned(
            top: -60,
            bottom: -60,
            left: 0,
            right: 0,
            child: Image.asset(
              'assets/images/auth_bg.jpg',
              fit: BoxFit.cover,
              alignment: const Alignment(0.0, -0.6),
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF0D2554), Color(0xFF020B1E)],
                    ),
                  ),
                );
              },
            ),
          ),

          // Ambient dark vignette
          Positioned.fill(
            child: Container(
              color: Colors.black.withValues(alpha: 0.55),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxWidth: 480),
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0A192F).withValues(alpha: 0.82),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.16),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.4),
                            blurRadius: 30,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Header with Back arrow
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                                    color: Colors.white70, size: 20),
                                onPressed: () {
                                  AuthController.instance.clearPendingVerification();
                                  Navigator.of(context).pop();
                                },
                                tooltip: 'Back to Sign In / Sign Up',
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.md, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.secondary.withValues(alpha: 0.15),
                                  borderRadius: AppSpacing.roundedSm,
                                  border: Border.all(
                                    color: AppColors.secondary.withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Text(
                                  'STEP 2 OF 2',
                                  style: AppTypography.labelSmall.copyWith(
                                    color: AppColors.secondary,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),

                          // Email badge icon
                          Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.secondary.withValues(alpha: 0.25),
                                  AppColors.primary.withValues(alpha: 0.35),
                                ],
                              ),
                              border: Border.all(
                                color: AppColors.secondary.withValues(alpha: 0.4),
                                width: 1.5,
                              ),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.mark_email_read_rounded,
                                color: AppColors.secondary,
                                size: 34,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),

                          Text(
                            'Verify Your Email',
                            style: AppTypography.headlineMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.xs),

                          Text(
                            'We sent a 6-digit code to',
                            style: AppTypography.bodySmall.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.maskedEmail,
                            style: AppTypography.bodyMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          if (widget.emailDeliveryFailed) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.sm),
                              decoration: BoxDecoration(
                                color: Colors.amber.withValues(alpha: 0.15),
                                borderRadius: AppSpacing.roundedSm,
                                border: Border.all(
                                  color: Colors.amber.withValues(alpha: 0.4),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.info_outline_rounded,
                                      color: Colors.amber, size: 18),
                                  const SizedBox(width: AppSpacing.xs),
                                  Expanded(
                                    child: Text(
                                      'SMTP delivery pending configuration in Supabase dashboard.',
                                      style: AppTypography.bodySmall.copyWith(
                                        color: Colors.amberAccent,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: AppSpacing.lg),

                          // 6-digit PIN entry fields
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(6, (index) {
                              return SizedBox(
                                width: (size.width < 400) ? 42 : 50,
                                height: 56,
                                child: KeyboardListener(
                                  focusNode: FocusNode(),
                                  onKeyEvent: (event) {
                                    if (event is KeyDownEvent &&
                                        event.logicalKey == LogicalKeyboardKey.backspace &&
                                        _controllers[index].text.isEmpty &&
                                        index > 0) {
                                      _focusNodes[index - 1].requestFocus();
                                    }
                                  },
                                  child: TextFormField(
                                    key: Key('otp_digit_field_$index'),
                                    controller: _controllers[index],
                                    focusNode: _focusNodes[index],
                                    textAlign: TextAlign.center,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      LengthLimitingTextInputFormatter(6),
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    style: AppTypography.titleLarge.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    decoration: InputDecoration(
                                      counterText: '',
                                      contentPadding: EdgeInsets.zero,
                                      filled: true,
                                      fillColor: Colors.white.withValues(alpha: 0.08),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color: Colors.white.withValues(alpha: 0.18),
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(
                                          color: AppColors.secondary,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                    onChanged: (val) => _onDigitChanged(index, val),
                                  ),
                                ),
                              );
                            }),
                          ),

                          // Error notice
                          if (_errorMessage != null) ...[
                            const SizedBox(height: AppSpacing.md),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                              decoration: BoxDecoration(
                                color: AppColors.error.withValues(alpha: 0.15),
                                borderRadius: AppSpacing.roundedSm,
                                border: Border.all(
                                  color: AppColors.error.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.error_outline_rounded,
                                      color: AppColors.error, size: 18),
                                  const SizedBox(width: AppSpacing.xs),
                                  Expanded(
                                    child: Text(
                                      _errorMessage!,
                                      style: AppTypography.bodySmall.copyWith(
                                        color: AppColors.error,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          // Success notice
                          if (_successNotice != null) ...[
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              _successNotice!,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.secondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],

                          const SizedBox(height: AppSpacing.lg),

                          // Verify CTA Button
                          AppButton(
                            key: const Key('otp_verify_submit_button'),
                            label: 'Verify & Continue',
                            isLoading: _isSubmitting,
                            onPressed: _isSubmitting ? null : _handleVerify,
                          ),
                          const SizedBox(height: AppSpacing.md),

                          // Resend code countdown
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                "Didn't receive the code? ",
                                style: AppTypography.bodySmall.copyWith(
                                  color: Colors.white60,
                                ),
                              ),
                              if (_cooldownSeconds > 0)
                                Text(
                                  'Resend in ${_cooldownSeconds}s',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.secondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                )
                              else
                                GestureDetector(
                                  onTap: _isResending ? null : _handleResend,
                                  child: Text(
                                    _isResending ? 'Sending...' : 'Resend Code',
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.secondary,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline,
                                      decorationColor: AppColors.secondary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../data/auth_session_storage.dart';
import '../../data/custom_auth_service.dart';
import '../../domain/models/auth_user.dart';
import '../controllers/auth_controller.dart';

/// Modal bottom sheet for email verification OTP:
/// Displays a modern, clean bottom sheet matching ForgotPasswordSheet
/// where the user enters the 6-digit verification code sent to their email.
class EmailVerificationSheet extends StatefulWidget {
  final String userId;
  final String maskedEmail;
  final int initialCooldownSeconds;
  final bool emailDeliveryFailed;
  final void Function(AuthUser? user)? onVerified;

  const EmailVerificationSheet({
    super.key,
    required this.userId,
    required this.maskedEmail,
    this.initialCooldownSeconds = 60,
    this.emailDeliveryFailed = false,
    this.onVerified,
  });

  static Future<bool?> show(
    BuildContext context, {
    required String userId,
    required String maskedEmail,
    int initialCooldownSeconds = 60,
    bool emailDeliveryFailed = false,
    void Function(AuthUser? user)? onVerified,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) => EmailVerificationSheet(
        userId: userId,
        maskedEmail: maskedEmail,
        initialCooldownSeconds: initialCooldownSeconds,
        emailDeliveryFailed: emailDeliveryFailed,
        onVerified: onVerified,
      ),
    );
  }

  @override
  State<EmailVerificationSheet> createState() => _EmailVerificationSheetState();
}

class _EmailVerificationSheetState extends State<EmailVerificationSheet>
    with WidgetsBindingObserver {
  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());

  bool _isSubmitting = false;
  bool _isResending = false;
  String? _errorMessage;
  String? _successNotice;

  late int _cooldownSeconds;
  late DateTime _cooldownEndsAt;
  Timer? _cooldownTimer;

  String get _enteredOtp =>
      _otpControllers.map((c) => c.text.trim()).join();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cooldownSeconds = widget.initialCooldownSeconds;
    _cooldownEndsAt =
        DateTime.now().add(Duration(seconds: widget.initialCooldownSeconds));
    _persistPendingState();
    if (_cooldownSeconds > 0) {
      _startCooldownTimer();
    }
  }

  Future<void> _persistPendingState() async {
    await AuthController.instance.sessionStorage.savePendingOtpState(
      PendingOtpState(
        flowType: 'signup_verification',
        userId: widget.userId,
        email: widget.maskedEmail,
        maskedEmail: widget.maskedEmail,
        expiresAt: DateTime.now().add(const Duration(minutes: 10)),
        cooldownEndsAt: _cooldownEndsAt,
        emailDeliveryFailed: widget.emailDeliveryFailed,
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      final remaining = _cooldownEndsAt.difference(DateTime.now()).inSeconds;
      setState(() {
        _cooldownSeconds = remaining > 0 ? remaining : 0;
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cooldownTimer?.cancel();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _startCooldownTimer() {
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final remaining = _cooldownEndsAt.difference(DateTime.now()).inSeconds;
      if (remaining > 0) {
        setState(() => _cooldownSeconds = remaining);
      } else {
        setState(() => _cooldownSeconds = 0);
        timer.cancel();
      }
    });
  }

  void _onOtpDigitChanged(int index, String value) {
    if (value.length > 1) {
      final digits = value.replaceAll(RegExp(r'\D'), '');
      if (digits.length >= 6) {
        for (int i = 0; i < 6; i++) {
          _otpControllers[i].text = digits[i];
        }
        _otpFocusNodes[5].unfocus();
        _handleVerify();
        return;
      }
    }

    if (value.isNotEmpty) {
      _otpControllers[index].text = value.substring(value.length - 1);
      if (index < 5) {
        _otpFocusNodes[index + 1].requestFocus();
      } else {
        _otpFocusNodes[index].unfocus();
        if (_enteredOtp.length == 6) {
          _handleVerify();
        }
      }
    }
  }

  Future<void> _handleVerify() async {
    final code = _enteredOtp;
    if (code.length < 6) {
      setState(() {
        _errorMessage = 'Please enter all 6 digits of the verification code.';
      });
      return;
    }

    if (_isSubmitting) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await AuthController.instance.verifyOtp(code);
      await AuthController.instance.sessionStorage.clearPendingOtpState();
      if (!mounted) return;

      final user = AuthController.instance.currentUser;
      Navigator.of(context).pop(true);
      widget.onVerified?.call(user);
    } on AuthApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    }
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

      _cooldownEndsAt =
          DateTime.now().add(Duration(seconds: result.resendCooldownSeconds));
      await _persistPendingState();
      if (!mounted) return;

      setState(() {
        _isResending = false;
        _cooldownSeconds = result.resendCooldownSeconds;
        _successNotice = result.message;
        for (final c in _otpControllers) {
          c.clear();
        }
      });
      _startCooldownTimer();
      _otpFocusNodes[0].requestFocus();
    } on AuthApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isResending = false;
        _errorMessage = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isResending = false;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  Future<void> _handleClose() async {
    await AuthController.instance.sessionStorage.clearPendingOtpState();
    if (!mounted) return;
    Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.only(
        left: AppSpacing.xl,
        right: AppSpacing.xl,
        top: AppSpacing.md,
        bottom: bottomInset + AppSpacing.xxl,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: AppSpacing.roundedFull,
                ),
              ),
            ),

            // Header Row (Icon + Title + Subtitle)
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: AppSpacing.roundedMd,
                  ),
                  child: const Icon(
                    Icons.mark_email_read_rounded,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Verify Email Address',
                        style: AppTypography.headlineSmall.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                      Text(
                        'Enter 6-digit code sent to ${widget.maskedEmail}',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _isSubmitting ? null : _handleClose,
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textSecondary,
                  ),
                  tooltip: 'Close',
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // Warning if initial email delivery had an issue
            if (widget.emailDeliveryFailed) ...[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.1),
                  borderRadius: AppSpacing.roundedMd,
                  border: Border.all(
                    color: AppColors.warning.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.warning,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Email dispatch had a brief delay. If the code does not arrive shortly, tap Resend Code below.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.warning,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Error Message Banner
            if (_errorMessage != null) ...[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.08),
                  borderRadius: AppSpacing.roundedMd,
                  border: Border.all(
                    color: AppColors.error.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: AppColors.error,
                      size: 18,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Success Notice Banner
            if (_successNotice != null) ...[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: AppSpacing.roundedMd,
                  border: Border.all(
                    color: AppColors.success.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      color: AppColors.success,
                      size: 18,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        _successNotice!,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // 6-digit OTP Input Boxes
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(6, (index) {
                return SizedBox(
                  width: 46,
                  height: 54,
                  child: KeyboardListener(
                    focusNode: FocusNode(),
                    onKeyEvent: (event) {
                      if (event is KeyDownEvent &&
                          event.logicalKey == LogicalKeyboardKey.backspace &&
                          _otpControllers[index].text.isEmpty &&
                          index > 0) {
                        _otpFocusNodes[index - 1].requestFocus();
                      }
                    },
                    child: TextFormField(
                      key: Key('verify_email_otp_digit_$index'),
                      controller: _otpControllers[index],
                      focusNode: _otpFocusNodes[index],
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      autofocus: index == 0,
                      style: AppTypography.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: InputDecoration(
                        counterText: '',
                        contentPadding: EdgeInsets.zero,
                        filled: true,
                        fillColor: AppColors.surfaceVariant,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 2,
                          ),
                        ),
                      ),
                      onChanged: (val) => _onOtpDigitChanged(index, val),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Cooldown & Resend Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _cooldownSeconds > 0
                      ? 'Resend code in ${_cooldownSeconds}s'
                      : 'Didn\'t receive the code?',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                TextButton(
                  key: const Key('verify_email_resend_button'),
                  onPressed: (_cooldownSeconds > 0 || _isResending)
                      ? null
                      : _handleResend,
                  child: Text(
                    _isResending ? 'Sending...' : 'Resend Code',
                    style: AppTypography.labelMedium.copyWith(
                      color: _cooldownSeconds > 0
                          ? AppColors.textSecondary.withValues(alpha: 0.5)
                          : AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            // Submit Button
            AppButton.primary(
              key: const Key('verify_email_submit_button'),
              label: 'Verify & Continue',
              icon: Icons.check_circle_rounded,
              isLoading: _isSubmitting,
              onPressed: _handleVerify,
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../data/auth_session_storage.dart';
import '../../data/custom_auth_service.dart';
import '../controllers/auth_controller.dart';
import 'auth_text_field.dart';

enum _ForgotPasswordStep {
  enterEmail,
  verifyOtp,
  resetPassword,
  completed,
}

/// Multi-step modal bottom sheet for email-based OTP password recovery:
/// 1. Enter registered Email Address -> Send Recovery OTP
/// 2. Enter 6-digit OTP sent to email -> Verify OTP
/// 3. Set New Password & Confirm Password -> Update password in database
/// 4. Success confirmation
class ForgotPasswordSheet extends StatefulWidget {
  final String? initialValue;
  final bool restoreVerifyOtp;
  final String? initialMaskedEmail;
  final int initialCooldownSeconds;
  final String? initialResetToken;

  const ForgotPasswordSheet({
    super.key,
    this.initialValue,
    this.restoreVerifyOtp = false,
    this.initialMaskedEmail,
    this.initialCooldownSeconds = 0,
    this.initialResetToken,
  });

  static Future<void> show(
    BuildContext context, {
    String? initialValue,
    bool restoreVerifyOtp = false,
    String? initialMaskedEmail,
    int initialCooldownSeconds = 0,
    String? initialResetToken,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) => ForgotPasswordSheet(
        initialValue: initialValue,
        restoreVerifyOtp: restoreVerifyOtp,
        initialMaskedEmail: initialMaskedEmail,
        initialCooldownSeconds: initialCooldownSeconds,
        initialResetToken: initialResetToken,
      ),
    );
  }

  @override
  State<ForgotPasswordSheet> createState() => _ForgotPasswordSheetState();
}

class _ForgotPasswordSheetState extends State<ForgotPasswordSheet>
    with WidgetsBindingObserver {
  _ForgotPasswordStep _step = _ForgotPasswordStep.enterEmail;

  late final TextEditingController _emailController;
  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());

  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  bool _isLoading = false;
  bool _isResending = false;
  String? _errorMessage;
  String? _maskedEmail;
  String? _resetToken;

  int _cooldownSeconds = 0;
  DateTime? _cooldownEndsAt;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _emailController = TextEditingController(text: widget.initialValue ?? '');
    if (widget.initialResetToken != null &&
        widget.initialResetToken!.isNotEmpty) {
      _maskedEmail = widget.initialMaskedEmail;
      _resetToken = widget.initialResetToken;
      _step = _ForgotPasswordStep.resetPassword;
    } else if (widget.restoreVerifyOtp) {
      _maskedEmail = widget.initialMaskedEmail;
      _step = _ForgotPasswordStep.verifyOtp;
      if (widget.initialCooldownSeconds > 0) {
        _startCooldown(widget.initialCooldownSeconds);
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        mounted &&
        _cooldownEndsAt != null) {
      final remaining = _cooldownEndsAt!.difference(DateTime.now()).inSeconds;
      setState(() {
        _cooldownSeconds = remaining > 0 ? remaining : 0;
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cooldownTimer?.cancel();
    _emailController.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.dispose();
    }
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _startCooldown(int seconds) {
    _cooldownTimer?.cancel();
    _cooldownEndsAt = DateTime.now().add(Duration(seconds: seconds));
    setState(() => _cooldownSeconds = seconds);
    if (seconds <= 0) return;

    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final remaining =
          _cooldownEndsAt?.difference(DateTime.now()).inSeconds ?? 0;
      if (remaining > 0) {
        setState(() => _cooldownSeconds = remaining);
      } else {
        setState(() => _cooldownSeconds = 0);
        timer.cancel();
      }
    });
  }

  Future<void> _savePendingResetState({String? resetToken}) async {
    final email = _emailController.text.trim().toLowerCase();
    await AuthController.instance.sessionStorage.savePendingOtpState(
      PendingOtpState(
        flowType: 'password_reset',
        email: email,
        maskedEmail: _maskedEmail ?? email,
        expiresAt: DateTime.now().add(const Duration(minutes: 10)),
        cooldownEndsAt: _cooldownEndsAt ?? DateTime.now(),
        resetToken: resetToken,
      ),
    );
  }

  Future<void> _handleCloseSheet() async {
    await AuthController.instance.sessionStorage.clearPendingOtpState();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  String get _enteredOtp => _otpControllers.map((c) => c.text.trim()).join();

  bool _isValidEmail(String email) {
    return RegExp(r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
        .hasMatch(email);
  }

  String? _validatePasswordPolicy(String password) {
    if (password.length < 8) {
      return 'Password must be at least 8 characters long.';
    }
    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      return 'Password must contain at least one uppercase letter.';
    }
    if (!RegExp(r'[a-z]').hasMatch(password)) {
      return 'Password must contain at least one lowercase letter.';
    }
    if (!RegExp(r'[0-9]').hasMatch(password)) {
      return 'Password must contain at least one number.';
    }
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\\/~`' "'" r';]').hasMatch(password)) {
      return 'Password must contain at least one special character.';
    }
    return null;
  }

  // ===========================================================================
  // STEP 1: SEND RECOVERY OTP TO EMAIL
  // ===========================================================================
  Future<void> _handleSendOtp() async {
    final email = _emailController.text.trim().toLowerCase();
    if (email.isEmpty || !_isValidEmail(email)) {
      setState(() {
        _errorMessage = 'Please enter a valid email address.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result =
          await AuthController.instance.sendPasswordResetOtp(email: email);
      if (!mounted) return;

      for (final c in _otpControllers) {
        c.clear();
      }

      setState(() {
        _isLoading = false;
        _maskedEmail = result.maskedEmail;
        _step = _ForgotPasswordStep.verifyOtp;
      });
      _startCooldown(result.resendCooldownSeconds);
      await _savePendingResetState();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _otpFocusNodes[0].requestFocus();
        }
      });
    } on AuthApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  Future<void> _handleResendOtp() async {
    if (_cooldownSeconds > 0 || _isResending) return;

    final email = _emailController.text.trim().toLowerCase();
    setState(() {
      _isResending = true;
      _errorMessage = null;
    });

    try {
      final result =
          await AuthController.instance.sendPasswordResetOtp(email: email);
      if (!mounted) return;

      for (final c in _otpControllers) {
        c.clear();
      }

      setState(() {
        _isResending = false;
        _maskedEmail = result.maskedEmail;
      });
      _startCooldown(result.resendCooldownSeconds);
      await _savePendingResetState();
      if (!mounted) return;
      _otpFocusNodes[0].requestFocus();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('A new 6-digit recovery OTP has been sent.'),
          backgroundColor: AppColors.secondaryDark,
          behavior: SnackBarBehavior.floating,
        ),
      );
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

  // ===========================================================================
  // STEP 2: VERIFY 6-DIGIT RECOVERY OTP
  // ===========================================================================
  void _onOtpDigitChanged(int index, String value) {
    if (value.length > 1) {
      final digits = value.replaceAll(RegExp(r'\D'), '');
      if (digits.length >= 6) {
        for (int i = 0; i < 6; i++) {
          _otpControllers[i].text = digits[i];
        }
        _otpFocusNodes[5].unfocus();
        _handleVerifyOtp();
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
          _handleVerifyOtp();
        }
      }
    }
  }

  Future<void> _handleVerifyOtp() async {
    final otp = _enteredOtp;
    if (otp.length != 6) {
      setState(() {
        _errorMessage = 'Please enter the 6-digit OTP sent to your email.';
      });
      return;
    }

    if (_isLoading) return;

    final email = _emailController.text.trim().toLowerCase();
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final token = await AuthController.instance.verifyPasswordResetOtp(
        email: email,
        otpCode: otp,
      );
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _resetToken = token;
        _step = _ForgotPasswordStep.resetPassword;
      });
      await _savePendingResetState(resetToken: token);
    } on AuthApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  // ===========================================================================
  // STEP 3: RESET PASSWORD IN DATABASE
  // ===========================================================================
  Future<void> _handleResetPassword() async {
    final newPassword = _newPasswordController.text;
    final confirmPassword = _confirmPasswordController.text;

    final policyError = _validatePasswordPolicy(newPassword);
    if (policyError != null) {
      setState(() => _errorMessage = policyError);
      return;
    }

    if (newPassword != confirmPassword) {
      setState(() => _errorMessage = 'Passwords do not match.');
      return;
    }

    final resetToken = _resetToken;
    if (resetToken == null || resetToken.isEmpty) {
      setState(() {
        _errorMessage = 'Reset session expired. Please verify OTP again.';
        _step = _ForgotPasswordStep.enterEmail;
      });
      return;
    }

    final email = _emailController.text.trim().toLowerCase();
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await AuthController.instance.resetPassword(
        email: email,
        resetToken: resetToken,
        newPassword: newPassword,
      );
      await AuthController.instance.sessionStorage.clearPendingOtpState();
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _step = _ForgotPasswordStep.completed;
      });
    } on AuthApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    }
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

            if (_step == _ForgotPasswordStep.enterEmail) _buildEmailStep(),
            if (_step == _ForgotPasswordStep.verifyOtp) _buildVerifyOtpStep(),
            if (_step == _ForgotPasswordStep.resetPassword)
              _buildResetPasswordStep(),
            if (_step == _ForgotPasswordStep.completed) _buildCompletedStep(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: AppSpacing.roundedMd,
              ),
              child: const Icon(
                Icons.lock_reset_rounded,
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
                    'Reset Password',
                    style: AppTypography.headlineSmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  Text(
                    'Enter your registered email to receive a 6-digit OTP.',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: _isLoading ? null : _handleCloseSheet,
              icon: const Icon(
                Icons.close_rounded,
                color: AppColors.textSecondary,
              ),
              tooltip: 'Close',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        AuthTextField(
          key: const Key('forgot_password_email_field'),
          controller: _emailController,
          label: 'Email Address',
          hintText: 'e.g. name@example.com',
          prefixIcon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          autofocus: true,
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: AppSpacing.roundedMd,
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.mark_email_read_outlined,
                size: 18,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'A 6-digit recovery OTP will be sent to your email address. Valid for 10 minutes.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        AppButton.primary(
          key: const Key('forgot_password_send_otp_button'),
          label: 'Send Recovery OTP',
          icon: Icons.send_rounded,
          isLoading: _isLoading,
          onPressed: _handleSendOtp,
        ),
      ],
    );
  }

  Widget _buildVerifyOtpStep() {
    final targetEmail = _maskedEmail ?? _emailController.text.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: _isLoading
                  ? null
                  : () async {
                      await AuthController.instance.sessionStorage
                          .clearPendingOtpState();
                      if (!mounted) return;
                      setState(() {
                        _errorMessage = null;
                        _step = _ForgotPasswordStep.enterEmail;
                      });
                    },
              icon: const Icon(Icons.arrow_back_rounded, color: AppColors.navy),
              tooltip: 'Change Email',
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Verify Recovery OTP',
                    style: AppTypography.headlineSmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  Text(
                    'Enter the 6-digit code sent to $targetEmail',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: _isLoading ? null : _handleCloseSheet,
              icon: const Icon(
                Icons.close_rounded,
                color: AppColors.textSecondary,
              ),
              tooltip: 'Close',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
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
                  key: Key('forgot_password_otp_digit_$index'),
                  controller: _otpControllers[index],
                  focusNode: _otpFocusNodes[index],
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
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
              onPressed:
                  (_cooldownSeconds > 0 || _isResending) ? null : _handleResendOtp,
              child: Text(
                _isResending ? 'Sending...' : 'Resend OTP',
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
        const SizedBox(height: AppSpacing.lg),
        AppButton.primary(
          key: const Key('forgot_password_verify_otp_button'),
          label: 'Verify OTP',
          icon: Icons.verified_outlined,
          isLoading: _isLoading,
          onPressed: _handleVerifyOtp,
        ),
      ],
    );
  }

  Widget _buildResetPasswordStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.secondaryContainer,
                borderRadius: AppSpacing.roundedMd,
              ),
              child: const Icon(
                Icons.password_rounded,
                color: AppColors.secondaryDark,
                size: 24,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Set New Password',
                    style: AppTypography.headlineSmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  Text(
                    'Create a strong password for your Arunivo account.',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: _isLoading ? null : _handleCloseSheet,
              icon: const Icon(
                Icons.close_rounded,
                color: AppColors.textSecondary,
              ),
              tooltip: 'Close',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        AuthTextField(
          key: const Key('forgot_password_new_password_field'),
          controller: _newPasswordController,
          label: 'New Password',
          hintText: 'Min 8 chars, upper, lower, number & symbol',
          prefixIcon: Icons.lock_outline_rounded,
          obscureText: _obscureNewPassword,
          suffixIcon: IconButton(
            icon: Icon(
              _obscureNewPassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              size: 20,
              color: AppColors.textSecondary,
            ),
            onPressed: () {
              setState(() => _obscureNewPassword = !_obscureNewPassword);
            },
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AuthTextField(
          key: const Key('forgot_password_confirm_password_field'),
          controller: _confirmPasswordController,
          label: 'Confirm New Password',
          hintText: 'Re-enter your new password',
          prefixIcon: Icons.lock_reset_rounded,
          obscureText: _obscureConfirmPassword,
          suffixIcon: IconButton(
            icon: Icon(
              _obscureConfirmPassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              size: 20,
              color: AppColors.textSecondary,
            ),
            onPressed: () {
              setState(
                () => _obscureConfirmPassword = !_obscureConfirmPassword,
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        AppButton.primary(
          key: const Key('forgot_password_submit_new_password_button'),
          label: 'Update Password',
          icon: Icons.check_circle_outline_rounded,
          isLoading: _isLoading,
          onPressed: _handleResetPassword,
        ),
      ],
    );
  }

  Widget _buildCompletedStep() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: AppSpacing.md),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.secondaryContainer,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.secondary.withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              color: AppColors.secondaryDark,
              size: 34,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Password Updated!',
            style: AppTypography.headlineSmall.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Text(
              'Your password for "${_emailController.text.trim()}" has been reset successfully. You can now sign in with your new password.',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton.primary(
            label: 'Back to Sign In',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

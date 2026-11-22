import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../appointments/data/appointments_state_controller.dart';
import '../../../auth/data/auth_session_storage.dart';

/// Professional clinical status card shown at the top of the Doctor Dashboard
/// once a doctor submits their BMDC verification credentials (`verification_status == 'pending'`),
/// and a one-time verified confirmation strip shown ONLY ONCE after Admin approves the account.
class DoctorVerificationStatusBanner extends StatefulWidget {
  const DoctorVerificationStatusBanner({super.key});

  @override
  State<DoctorVerificationStatusBanner> createState() =>
      _DoctorVerificationStatusBannerState();
}

class _DoctorVerificationStatusBannerState
    extends State<DoctorVerificationStatusBanner> {
  static const _storage = AuthSessionStorage();

  bool _checking = false;
  bool _showVerifiedBannerOnce = false;
  bool _dismissedVerifiedBanner = false;
  String? _evaluatedUserId;

  @override
  void initState() {
    super.initState();
    _evaluateVerifiedBannerVisibility(
      AppointmentsStateController().doctorProfile,
    );
  }

  Future<void> _evaluateVerifiedBannerVisibility(
    DoctorPracticeProfile profile,
  ) async {
    if (profile.userId.isEmpty) return;

    // If verification was revoked or is still pending, reset the one-time flag
    if (!profile.isVerified) {
      if (_evaluatedUserId == profile.userId && _showVerifiedBannerOnce) {
        if (mounted) {
          setState(() {
            _showVerifiedBannerOnce = false;
            _dismissedVerifiedBanner = false;
          });
        }
      }
      _evaluatedUserId = null;
      unawaited(_storage.resetVerifiedBannerSeen(profile.userId));
      return;
    }

    if (_evaluatedUserId == profile.userId) return;
    _evaluatedUserId = profile.userId;

    final alreadySeen = await _storage.hasSeenVerifiedBanner(profile.userId);
    if (alreadySeen) {
      if (mounted && _showVerifiedBannerOnce) {
        setState(() => _showVerifiedBannerOnce = false);
      }
      return;
    }

    // Show the verified confirmation strip ONLY this one time and persist immediately
    await _storage.markVerifiedBannerSeen(profile.userId);
    if (mounted) {
      setState(() {
        _showVerifiedBannerOnce = true;
        _dismissedVerifiedBanner = false;
      });
    }
  }

  Future<void> _checkStatus() async {
    if (_checking) return;
    setState(() => _checking = true);
    await AppointmentsStateController().loadFromDatabase();
    if (!mounted) return;
    setState(() => _checking = false);

    final status = AppointmentsStateController().doctorProfile.verificationStatus;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    if (status == 'verified') {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            '🎉 Congratulations! Your BMDC profile is now Verified and live in the Doctor Directory.',
          ),
          backgroundColor: Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Your verification is still under review by Arunivo Administration.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final apptController = AppointmentsStateController();

    return ListenableBuilder(
      listenable: apptController,
      builder: (context, _) {
        final profile = apptController.doctorProfile;

        if (profile.isUnderReview) {
          if (_evaluatedUserId != null) {
            unawaited(_evaluateVerifiedBannerVisibility(profile));
          }
          return _buildUnderVerificationCard(profile);
        }

        if (profile.isVerified) {
          if (_evaluatedUserId != profile.userId) {
            unawaited(_evaluateVerifiedBannerVisibility(profile));
          }
          if (_showVerifiedBannerOnce && !_dismissedVerifiedBanner) {
            return _buildVerifiedStrip(profile);
          }
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildUnderVerificationCard(DoctorPracticeProfile profile) {
    return Container(
      key: const Key('doctor_under_verification_banner'),
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFBFDBFE),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Executive Navy Header Strip
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: 14,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF0F172A),
                  Color(0xFF1E3A8A),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.verified_user_outlined,
                    color: Color(0xFFFDE68A),
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Account Under Verification',
                        style: AppTypography.titleSmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.1,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        'BMDC Credential Review In Progress',
                        style: AppTypography.bodySmall.copyWith(
                          color: const Color(0xFFBFDBFE),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFFCD34D).withValues(alpha: 0.65),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.hourglass_top_rounded,
                        size: 12,
                        color: Color(0xFFFDE68A),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'IN REVIEW',
                        style: TextStyle(
                          color: Color(0xFFFEF3C7),
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Body: Professional message + 3-Step Review Timeline
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Thank you for submitting your medical credentials. Our administration team is verifying your BMDC license and academic documents. Once verified, your profile will automatically go live in the Arunivo Doctor Directory.',
                  style: AppTypography.bodySmall.copyWith(
                    color: const Color(0xFF334155),
                    height: 1.45,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // 3-Step Progress Tracker
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      _buildStepRow(
                        icon: Icons.check_circle_rounded,
                        iconColor: const Color(0xFF10B981),
                        title: 'Application & Documents Submitted',
                        subtitle:
                            'BMDC Reg: ${profile.bmdcNumber} • ${profile.degrees} • ${profile.specialty}',
                        isCompleted: true,
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Divider(height: 1, color: Color(0xFFE2E8F0)),
                      ),
                      _buildStepRow(
                        icon: Icons.pending_actions_rounded,
                        iconColor: const Color(0xFFD97706),
                        title: 'Arunivo Admin BMDC Review',
                        subtitle:
                            'Verifying BMDC registration & uploaded certificates',
                        isActive: true,
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Divider(height: 1, color: Color(0xFFE2E8F0)),
                      ),
                      _buildStepRow(
                        icon: Icons.public_rounded,
                        iconColor: const Color(0xFF94A3B8),
                        title: 'Live in Patient Doctor List',
                        subtitle:
                            'Patients can discover your profile & book consultations',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.md),

                // Refresh / Check Status Button
                SizedBox(
                  width: double.infinity,
                  height: 40,
                  child: OutlinedButton.icon(
                    onPressed: _checking ? null : _checkStatus,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: Color(0xFFBFDBFE)),
                      backgroundColor: const Color(0xFFEFF6FF),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: _checking
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh_rounded, size: 17),
                    label: Text(
                      _checking
                          ? 'Checking Status...'
                          : 'Refresh Verification Status',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerifiedStrip(DoctorPracticeProfile profile) {
    return Container(
      key: const Key('doctor_verified_status_strip'),
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFBBF7D0)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.verified_rounded,
            color: Color(0xFF15803D),
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'BMDC Verified Practitioner',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF166534),
                  ),
                ),
                  Text(
                    'BMDC Reg: ${profile.bmdcNumber} • Live in Arunivo Doctor Directory',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF15803D),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () {
                setState(() => _dismissedVerifiedBanner = true);
              },
              icon: const Icon(
                Icons.close_rounded,
                size: 18,
                color: Color(0xFF15803D),
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              tooltip: 'Dismiss',
            ),
          ],
        ),
      );
    }

  Widget _buildStepRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    bool isCompleted = false,
    bool isActive = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: (isCompleted || isActive)
                            ? AppColors.navy
                            : AppColors.textMuted,
                      ),
                    ),
                  ),
                  if (isActive) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Active',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFB45309),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11,
                  color: (isCompleted || isActive)
                      ? AppColors.textSecondary
                      : AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}


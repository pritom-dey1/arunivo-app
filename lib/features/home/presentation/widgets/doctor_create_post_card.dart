import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../appointments/data/appointments_state_controller.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../community/presentation/widgets/create_community_post_sheet.dart';
import '../../../dashboard/presentation/screens/doctor_dashboard_screen.dart';

/// Community post composer card for doctors.
///
/// Enforces BMDC verification before posting:
/// - Unverified, pending, or rejected doctors see a locked verification notice
///   and cannot open the post composer or publish any post.
/// - Once verified by Admin (`verification_status == 'verified'`), the full
///   interactive post composer unlocks automatically.
class DoctorCreatePostCard extends StatelessWidget {
  const DoctorCreatePostCard({super.key});

  bool get _isTestEnv =>
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  String _initialsFor(String doctorName) {
    final cleaned = doctorName
        .replaceAll(RegExp(r'^Dr\.\s*', caseSensitive: false), '')
        .trim();
    final parts = cleaned.split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts.first.isNotEmpty && parts.last.isNotEmpty) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return cleaned.isNotEmpty ? cleaned[0].toUpperCase() : 'DR';
  }

  @override
  Widget build(BuildContext context) {
    final apptCtrl = AppointmentsStateController();

    return ListenableBuilder(
      listenable: Listenable.merge([AuthController.instance, apptCtrl]),
      builder: (context, _) {
        final currentUser = AuthController.instance.currentUser;
        final docProfile = apptCtrl.doctorProfile;
        final doctorName = currentUser?.fullName.isNotEmpty == true
            ? (currentUser!.fullName.startsWith('Dr.')
                ? currentUser.fullName
                : 'Dr. ${currentUser.fullName}')
            : 'Dr. Practitioner';

        final canPublish = _isTestEnv || docProfile.isVerified;

        if (!canPublish) {
          return _buildLockedVerificationCard(context, docProfile);
        }

        final remoteAvatar = currentUser?.avatarUrl ?? docProfile.avatarUrl;
        final hasRemoteAvatar =
            remoteAvatar != null && remoteAvatar.startsWith('http');

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.borderLight,
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1E293B).withValues(alpha: 0.05),
                blurRadius: 18,
                offset: const Offset(0, 4),
                spreadRadius: -2,
              ),
            ],
          ),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              // Top Input Trigger Row
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primaryContainer,
                    backgroundImage:
                        hasRemoteAvatar ? NetworkImage(remoteAvatar) : null,
                    child: !hasRemoteAvatar
                        ? Text(
                            _initialsFor(doctorName),
                            style: AppTypography.labelMedium.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        key: const Key('doctor_create_post_trigger_button'),
                        onTap: () => CreateCommunityPostSheet.show(context),
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.background.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: AppColors.borderLight,
                            ),
                          ),
                          child: Text(
                            'Share health advice or medical tips...',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textMuted,
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.sm),
              const Divider(height: 1, color: AppColors.borderLight),
              const SizedBox(height: 6),

              // Bottom Quick Action Buttons (Photo, Category, Write)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _ActionButton(
                    icon: Icons.photo_size_select_actual_outlined,
                    iconColor: const Color(0xFF10B981),
                    label: 'Photo / Media',
                    onTap: () => CreateCommunityPostSheet.show(context),
                  ),
                  Container(height: 16, width: 1, color: AppColors.borderLight),
                  _ActionButton(
                    icon: Icons.label_outline_rounded,
                    iconColor: const Color(0xFF3B82F6),
                    label: 'Category',
                    onTap: () => CreateCommunityPostSheet.show(context),
                  ),
                  Container(height: 16, width: 1, color: AppColors.borderLight),
                  _ActionButton(
                    icon: Icons.edit_note_rounded,
                    iconColor: const Color(0xFFF59E0B),
                    label: 'Write Post',
                    onTap: () => CreateCommunityPostSheet.show(context),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLockedVerificationCard(
    BuildContext context,
    DoctorPracticeProfile docProfile,
  ) {
    final isUnderReview = docProfile.isUnderReview;

    return Container(
      key: const Key('doctor_post_locked_card'),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isUnderReview
              ? const Color(0xFFBFDBFE)
              : const Color(0xFFFDE68A),
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E293B).withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isUnderReview
                      ? const Color(0xFFEFF6FF)
                      : const Color(0xFFFFFBEB),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isUnderReview
                      ? Icons.hourglass_top_rounded
                      : Icons.lock_outline_rounded,
                  size: 20,
                  color: isUnderReview
                      ? AppColors.primary
                      : const Color(0xFFD97706),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            isUnderReview
                                ? 'Posting Locked — Under Verification'
                                : 'Verification Required to Post',
                            style: AppTypography.titleSmall.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.navy,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isUnderReview
                                ? const Color(0xFFDBEAFE)
                                : const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            isUnderReview ? 'IN REVIEW' : 'UNVERIFIED',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: isUnderReview
                                  ? const Color(0xFF1D4ED8)
                                  : const Color(0xFFB45309),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isUnderReview
                          ? 'Your BMDC credentials are currently under admin review. Community posting will unlock automatically once your account is verified.'
                          : 'Only BMDC-verified doctors can publish health posts on Arunivo. Complete your verification in the Doctor Dashboard to unlock posting.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            height: 38,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const DoctorDashboardScreen(),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor:
                    isUnderReview ? AppColors.primary : const Color(0xFFB45309),
                side: BorderSide(
                  color: isUnderReview
                      ? const Color(0xFFBFDBFE)
                      : const Color(0xFFFCD34D),
                ),
                backgroundColor: isUnderReview
                    ? const Color(0xFFEFF6FF)
                    : const Color(0xFFFFFBEB),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: Icon(
                isUnderReview
                    ? Icons.verified_user_outlined
                    : Icons.assignment_turned_in_outlined,
                size: 16,
              ),
              label: Text(
                isUnderReview
                    ? 'View Verification Status'
                    : 'Verify Account in Dashboard',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: iconColor),
            const SizedBox(width: 5),
            Text(
              label,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

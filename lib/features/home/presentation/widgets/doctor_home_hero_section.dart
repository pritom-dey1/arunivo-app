import 'dart:ui';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../dashboard/presentation/screens/doctor_dashboard_screen.dart';

/// Clinical hero section tailored for doctors.
///
/// Features doctor's name, BMDC verification badge, practice summary,
/// and direct clinical actions without patient-facing doctor appointment booking options.
class DoctorHomeHeroSection extends StatelessWidget {
  final VoidCallback onOpenBlood;
  final VoidCallback? onOpenSchedule;
  final double animationProgress;

  const DoctorHomeHeroSection({
    super.key,
    required this.onOpenBlood,
    this.onOpenSchedule,
    this.animationProgress = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    const borderRadius = BorderRadius.all(Radius.circular(26));
    final currentUser = AuthController.instance.currentUser;
    final doctorName = currentUser?.fullName.isNotEmpty == true
        ? (currentUser!.fullName.startsWith('Dr.')
            ? currentUser.fullName
            : 'Dr. ${currentUser.fullName}')
        : 'Dr. Practitioner';
    final isApproved = currentUser?.isDoctorApproved ?? false;

    return Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.22),
            blurRadius: 30,
            offset: const Offset(0, 10),
            spreadRadius: -2,
          ),
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF0C192C).withValues(alpha: 0.94),
                  const Color(0xFF132742).withValues(alpha: 0.88),
                  const Color(0xFF0E2B45).withValues(alpha: 0.85),
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.22),
                width: 1.4,
              ),
            ),
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: BMDC status pill badge & stethoscope glyph
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isApproved
                              ? AppColors.secondary.withValues(alpha: 0.16)
                              : const Color(0xFFF59E0B).withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isApproved
                                ? AppColors.secondary.withValues(alpha: 0.4)
                                : const Color(0xFFF59E0B).withValues(alpha: 0.4),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isApproved
                                  ? Icons.verified_rounded
                                  : Icons.pending_actions_rounded,
                              size: 13,
                              color: isApproved
                                  ? AppColors.secondary
                                  : const Color(0xFFFBBF24),
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                isApproved
                                    ? 'BMDC Verified Practitioner'
                                    : 'BMDC Verification In Review',
                                style: AppTypography.labelSmall.copyWith(
                                  color: isApproved
                                      ? const Color(0xFF86EFAC)
                                      : const Color(0xFFFDE68A),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.15),
                        ),
                      ),
                      child: const Icon(
                        Icons.medical_services_rounded,
                        color: Color(0xFF67E8F9),
                        size: 18,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.md),

                // Doctor greeting headline
                Text(
                  doctorName,
                  style: AppTypography.headlineMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Clinical Practice & Consultations Hub',
                  style: AppTypography.bodySmall.copyWith(
                    color: Colors.white.withValues(alpha: 0.80),
                    fontWeight: FontWeight.w400,
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                // Practice summary stats cards
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatItem(
                        label: "Today's Queue",
                        value: '3 Patients',
                        icon: Icons.people_alt_outlined,
                        iconColor: const Color(0xFF38BDF8),
                      ),
                      Container(
                        height: 28,
                        width: 1,
                        color: Colors.white.withValues(alpha: 0.15),
                      ),
                      _StatItem(
                        label: 'Next Session',
                        value: '10:30 AM',
                        icon: Icons.access_time_rounded,
                        iconColor: const Color(0xFF34D399),
                      ),
                      Container(
                        height: 28,
                        width: 1,
                        color: Colors.white.withValues(alpha: 0.15),
                      ),
                      _StatItem(
                        label: 'Chamber Status',
                        value: 'Available',
                        icon: Icons.fiber_manual_record_rounded,
                        iconColor: const Color(0xFF10B981),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                // Clinical action buttons: Manage Schedule & Emergency Blood
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        key: const Key('doctor_home_manage_schedule_button'),
                        onPressed: () {
                          if (onOpenSchedule != null) {
                            onOpenSchedule!();
                          } else {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) =>
                                    const DoctorDashboardScreen(),
                              ),
                            );
                          }
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(
                          Icons.calendar_today_rounded,
                          size: 16,
                        ),
                        label: const Text(
                          'Chamber Queue',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('doctor_home_blood_support_button'),
                        onPressed: onOpenBlood,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFFECDD3),
                          side: BorderSide(
                            color: AppColors.bloodRed.withValues(alpha: 0.5),
                          ),
                          backgroundColor:
                              AppColors.bloodRed.withValues(alpha: 0.12),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(
                          Icons.water_drop_rounded,
                          size: 16,
                          color: Color(0xFFFB7185),
                        ),
                        label: const Text(
                          'Blood Network',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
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
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;

  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: iconColor),
            const SizedBox(width: 4),
            Text(
              value,
              style: AppTypography.labelMedium.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: Colors.white.withValues(alpha: 0.65),
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}


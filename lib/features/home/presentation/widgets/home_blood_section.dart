import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../blood_requests/data/blood_state_controller.dart';
import '../../../donors/presentation/widgets/donor_onboarding_sheet.dart';
import '../../../donors/presentation/widgets/donor_profile_sheet.dart';

/// Concise, supportive blood-support highlight section on the Home screen.
///
/// Provides "Need blood?" and "Become a donor" actions linking to
/// voluntary donor coordination and donor registration, styled with frosted glassmorphism.
class HomeBloodSection extends StatelessWidget {
  final VoidCallback onOpenBlood;

  const HomeBloodSection({super.key, required this.onOpenBlood});

  void _handleDonorAction(BuildContext context, bool hasDonorProfile) {
    if (hasDonorProfile) {
      DonorProfileSheet.show(context);
    } else {
      DonorOnboardingBottomSheet.show(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = BloodStateController();

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final hasDonorProfile = controller.hasDonorProfile;

        return GlassCard(
          borderRadius: 24,
          accentColor: AppColors.bloodRed,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFFFEEEE),
                          Color(0xFFFFDADA),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.bloodRed.withValues(alpha: 0.28),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.bloodRed.withValues(alpha: 0.18),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.water_drop_rounded,
                      color: AppColors.bloodRed,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Voluntary Blood Support',
                          style: AppTypography.titleMedium.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Connect with voluntary blood donors across Bangladesh or register as a donor.',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              // Action Buttons: Need blood? & Become a donor / Donor profile
              Row(
                children: [
                  // Need blood?
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onOpenBlood,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.bloodRed,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppSpacing.roundedMd,
                        ),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.search_rounded, size: 16),
                      label: const Text(
                        'Need blood?',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  // Become a donor / Donor profile
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          _handleDonorAction(context, hasDonorProfile),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.bloodRed,
                        side: BorderSide(
                          color: AppColors.bloodRed.withValues(alpha: 0.35),
                          width: 1.2,
                        ),
                        backgroundColor: AppColors.bloodRedContainer.withValues(
                          alpha: 0.45,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppSpacing.roundedMd,
                        ),
                      ),
                      icon: Icon(
                        hasDonorProfile
                            ? Icons.verified_user_rounded
                            : Icons.favorite_rounded,
                        size: 16,
                      ),
                      label: Text(
                        hasDonorProfile ? 'Donor profile' : 'Become a donor',
                        style: const TextStyle(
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
        );
      },
    );
  }
}

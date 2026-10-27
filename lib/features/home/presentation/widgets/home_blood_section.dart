import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_card.dart';

/// Concise, supportive blood-support highlight section on the Home screen.
///
/// Provides "Need blood?" and "Become a donor" actions linking to
/// voluntary donor coordination and donor registration.
class HomeBloodSection extends StatelessWidget {
  final VoidCallback onOpenBlood;

  const HomeBloodSection({super.key, required this.onOpenBlood});

  void _openDonorRegistrationModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXl),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: const BoxDecoration(
                      color: AppColors.bloodRedContainer,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.water_drop_rounded,
                      color: AppColors.bloodRed,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Text(
                    'Voluntary Donor Registration',
                    style: AppTypography.titleLarge,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Patients and community members can voluntarily register as blood donors within the same unified Arunivo account.',
                style: AppTypography.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Donors control their district availability, blood group, and contact privacy. Full donor management will be live with Supabase in Phase 4.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.bloodRed,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        onOpenBlood();
                      },
                      child: const Text('View Blood Directory'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppSpacing.roundedLg,
        border: Border.all(
          color: AppColors.bloodRed.withValues(alpha: 0.16),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.bloodRed.withValues(alpha: 0.04),
            offset: const Offset(0, 4),
            blurRadius: 16,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            offset: const Offset(0, 1),
            blurRadius: 4,
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.bloodRedContainer,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.bloodRed.withValues(alpha: 0.20),
                    width: 1,
                  ),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.water_drop_rounded,
                  color: AppColors.bloodRed,
                  size: 22,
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
                      ),
                    ),
                    const SizedBox(height: 2),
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
          // Action Buttons: Need blood? & Become a donor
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
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              // Become a donor
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openDonorRegistrationModal(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.bloodRed,
                    side: BorderSide(
                      color: AppColors.bloodRed.withValues(alpha: 0.35),
                      width: 1.2,
                    ),
                    backgroundColor:
                        AppColors.bloodRedContainer.withValues(alpha: 0.45),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppSpacing.roundedMd,
                    ),
                  ),
                  icon: const Icon(Icons.favorite_rounded, size: 16),
                  label: const Text(
                    'Become a donor',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

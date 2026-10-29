import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import 'hero_vector_illustration.dart';

/// Compact, mobile-native hero section featuring brand headline, supporting text,
/// custom animated vector artwork, and primary/secondary action buttons.
class HomeHeroSection extends StatelessWidget {
  final VoidCallback onFindDoctor;
  final VoidCallback onBloodSupport;
  final double animationProgress;

  const HomeHeroSection({
    super.key,
    required this.onFindDoctor,
    required this.onBloodSupport,
    this.animationProgress = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.navy, Color(0xFF162A45)],
        ),
        borderRadius: AppSpacing.roundedXl,
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Platform Badge & 3D Artwork Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Restrained pill badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xxs + 1,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.2),
                        borderRadius: AppSpacing.roundedFull,
                        border: Border.all(
                          color: AppColors.primaryLight.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: AppColors.secondary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Flexible(
                            child: Text(
                              'Healthcare Platform',
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelSmall.copyWith(
                                color: Colors.white.withValues(alpha: 0.9),
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Headline
                    Text(
                      'Care starts with a connection.',
                      style: AppTypography.headlineSmall.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),

              // 3D Healthcare Artwork (Doctor care cross & Blood heart pulse)
              HeroVectorIllustration(animationProgress: animationProgress),
            ],
          ),

          const SizedBox(height: AppSpacing.sm),

          // Supporting Text
          Text(
            'Find doctors and connect with blood support across Bangladesh.',
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white.withValues(alpha: 0.8),
              height: 1.4,
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Action Buttons: Primary (Find a doctor) + Secondary (Blood support)
          Row(
            children: [
              // Primary CTA: Find a doctor
              Expanded(
                flex: 6,
                child: FilledButton.icon(
                  onPressed: onFindDoctor,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm + 2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppSpacing.roundedMd,
                    ),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.search_rounded, size: 18),
                  label: const Text(
                    'Find a doctor',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),

              // Secondary CTA: Blood support
              Expanded(
                flex: 5,
                child: OutlinedButton.icon(
                  onPressed: onBloodSupport,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.35),
                      width: 1.2,
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm + 2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppSpacing.roundedMd,
                    ),
                  ),
                  icon: const Icon(
                    Icons.water_drop_rounded,
                    size: 16,
                    color: Color(0xFFFF6B6B),
                  ),
                  label: const Text(
                    'Blood support',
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

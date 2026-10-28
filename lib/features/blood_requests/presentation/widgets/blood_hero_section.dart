import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';

/// Compact mobile-native hero below the header for Blood Support.
///
/// Features dignified typography, brand-aligned color accents, custom
/// Flutter vector artwork, and prominent actions for finding blood or registering
/// as a voluntary donor.
class BloodHeroSection extends StatefulWidget {
  final VoidCallback onFindBlood;
  final VoidCallback onBecomeDonor;
  final bool hasDonorProfile;
  final bool? enableAmbientAnimation;

  const BloodHeroSection({
    super.key,
    required this.onFindBlood,
    required this.onBecomeDonor,
    this.hasDonorProfile = false,
    this.enableAmbientAnimation,
  });

  @override
  State<BloodHeroSection> createState() => _BloodHeroSectionState();
}

class _BloodHeroSectionState extends State<BloodHeroSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );

    final isTest = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
    final shouldLoop = widget.enableAmbientAnimation ?? !isTest;
    if (shouldLoop) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
            spreadRadius: -2,
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Eyebrow badge with restrained blood red tone
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.bloodRedContainer,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.bloodRed.withValues(alpha: 0.22),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.water_drop_rounded,
                            size: 13,
                            color: AppColors.bloodRed,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Blood support',
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.onBloodRedContainer,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'A connection that could make a difference.',
                      style: AppTypography.titleLarge.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.navy,
                        letterSpacing: -0.2,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Request blood support or volunteer to donate across Bangladesh.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              // Tasteful vector composition
              _BloodHeroArtwork(
                pulseAnimation: disableAnimations ? null : _pulseController,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          // Two prominent actions
          Row(
            children: [
              Expanded(
                child: AppButton.primary(
                  label: 'Find blood',
                  icon: Icons.search_rounded,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.sm,
                  ),
                  onPressed: widget.onFindBlood,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton.outline(
                  label: widget.hasDonorProfile
                      ? 'Donor profile'
                      : 'Become a donor',
                  icon: widget.hasDonorProfile
                      ? Icons.badge_outlined
                      : Icons.volunteer_activism_rounded,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.sm,
                  ),
                  onPressed: widget.onBecomeDonor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Dignified, non-graphic healthcare vector artwork with gentle ambient pulse.
class _BloodHeroArtwork extends StatelessWidget {
  final Animation<double>? pulseAnimation;

  const _BloodHeroArtwork({this.pulseAnimation});

  @override
  Widget build(BuildContext context) {
    Widget artwork = Container(
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        color: AppColors.bloodRedContainer,
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.bloodRed.withValues(alpha: 0.18),
          width: 1.5,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background soft halo
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
          // Teal healthcare cross backdrop
          Positioned(
            bottom: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: AppColors.secondaryContainer,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.secondary.withValues(alpha: 0.35),
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.add_rounded,
                size: 14,
                color: AppColors.secondaryDark,
              ),
            ),
          ),
          // Central dignified blood drop icon
          const Icon(
            Icons.water_drop_rounded,
            size: 32,
            color: AppColors.bloodRed,
          ),
        ],
      ),
    );

    if (pulseAnimation == null) return artwork;

    return AnimatedBuilder(
      animation: pulseAnimation!,
      builder: (context, child) {
        final scale = 1.0 + (math.sin(pulseAnimation!.value * math.pi) * 0.035);
        return Transform.scale(scale: scale, child: child);
      },
      child: artwork,
    );
  }
}

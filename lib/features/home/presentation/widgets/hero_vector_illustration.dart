import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Premium 3D healthcare badge artwork for the Home Hero card.
///
/// Features a glossy 3D glassmorphic shield with glowing cyan medical cross
/// and a vibrant 3D red heart with ECG pulse line, rendered with gentle
/// ambient floating motion.
class HeroVectorIllustration extends StatelessWidget {
  final double animationProgress;

  const HeroVectorIllustration({super.key, required this.animationProgress});

  @override
  Widget build(BuildContext context) {
    // Small, restrained floating offset (max 3.5 pixels)
    final floatOffset = math.sin(animationProgress * 2 * math.pi) * 3.5;

    return ExcludeSemantics(
      child: Transform.translate(
        offset: Offset(0, floatOffset),
        child: Container(
          width: 98,
          height: 98,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00E5FF).withValues(alpha: 0.18),
                blurRadius: 16,
                spreadRadius: 1,
              ),
              BoxShadow(
                color: const Color(0xFFFF3366).withValues(alpha: 0.14),
                blurRadius: 20,
                offset: const Offset(6, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(
              'assets/images/hero_medical_badge.jpg',
              width: 98,
              height: 98,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 98,
                height: 98,
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: const Icon(
                  Icons.health_and_safety_rounded,
                  color: AppColors.primaryLight,
                  size: 44,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'dart:ui';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// Frosted glassmorphism container matching Arunivo's signature GlassSummaryCard.
///
/// Features:
/// - Real-time BackdropFilter image blur (sigma 16).
/// - Layered atmospheric shadows with subtle accent ambient glow.
/// - Multi-stop translucent gradient surface (alpha 0.88 -> 0.70 -> 0.65).
/// - Crisp semi-opaque crystalline border (alpha 0.95).
/// - Touch feedback ink response when [onTap] is provided.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double borderRadius;
  final Color? accentColor;
  final List<Color>? customGradientColors;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.onTap,
    this.borderRadius = 24.0,
    this.accentColor,
    this.customGradientColors,
  });

  @override
  Widget build(BuildContext context) {
    final accent = accentColor ?? AppColors.primary;
    final radius = BorderRadius.circular(borderRadius);

    final gradientColors = customGradientColors ??
        [
          Colors.white.withValues(alpha: 0.88),
          Colors.white.withValues(alpha: 0.70),
          Color.lerp(Colors.white, accent, 0.05)!.withValues(alpha: 0.65),
        ];

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E293B).withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
            spreadRadius: -4,
          ),
          BoxShadow(
            color: accent.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradientColors,
                stops: const [0.0, 0.6, 1.0],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.95),
                width: 1.5,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: radius,
              child: InkWell(
                onTap: onTap,
                borderRadius: radius,
                splashColor: accent.withValues(alpha: 0.12),
                highlightColor: Colors.white.withValues(alpha: 0.2),
                child: Padding(
                  padding: padding,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

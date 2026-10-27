import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

/// Reusable badge indicating doctor verification and demo status.
class AppVerificationBadge extends StatelessWidget {
  final String label;
  final bool isDemo;

  const AppVerificationBadge({
    super.key,
    this.label = 'BMDC Verified',
    this.isDemo = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.secondaryContainer,
        borderRadius: AppSpacing.roundedFull,
        border: Border.all(
          color: AppColors.secondary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.verified_rounded,
            size: 14,
            color: AppColors.secondaryDark,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            isDemo ? '$label (Demo)' : label,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.onSecondaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Generic status chip for appointment states, availability, and emergency labels.
class AppStatusBadge extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;

  const AppStatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.icon,
  });

  factory AppStatusBadge.available({String label = 'Available Today'}) {
    return AppStatusBadge(
      label: label,
      backgroundColor: AppColors.secondaryContainer,
      textColor: AppColors.onSecondaryContainer,
      icon: Icons.check_circle_outline_rounded,
    );
  }

  factory AppStatusBadge.urgent({String label = 'Urgent'}) {
    return AppStatusBadge(
      label: label,
      backgroundColor: AppColors.bloodRedContainer,
      textColor: AppColors.onBloodRedContainer,
      icon: Icons.bolt_rounded,
    );
  }

  factory AppStatusBadge.info({required String label, IconData? icon}) {
    return AppStatusBadge(
      label: label,
      backgroundColor: AppColors.primaryContainer,
      textColor: AppColors.onPrimaryContainer,
      icon: icon,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.xs + 1,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppSpacing.roundedFull,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: textColor),
            const SizedBox(width: AppSpacing.xs),
          ],
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

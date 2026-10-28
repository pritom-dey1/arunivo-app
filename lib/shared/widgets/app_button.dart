import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

enum AppButtonVariant { primary, secondary, outline, text }

/// Reusable Arunivo button component with consistent padding, heights, and states.
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;
  final double? height;
  final EdgeInsetsGeometry? padding;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.fullWidth = true,
    this.height = 48,
    this.padding,
  });

  const AppButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.fullWidth = true,
    this.height = 48,
    this.padding,
  }) : variant = AppButtonVariant.primary;

  const AppButton.outline({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.fullWidth = true,
    this.height = 48,
    this.padding,
  }) : variant = AppButtonVariant.outline;

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.fullWidth = true,
    this.height = 48,
    this.padding,
  }) : variant = AppButtonVariant.secondary;

  const AppButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
    this.height = 40,
    this.padding,
  }) : variant = AppButtonVariant.text;

  @override
  Widget build(BuildContext context) {
    final effectiveHeight = height ?? 48.0;

    Widget content;
    if (isLoading) {
      content = SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          valueColor: AlwaysStoppedAnimation<Color>(
            variant == AppButtonVariant.primary
                ? AppColors.textOnPrimary
                : AppColors.primary,
          ),
        ),
      );
    } else if (icon != null) {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      );
    } else {
      content = Text(label, maxLines: 1, overflow: TextOverflow.ellipsis);
    }

    Widget buttonWidget;
    switch (variant) {
      case AppButtonVariant.primary:
        buttonWidget = ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.textOnPrimary,
            elevation: 0,
            padding: padding,
            minimumSize: Size(fullWidth ? double.infinity : 0, effectiveHeight),
            shape: const RoundedRectangleBorder(
              borderRadius: AppSpacing.roundedMd,
            ),
            textStyle: AppTypography.labelLarge,
          ),
          child: content,
        );
        break;

      case AppButtonVariant.secondary:
        buttonWidget = ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.secondary,
            foregroundColor: AppColors.textOnPrimary,
            elevation: 0,
            padding: padding,
            minimumSize: Size(fullWidth ? double.infinity : 0, effectiveHeight),
            shape: const RoundedRectangleBorder(
              borderRadius: AppSpacing.roundedMd,
            ),
            textStyle: AppTypography.labelLarge,
          ),
          child: content,
        );
        break;

      case AppButtonVariant.outline:
        buttonWidget = OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            elevation: 0,
            padding: padding,
            minimumSize: Size(fullWidth ? double.infinity : 0, effectiveHeight),
            side: const BorderSide(color: AppColors.border, width: 1.5),
            shape: const RoundedRectangleBorder(
              borderRadius: AppSpacing.roundedMd,
            ),
            textStyle: AppTypography.labelLarge.copyWith(
              color: AppColors.primary,
            ),
          ),
          child: content,
        );
        break;

      case AppButtonVariant.text:
        buttonWidget = TextButton(
          onPressed: isLoading ? null : onPressed,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            padding: padding,
            minimumSize: Size(fullWidth ? double.infinity : 0, effectiveHeight),
            shape: const RoundedRectangleBorder(
              borderRadius: AppSpacing.roundedSm,
            ),
            textStyle: AppTypography.labelLarge.copyWith(
              color: AppColors.primary,
            ),
          ),
          child: content,
        );
        break;
    }

    if (fullWidth) {
      return SizedBox(
        width: double.infinity,
        height: effectiveHeight,
        child: buttonWidget,
      );
    }
    return SizedBox(height: effectiveHeight, child: buttonWidget);
  }
}

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Clean, transparent header for the Patient Dashboard.
///
/// Styled without any pill container or background color:
/// - Left: Circular patient avatar with subtle border + greeting ('Good Morning,') & patient name ('Reze').
/// - Right: Circular notification bell button with clean outline.
/// - Background: Completely transparent, blending seamlessly with the page surface.
class PatientDashboardHeader extends StatelessWidget
    implements PreferredSizeWidget {
  final VoidCallback? onBackToHome;
  final VoidCallback? onNotificationTap;
  final String patientName;
  final String greeting;
  final String? avatarPath;
  final bool hasAvatar;
  final Key? backButtonKey;
  final bool showBackArrow;
  final Widget? trailing;

  const PatientDashboardHeader({
    super.key,
    this.onBackToHome,
    this.onNotificationTap,
    this.patientName = 'Reze',
    this.greeting = 'Good Morning,',
    this.avatarPath = 'assets/images/patient_avatar.jpg',
    this.hasAvatar = true,
    this.backButtonKey,
    this.showBackArrow = false,
    this.trailing,
  });

  @override
  Size get preferredSize => const Size.fromHeight(66);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        height: preferredSize.height,
        color: Colors.transparent,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left: Back button (if enabled) + Avatar + Greeting & Name
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showBackArrow) ...[
                  IconButton(
                    key: backButtonKey,
                    icon: const Icon(Icons.arrow_back_rounded, color: AppColors.navy, size: 22),
                    tooltip: 'Return to Home',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                    onPressed: onBackToHome,
                  ),
                  const SizedBox(width: 4),
                ],
                Semantics(
                  label: 'Return to Arunivo Home',
                  button: true,
                  child: Tooltip(
                    message: 'Back to Home',
                    child: GestureDetector(
                      key: (!showBackArrow && backButtonKey != null) ? backButtonKey : null,
                      onTap: onBackToHome,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0F172A)
                                  .withValues(alpha: 0.06),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: (hasAvatar && avatarPath != null)
                              ? Image.asset(
                                  avatarPath!,
                                  width: 44,
                                  height: 44,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      color: AppColors.primaryContainer,
                                      alignment: Alignment.center,
                                      child: Text(
                                        patientName.isNotEmpty
                                            ? patientName[0].toUpperCase()
                                            : 'R',
                                        style:
                                            AppTypography.titleMedium.copyWith(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    );
                                  },
                                )
                              : Container(
                                  color: AppColors.primaryContainer,
                                  alignment: Alignment.center,
                                  child: Text(
                                    patientName.isNotEmpty
                                        ? patientName[0].toUpperCase()
                                        : 'R',
                                    style: AppTypography.titleMedium.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greeting,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w400,
                        letterSpacing: -0.1,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      patientName,
                      style: AppTypography.titleMedium.copyWith(
                        color: AppColors.navy,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Right: Trailing or Notification Bell Button
            if (trailing != null)
              trailing!
            else
              Semantics(
                label: 'Notifications',
              button: true,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () {
                    if (onNotificationTap != null) {
                      onNotificationTap!();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('No new notifications right now.'),
                          duration: Duration(seconds: 2),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(
                        color: const Color(0xFFE5E7EB),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0F172A)
                              .withValues(alpha: 0.04),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.notifications_none_rounded,
                      size: 20,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

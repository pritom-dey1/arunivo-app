import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../dashboard/data/user_profile_controller.dart';
import '../../../dashboard/presentation/screens/patient_dashboard_screen.dart';
import '../../../dashboard/presentation/screens/doctor_dashboard_screen.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../notifications/data/push_notification_controller.dart';
import '../../../notifications/presentation/widgets/notification_center_sheet.dart';

/// Floating pill header with frosted glassmorphism displaying the official Arunivo logo on the left,
/// a notification bell button, and the tappable profile avatar on the right.
class HomeHeader extends StatelessWidget {
  final VoidCallback? onNavigateToDoctors;

  const HomeHeader({super.key, this.onNavigateToDoctors});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withValues(alpha: 0.10),
              blurRadius: 18,
              offset: const Offset(0, 5),
              spreadRadius: -2,
            ),
            BoxShadow(
              color: const Color(0xFF1E293B).withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.82),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.90),
                  width: 1.2,
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Official Arunivo Logo
                  Semantics(
                    label: 'Arunivo Healthcare Logo',
                    image: true,
                    child: Image.asset(
                      'assets/images/arunivo_logo.png',
                      height: 38,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: AppSpacing.roundedSm,
                          ),
                          child: Text(
                            'ARUNIVO',
                            style: AppTypography.titleMedium.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Actions: Notification Button + Profile Avatar
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Notification Bell Button with live unread badge
                      Semantics(
                        label: 'Notifications',
                        button: true,
                        child: ListenableBuilder(
                          listenable: PushNotificationController(),
                          builder: (context, _) {
                            final unreadCount =
                                PushNotificationController().unreadCount;
                            return Material(
                              color: Colors.transparent,
                              child: InkWell(
                                key: const Key('home_notification_bell'),
                                borderRadius: BorderRadius.circular(20),
                                onTap: () {
                                  NotificationCenterSheet.show(context);
                                },
                                child: Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.82),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: const Color(0xFFDEDCF7)
                                          .withValues(alpha: 0.7),
                                      width: 1,
                                    ),
                                  ),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Icon(
                                        unreadCount > 0
                                            ? Icons.notifications_active_outlined
                                            : Icons.notifications_outlined,
                                        size: 20,
                                        color: unreadCount > 0
                                            ? AppColors.bloodRed
                                            : AppColors.textPrimary,
                                      ),
                                      if (unreadCount > 0)
                                        Positioned(
                                          top: 5,
                                          right: 5,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 4,
                                              vertical: 1,
                                            ),
                                            constraints: const BoxConstraints(
                                              minWidth: 14,
                                              minHeight: 14,
                                            ),
                                            decoration: const BoxDecoration(
                                              color: AppColors.bloodRed,
                                              shape: BoxShape.circle,
                                            ),
                                            alignment: Alignment.center,
                                            child: Text(
                                              unreadCount > 9
                                                  ? '9+'
                                                  : '$unreadCount',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 8.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(width: 8),

                      // Tappable Circular Profile Avatar with accessible semantics
                      Semantics(
                        label: AuthController.instance.currentUser?.isDoctor == true
                            ? 'Open doctor dashboard'
                            : 'Open patient dashboard',
                        button: true,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            key: const Key('home_profile_avatar'),
                            onTap: () async {
                              final isDoctor =
                                  AuthController.instance.currentUser?.isDoctor == true;
                              final Widget targetDashboard = isDoctor
                                  ? const DoctorDashboardScreen()
                                  : const PatientDashboardScreen();

                              final result = await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => targetDashboard,
                                ),
                              );
                              if (result == 'navigate_to_doctors') {
                                onNavigateToDoctors?.call();
                              }
                            },
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusFull,
                            ),
                            child: Container(
                              width: 38,
                              height: 38,
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.25,
                                  ),
                                  width: 1.5,
                                ),
                              ),
                              child: ListenableBuilder(
                                listenable: UserProfileController(),
                                builder: (context, _) {
                                  final userCtrl = UserProfileController();
                                  if (!userCtrl.hasAvatar) {
                                    return Container(
                                      decoration: const BoxDecoration(
                                        color: AppColors.primaryContainer,
                                        shape: BoxShape.circle,
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        userCtrl.initials,
                                        style: AppTypography.labelMedium
                                            .copyWith(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    );
                                  }
                                  if (userCtrl.avatarBytes != null && userCtrl.avatarBytes!.isNotEmpty) {
                                    return ClipOval(
                                      child: Image.memory(
                                        userCtrl.avatarBytes!,
                                        width: 34,
                                        height: 34,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) => Container(
                                          decoration: const BoxDecoration(
                                            color: AppColors.primaryContainer,
                                            shape: BoxShape.circle,
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            userCtrl.initials,
                                            style: AppTypography.labelMedium.copyWith(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                  if (userCtrl.avatarUrl != null && userCtrl.avatarUrl!.startsWith('http')) {
                                    return ClipOval(
                                      child: Image.network(
                                        userCtrl.avatarUrl!,
                                        width: 34,
                                        height: 34,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) => Container(
                                          decoration: const BoxDecoration(
                                            color: AppColors.primaryContainer,
                                            shape: BoxShape.circle,
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            userCtrl.initials,
                                            style: AppTypography.labelMedium.copyWith(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                  return ClipOval(
                                    child: Image.asset(
                                      userCtrl.avatarPath,
                                      width: 34,
                                      height: 34,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return Container(
                                          decoration: const BoxDecoration(
                                            color: AppColors.primaryContainer,
                                            shape: BoxShape.circle,
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            userCtrl.initials,
                                            style: AppTypography.labelMedium
                                                .copyWith(
                                                  color: AppColors.primary,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        );
                                      },
                                    ),
                                  );
                                },
                              ),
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
      ),
    );
  }
}

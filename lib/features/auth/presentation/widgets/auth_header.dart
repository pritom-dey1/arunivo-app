import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import 'auth_tab_selector.dart';

/// Branded header for the Arunivo authentication screen.
class AuthHeader extends StatelessWidget {
  final AuthTab activeTab;

  const AuthHeader({
    super.key,
    required this.activeTab,
  });

  @override
  Widget build(BuildContext context) {
    final isSignIn = activeTab == AuthTab.signIn;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Brand Mark & Country Badge Row
        Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppSpacing.roundedLg,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x142668E0),
                    blurRadius: 16,
                    offset: Offset(0, 4),
                  ),
                  BoxShadow(
                    color: Color(0x0A0F172A),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ],
                border: Border.all(
                  color: AppColors.borderLight,
                  width: 1.2,
                ),
              ),
              padding: const EdgeInsets.all(AppSpacing.xs + 2),
              child: ClipRRect(
                borderRadius: AppSpacing.roundedMd,
                child: Image.asset(
                  'assets/images/arunivo_logo.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Icon(
                        Icons.local_hospital_rounded,
                        size: 26,
                        color: AppColors.primary,
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Arunivo',
                      style: AppTypography.headlineMedium.copyWith(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs + 2),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs + 2,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondaryContainer,
                        borderRadius: AppSpacing.roundedFull,
                        border: Border.all(
                          color: AppColors.secondary.withValues(alpha: 0.25),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        'BD',
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.onSecondaryContainer,
                          fontWeight: FontWeight.w700,
                          fontSize: 9,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  'Healthcare Connected',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.xl),

        // Animated Greeting Headline
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.0, 0.1),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: KeyedSubtree(
            key: ValueKey<bool>(isSignIn),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isSignIn ? 'Welcome back' : 'Create an account',
                  style: AppTypography.displayMedium.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  isSignIn
                      ? 'Sign in to access your appointments, blood requests, and health records.'
                      : 'Join verified doctors, patients, and blood donors across Bangladesh.',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

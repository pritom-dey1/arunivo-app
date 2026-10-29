import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../home/presentation/widgets/home_header.dart';

/// Intentional, polished "Coming soon" placeholder for the Arunivo Community destination.
///
/// Approved by project owner as a navigation tab placeholder only.
/// Does not implement posts, comments, chat, feeds, moderation, or a backend.
class CommunityComingSoonScreen extends StatelessWidget {
  const CommunityComingSoonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  0,
                  AppSpacing.xl,
                  100.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Builder(
                      builder: (context) {
                        final topPadding = MediaQuery.paddingOf(context).top;
                        return SizedBox(height: topPadding + 74.0);
                      },
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Community',
                          style: AppTypography.headlineSmall.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.navy,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.info_outline_rounded,
                            color: AppColors.navy,
                          ),
                          tooltip: 'About Community',
                          onPressed: () => _showAboutModal(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Hero Icon Container
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: AppColors.secondaryContainer,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.secondary.withValues(alpha: 0.25),
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.groups_rounded,
                        size: 44,
                        color: AppColors.secondary,
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // Headline
                    Text(
                      'Arunivo Community',
                      style: AppTypography.headlineMedium.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: AppSpacing.xs),

                    // Subtitle
                    Text(
                      'A safe, supportive space for patient awareness, voluntary donor solidarity, and verified doctor health guidance.',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Status Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        borderRadius: AppSpacing.roundedFull,
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            size: 15,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            'Coming Soon • In Active Design',
                            style: AppTypography.labelMedium.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xxl),

                    // Planned Capabilities Preview Cards
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Planned Pillars',
                        style: AppTypography.titleMedium,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    _PillarCard(
                      icon: Icons.favorite_border_rounded,
                      iconColor: AppColors.bloodRed,
                      iconBg: AppColors.bloodRedContainer,
                      title: 'Donor Solidarity',
                      description: 'Connect with voluntary blood donors and celebrate life-saving contributions across Bangladesh.',
                    ),
                    const SizedBox(height: AppSpacing.sm),

                    _PillarCard(
                      icon: Icons.verified_user_outlined,
                      iconColor: AppColors.secondary,
                      iconBg: AppColors.secondaryContainer,
                      title: 'Doctor Guidance',
                      description: 'Verified health awareness articles and Q&A curated by approved medical practitioners.',
                    ),
                    const SizedBox(height: AppSpacing.sm),

                    _PillarCard(
                      icon: Icons.shield_outlined,
                      iconColor: AppColors.primary,
                      iconBg: AppColors.primaryContainer,
                      title: 'Privacy & Moderation First',
                      description: 'Strict moderation standards to prevent misinformation, spam, and unverified medical claims.',
                    ),

                    const SizedBox(height: AppSpacing.xxl),

                    // Honest Prototype Notice
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: AppSpacing.roundedMd,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.lightbulb_outline_rounded,
                            size: 20,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              'This preview is an intentional UI placeholder. Live posting, feeds, messaging, and community moderation will be introduced in a future release.',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Floating Frosted Pill Header pinned at the top
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(bottom: false, child: const HomeHeader()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAboutModal(BuildContext context) {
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
              Text('Community Roadmap', style: AppTypography.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Arunivo Community is planned as an inclusive, peer-to-peer and doctor-curated space for health education and voluntary blood donation solidarity across Bangladesh.',
                style: AppTypography.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Understood'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PillarCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String description;

  const _PillarCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: AppSpacing.roundedSm,
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.titleSmall.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  description,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

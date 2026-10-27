import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_card.dart';

class _CommunityHealthPost {
  final String authorName;
  final String authorRole;
  final String category;
  final Color categoryColor;
  final Color categoryBg;
  final String timeAgo;
  final String title;
  final String excerpt;
  final int helpfulCount;
  final int commentCount;
  final bool isDoctor;
  final String? avatarAsset;

  const _CommunityHealthPost({
    required this.authorName,
    required this.authorRole,
    required this.category,
    required this.categoryColor,
    required this.categoryBg,
    required this.timeAgo,
    required this.title,
    required this.excerpt,
    required this.helpfulCount,
    required this.commentCount,
    this.isDoctor = false,
    this.avatarAsset,
  });
}

const List<_CommunityHealthPost> _kSampleHealthPosts = [
  _CommunityHealthPost(
    authorName: 'Dr. Tanvir Hasan',
    authorRole: 'Consultant Cardiologist',
    category: 'Cardiology',
    categoryColor: AppColors.primary,
    categoryBg: AppColors.primaryContainer,
    timeAgo: 'Today • 4 min read',
    title: 'Managing Blood Pressure: Everyday Habits That Help in Changing Weather',
    excerpt: 'Simple hydration adjustments, low-sodium dietary habits, and routine evening monitoring can significantly stabilize blood pressure across seasonal shifts in Bangladesh.',
    helpfulCount: 42,
    commentCount: 16,
    isDoctor: true,
    avatarAsset: 'assets/images/doctor_tanvir.jpg',
  ),
  _CommunityHealthPost(
    authorName: 'Arunivo Donor Care',
    authorRole: 'Voluntary Network Guide',
    category: 'Donor Health',
    categoryColor: AppColors.bloodRed,
    categoryBg: AppColors.bloodRedContainer,
    timeAgo: 'Yesterday • 3 min read',
    title: 'Essential Pre-Donation Guidelines for Voluntary Blood Donors',
    excerpt: 'Ensure adequate sleep, drink plenty of clean fluids, and eat an iron-rich meal 2-3 hours before donating to prevent lightheadedness and maintain donor well-being.',
    helpfulCount: 58,
    commentCount: 11,
    isDoctor: false,
  ),
];

/// Health-related community post preview section on the Home screen.
///
/// Previews two verified health awareness discussions connecting users
/// with community knowledge.
class HomeCommunitySection extends StatelessWidget {
  final VoidCallback onViewAll;

  const HomeCommunitySection({super.key, required this.onViewAll});

  void _showPostDetailModal(BuildContext context, _CommunityHealthPost post) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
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
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xxs,
                    ),
                    decoration: BoxDecoration(
                      color: post.categoryBg,
                      borderRadius: AppSpacing.roundedSm,
                    ),
                    child: Text(
                      post.category,
                      style: AppTypography.labelSmall.copyWith(
                        color: post.categoryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    post.timeAgo,
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                post.title,
                style: AppTypography.titleLarge.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  if (post.avatarAsset != null)
                    ClipOval(
                      child: Image.asset(
                        post.avatarAsset!,
                        width: 28,
                        height: 28,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            CircleAvatar(
                              radius: 14,
                              backgroundColor: post.categoryBg,
                              child: Icon(
                                post.isDoctor
                                    ? Icons.verified_user_rounded
                                    : Icons.favorite_rounded,
                                size: 16,
                                color: post.categoryColor,
                              ),
                            ),
                      ),
                    )
                  else
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: post.categoryBg,
                      child: Icon(
                        post.isDoctor
                            ? Icons.verified_user_rounded
                            : Icons.favorite_rounded,
                        size: 16,
                        color: post.categoryColor,
                      ),
                    ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    post.authorName,
                    style: AppTypography.titleSmall.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    '• ${post.authorRole}',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                post.excerpt,
                style: AppTypography.bodyMedium.copyWith(height: 1.5),
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: AppSpacing.roundedMd,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.groups_outlined,
                      size: 18,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Full community discussions, comments, and post creation are coming soon.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Community Health Insights',
                    style: AppTypography.titleLarge.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    'Doctor-curated health guidance & donor awareness',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: onViewAll,
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                foregroundColor: AppColors.primary,
              ),
              child: const Text('View all'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),

        // Two Health Post Cards
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _kSampleHealthPosts.length,
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final post = _kSampleHealthPosts[index];
            return AppCard(
              onTap: () => _showPostDetailModal(context, post),
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Metadata Row: Category badge + Time
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: post.categoryBg,
                          borderRadius: AppSpacing.roundedSm,
                        ),
                        child: Text(
                          post.category,
                          style: AppTypography.labelSmall.copyWith(
                            color: post.categoryColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Text(
                          post.timeAgo,
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.textMuted,
                            fontSize: 11,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // Post Title
                  Text(
                    post.title,
                    style: AppTypography.titleSmall.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),

                  // Excerpt
                  Text(
                    post.excerpt,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Author & Engagement Row
                  Row(
                    children: [
                      if (post.avatarAsset != null) ...[
                        ClipOval(
                          child: Image.asset(
                            post.avatarAsset!,
                            width: 18,
                            height: 18,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Icon(
                              post.isDoctor
                                  ? Icons.verified_user_rounded
                                  : Icons.favorite_rounded,
                              size: 15,
                              color: post.categoryColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                      ] else ...[
                        Icon(
                          post.isDoctor
                              ? Icons.verified_user_rounded
                              : Icons.favorite_rounded,
                          size: 15,
                          color: post.categoryColor,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                      ],
                      Expanded(
                        child: Text(
                          post.authorName,
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.thumb_up_alt_outlined,
                            size: 13,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${post.helpfulCount}',
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          const Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 13,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${post.commentCount}',
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

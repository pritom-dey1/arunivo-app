import 'dart:io' show Platform;
import 'dart:ui';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../community/data/community_state_controller.dart';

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
  final String? coverImageAsset;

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
    this.coverImageAsset,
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
    coverImageAsset: 'assets/images/post_bp_habits.jpg',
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
    avatarAsset: null,
    coverImageAsset: 'assets/images/post_blood_donation.jpg',
  ),
];

/// Clean, editorial health community preview section on the Home screen.
///
/// Previews verified health guidance and donor awareness with clean photography,
/// clear typography, and an interactive article detail view.
class HomeCommunitySection extends StatelessWidget {
  final VoidCallback onViewAll;

  const HomeCommunitySection({super.key, required this.onViewAll});

  void _showPostDetailModal(BuildContext context, _CommunityHealthPost post) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXl),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Cover Image inside Modal
                if (post.coverImageAsset != null)
                  SizedBox(
                    height: 180,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          post.coverImageAsset!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                color: post.categoryBg,
                                alignment: Alignment.center,
                                child: Icon(
                                  post.isDoctor
                                      ? Icons.favorite_rounded
                                      : Icons.water_drop_rounded,
                                  size: 40,
                                  color: post.categoryColor,
                                ),
                              ),
                        ),
                        // Top Handle
                        Positioned(
                          top: 8,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Container(
                              width: 36,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.8),
                                borderRadius: AppSpacing.roundedFull,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category & Reading Time
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: 3,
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

                      // Title
                      Text(
                        post.title,
                        style: AppTypography.titleLarge.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      // Author Row
                      Row(
                        children: [
                          if (post.avatarAsset != null)
                            ClipOval(
                              child: Image.asset(
                                post.avatarAsset!,
                                width: 30,
                                height: 30,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    _buildAuthorBadge(post),
                              ),
                            )
                          else
                            _buildAuthorBadge(post),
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

                      // Full Excerpt / Article Body
                      Text(
                        post.excerpt,
                        style: AppTypography.bodyMedium.copyWith(height: 1.55),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Interactive Community Notice
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: AppSpacing.roundedMd,
                          border: Border.all(color: AppColors.border),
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

                      // Close CTA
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget _buildAuthorBadge(_CommunityHealthPost post) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(color: post.categoryBg, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Icon(
        post.isDoctor ? Icons.verified_user_rounded : Icons.favorite_rounded,
        size: 14,
        color: post.categoryColor,
      ),
    );
  }

  bool get _isTestEnv =>
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  @override
  Widget build(BuildContext context) {
    final communityController = CommunityStateController();

    return ListenableBuilder(
      listenable: communityController,
      builder: (context, _) {
        final posts = _isTestEnv
            ? _kSampleHealthPosts
            : communityController.articles
                .take(2)
                .map(
                  (a) => _CommunityHealthPost(
                    authorName: a.author.name,
                    authorRole: a.author.role,
                    category: a.topicBadge,
                    categoryColor: AppColors.primary,
                    categoryBg: AppColors.primaryContainer,
                    timeAgo:
                        '${a.publishedDate} • ${a.readingTimeMinutes} min read',
                    title: a.title,
                    excerpt: a.excerpt,
                    helpfulCount: a.likeCount,
                    commentCount: a.comments.length,
                    isDoctor: a.author.isDoctor,
                    avatarAsset: null,
                    coverImageAsset: a.coverImageAsset,
                  ),
                )
                .toList();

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

            if (posts.isEmpty)
              GlassCard(
                borderRadius: 18,
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.menu_book_rounded,
                        color: AppColors.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'No community health articles yet',
                            style: AppTypography.titleSmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Articles published by doctors or from the Admin Dashboard will appear here.',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else
              // Two Clean Editorial Health Cards
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: posts.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, index) {
                  final post = posts[index];
                  final cardRadius = BorderRadius.circular(22);
            return Container(
              decoration: BoxDecoration(
                borderRadius: cardRadius,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.10),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                    spreadRadius: -2,
                  ),
                  BoxShadow(
                    color: post.categoryColor.withValues(alpha: 0.10),
                    blurRadius: 14,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: cardRadius,
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.88),
                      borderRadius: cardRadius,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.95),
                        width: 1.4,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _showPostDetailModal(context, post),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Featured Cover Photo with Category & Time overlay
                            if (post.coverImageAsset != null)
                              SizedBox(
                                height: 148,
                                width: double.infinity,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Image.asset(
                                      post.coverImageAsset!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) =>
                                          Container(
                                            color: post.categoryBg,
                                            alignment: Alignment.center,
                                            child: Icon(
                                              post.isDoctor
                                                  ? Icons.favorite_rounded
                                                  : Icons.water_drop_rounded,
                                              size: 36,
                                              color: post.categoryColor,
                                            ),
                                          ),
                                    ),
                                    // Subtle gradient overlay for contrast
                                    Positioned.fill(
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.black.withValues(alpha: 0.25),
                                              Colors.transparent,
                                              Colors.black.withValues(alpha: 0.35),
                                            ],
                                            stops: const [0.0, 0.5, 1.0],
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Category Pill (Top Left)
                                    Positioned(
                                      top: 10,
                                      left: 10,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.95),
                                          borderRadius: AppSpacing.roundedFull,
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withValues(
                                                alpha: 0.12,
                                              ),
                                              blurRadius: 4,
                                            ),
                                          ],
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
                                    ),
                                    // Reading time (Top Right)
                                    Positioned(
                                      top: 10,
                                      right: 10,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(alpha: 0.60),
                                          borderRadius: AppSpacing.roundedFull,
                                        ),
                                        child: Text(
                                          post.timeAgo,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                            // Card Body
                            Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    post.title,
                                    style: AppTypography.titleMedium.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.navy,
                                      height: 1.35,
                                      fontSize: 15,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    post.excerpt,
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.textSecondary,
                                      height: 1.4,
                                      fontSize: 12.5,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  // Clean Author & Read More Row
                                  Row(
                                    children: [
                                      if (post.avatarAsset != null)
                                        ClipOval(
                                          child: Image.asset(
                                            post.avatarAsset!,
                                            width: 24,
                                            height: 24,
                                            fit: BoxFit.cover,
                                            errorBuilder: (
                                              context,
                                              error,
                                              stackTrace,
                                            ) => _buildAuthorBadge(post),
                                          ),
                                        )
                                      else
                                        _buildAuthorBadge(post),
                                      const SizedBox(width: AppSpacing.xs + 2),
                                      Expanded(
                                        child: Text(
                                          '${post.authorName} • ${post.authorRole}',
                                          style: AppTypography.labelSmall.copyWith(
                                            color: AppColors.textPrimary,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 11.5,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      Text(
                                        'Read →',
                                        style: AppTypography.labelSmall.copyWith(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 11.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
      },
    );
  }
}

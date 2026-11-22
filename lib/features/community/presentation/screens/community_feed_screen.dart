import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_search_field.dart';
import '../../../home/presentation/widgets/home_header.dart';
import '../../data/community_state_controller.dart';
import '../../data/models/community_article_model.dart';
import '../widgets/article_card.dart';
import 'article_detail_screen.dart';

/// Arunivo Community Feed Screen.
///
/// An editorial healthcare publication experience connecting patients and readers
/// with verified health guidance, doctor-authored articles, and donor solidarity stories.
class CommunityFeedScreen extends StatefulWidget {
  const CommunityFeedScreen({super.key});

  @override
  State<CommunityFeedScreen> createState() => _CommunityFeedScreenState();
}

class _CommunityFeedScreenState extends State<CommunityFeedScreen>
    with SingleTickerProviderStateMixin {
  late final CommunityStateController _controller;
  final TextEditingController _searchController = TextEditingController();
  CommunityTopic _selectedTopic = CommunityTopic.all;
  String _searchQuery = '';

  late final AnimationController _entranceController;
  late final Animation<double> _introFade;
  late final Animation<Offset> _introSlide;
  late final Animation<double> _controlsFade;
  late final Animation<Offset> _controlsSlide;
  late final Animation<double> _listFade;
  late final Animation<Offset> _listSlide;

  @override
  void initState() {
    super.initState();
    _controller = CommunityStateController();
    _controller.addListener(_onStateChange);

    // Coordinated entrance animations matching DoctorListingScreen and BloodSupportScreen
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _introFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );
    _introSlide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.0, 0.45, curve: Curves.easeOutCubic),
          ),
        );

    _controlsFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.20, 0.65, curve: Curves.easeOut),
    );
    _controlsSlide =
        Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.20, 0.65, curve: Curves.easeOutCubic),
          ),
        );

    _listFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.40, 1.0, curve: Curves.easeOut),
    );
    _listSlide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.40, 1.0, curve: Curves.easeOutCubic),
          ),
        );

    final isTest = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
    if (isTest) {
      _entranceController.value = 1.0;
    } else {
      _entranceController.forward();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onStateChange);
    _searchController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) setState(() {});
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });
  }

  void _onTopicSelected(CommunityTopic topic) {
    setState(() {
      _selectedTopic = topic;
    });
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _selectedTopic = CommunityTopic.all;
    });
  }

  void _openArticleDetail(String articleId, {bool scrollToComments = false}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ArticleDetailScreen(
          articleId: articleId,
          initialScrollToComments: scrollToComments,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredArticles = _controller.getFilteredArticles(
      query: _searchQuery,
      topic: _selectedTopic,
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Stack(
            children: [
              // Ambient glowing background orbs for real-time frosted glass refraction
              Positioned(
                top: 60,
                right: -50,
                child: IgnorePointer(
                  child: Container(
                    width: 270,
                    height: 270,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.secondary.withValues(alpha: 0.15),
                          AppColors.secondary.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 360,
                left: -70,
                child: IgnorePointer(
                  child: Container(
                    width: 290,
                    height: 290,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.primary.withValues(alpha: 0.13),
                          AppColors.primary.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 120,
                right: -60,
                child: IgnorePointer(
                  child: Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFF0D9488).withValues(alpha: 0.11),
                          const Color(0xFF0D9488).withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Scrollable Feed Content with Pull-to-Refresh
              RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () => _controller.loadFromDatabase(),
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  slivers: [
                  // Space below the floating pill header
                  SliverToBoxAdapter(
                    child: Builder(
                      builder: (context) {
                        final topPadding = MediaQuery.paddingOf(context).top;
                        return SizedBox(height: topPadding + 80.0);
                      },
                    ),
                  ),

                  // A. Compact Introduction
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.xs,
                        AppSpacing.lg,
                        AppSpacing.md,
                      ),
                      child: FadeTransition(
                        opacity: _introFade,
                        child: SlideTransition(
                          position: _introSlide,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Eyebrow + Demo tag
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'ARUNIVO COMMUNITY',
                                    style: AppTypography.labelSmall.copyWith(
                                      color: AppColors.secondaryDark,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.82),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.95),
                                        width: 1.0,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF1E293B)
                                              .withValues(alpha: 0.04),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      'Prototype preview',
                                      style: AppTypography.bodySmall.copyWith(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),

                              // Heading
                              Text(
                                'Health knowledge, thoughtfully shared.',
                                style: AppTypography.headlineMedium.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.navy,
                                  height: 1.25,
                                ),
                              ),
                              const SizedBox(height: 6),

                              // Supporting text
                              Text(
                                'Explore health stories and practical information from doctors and the Arunivo team.',
                                style: AppTypography.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // B. Search Bar
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      child: FadeTransition(
                        opacity: _controlsFade,
                        child: SlideTransition(
                          position: _controlsSlide,
                          child: AppSearchField(
                            controller: _searchController,
                            hintText: 'Search articles or health topics',
                            onChanged: _onSearchChanged,
                            onClear: () => _onSearchChanged(''),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppSpacing.md),
                  ),

                  // C. Topic Filter Chips
                  SliverToBoxAdapter(
                    child: FadeTransition(
                      opacity: _controlsFade,
                      child: SlideTransition(
                        position: _controlsSlide,
                        child: SizedBox(
                          height: 40,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                            ),
                            itemCount: CommunityTopic.values.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(width: AppSpacing.sm),
                            itemBuilder: (context, index) {
                              final topic = CommunityTopic.values[index];
                              final isSelected = _selectedTopic == topic;

                              return InkWell(
                                onTap: () => _onTopicSelected(topic),
                                borderRadius: BorderRadius.circular(20),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.md,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.navy
                                        : Colors.white.withValues(alpha: 0.82),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.navy
                                          : Colors.white.withValues(alpha: 0.95),
                                      width: 1.2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: isSelected
                                            ? AppColors.navy
                                                .withValues(alpha: 0.18)
                                            : const Color(0xFF1E293B)
                                                .withValues(alpha: 0.05),
                                        blurRadius: isSelected ? 8 : 10,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    topic.label,
                                    style: AppTypography.labelMedium.copyWith(
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.textSecondary,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppSpacing.lg),
                  ),

                  // D. Loading Preview State
                  if (_controller.isLoading) ...[
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(color: AppColors.primary),
                            SizedBox(height: AppSpacing.md),
                            Text('Loading health journal articles...'),
                          ],
                        ),
                      ),
                    ),
                  ]
                  // Error Preview State
                  else if (_controller.errorMessage != null) ...[
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: AppEmptyState(
                          icon: Icons.error_outline_rounded,
                          title: 'Unable to Load Articles',
                          description: _controller.errorMessage!,
                          actionLabel: 'Retry',
                          onAction: () => _controller.simulateError(null),
                        ),
                      ),
                    ),
                  ]
                  // Empty Search / Filter Results State
                  else if (filteredArticles.isEmpty) ...[
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: FadeTransition(
                          opacity: _listFade,
                          child: SlideTransition(
                            position: _listSlide,
                            child: AppEmptyState(
                              icon: Icons.search_off_rounded,
                              title: 'No Matching Articles',
                              description:
                                  'We couldn\'t find any articles matching "${_searchQuery.isNotEmpty ? _searchQuery : _selectedTopic.label}".',
                              actionLabel: 'Reset Filters',
                              onAction: _clearFilters,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ]
                  // Populated Article Feed
                  else ...[
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final article = filteredArticles[index];
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.lg,
                            ),
                            child: FadeTransition(
                              opacity: _listFade,
                              child: SlideTransition(
                                position: _listSlide,
                                child: ArticleCard(
                                  article: article,
                                  onArticleTap: () =>
                                      _openArticleDetail(article.id),
                                  onCommentTap: () => _openArticleDetail(
                                    article.id,
                                    scrollToComments: true,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }, childCount: filteredArticles.length),
                      ),
                    ),
                  ],

                  // Space above bottom navigation bar
                  const SliverToBoxAdapter(child: SizedBox(height: 100.0)),
                ],
              ),
              ),

              // Floating Pill Header (Preserved global navigation element)
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(bottom: false, child: HomeHeader()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

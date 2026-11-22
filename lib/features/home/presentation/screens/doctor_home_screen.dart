import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../appointments/data/appointments_state_controller.dart';
import '../../../community/data/community_state_controller.dart';
import '../../../community/presentation/screens/article_detail_screen.dart';
import '../../../community/presentation/widgets/article_card.dart';
import '../widgets/doctor_create_post_card.dart';
import '../widgets/doctor_home_hero_section.dart';
import '../widgets/home_header.dart';

/// Doctor Home Screen: A Facebook-style community & clinical guidance feed.
///
/// Features:
/// - Warm, clean Hero section mentioning the doctor's name.
/// - Interactive Facebook-style post composer card to author community articles.
/// - Full interactive community health feed with live likes, comments, and sharing.
/// - Zero patient-appointment options and zero blood coordination widgets.
class DoctorHomeScreen extends StatefulWidget {
  final bool? enableAmbientAnimation;

  const DoctorHomeScreen({
    super.key,
    this.enableAmbientAnimation,
  });

  @override
  State<DoctorHomeScreen> createState() => _DoctorHomeScreenState();
}

class _DoctorHomeScreenState extends State<DoctorHomeScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _ambientController;

  late final Animation<double> _heroFade;
  late final Animation<Offset> _heroSlide;

  late final Animation<double> _composerFade;
  late final Animation<Offset> _composerSlide;

  late final Animation<double> _feedFade;
  late final Animation<Offset> _feedSlide;

  final _communityController = CommunityStateController();

  @override
  void initState() {
    super.initState();

    // 1. Entrance animation sequence (650ms)
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _heroFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );
    _heroSlide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.0, 0.45, curve: Curves.easeOutCubic),
          ),
        );

    _composerFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.30, 0.70, curve: Curves.easeOut),
    );
    _composerSlide =
        Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.30, 0.70, curve: Curves.easeOutCubic),
          ),
        );

    _feedFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.50, 1.0, curve: Curves.easeOut),
    );
    _feedSlide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.50, 1.0, curve: Curves.easeOutCubic),
          ),
        );

    // 2. Ambient floating animation
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    );

    final isTest = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
    final shouldLoop = widget.enableAmbientAnimation ?? !isTest;
    if (shouldLoop) {
      _ambientController.repeat(reverse: true);
    }

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.of(context).disableAnimations;
    if (disableAnimations) {
      _entranceController.value = 1.0;
      _ambientController.stop();
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Stack(
            children: [
              // Ambient glowing background orbs
              Positioned(
                top: 40,
                right: -60,
                child: IgnorePointer(
                  child: Container(
                    width: 260,
                    height: 260,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.primary.withValues(alpha: 0.14),
                          AppColors.primary.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 520,
                left: -70,
                child: IgnorePointer(
                  child: Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.primaryDark.withValues(alpha: 0.08),
                          AppColors.primaryDark.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Main Doctor Home Feed (Facebook style) with Pull-to-Refresh
              RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () async {
                  await Future.wait([
                    _communityController.loadFromDatabase(),
                    AppointmentsStateController().loadFromDatabase(),
                  ]);
                },
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  slivers: [
                  // Spacing under top floating header
                  SliverToBoxAdapter(
                    child: Builder(
                      builder: (context) {
                        final topPadding = MediaQuery.paddingOf(context).top;
                        return SizedBox(height: topPadding + 80.0);
                      },
                    ),
                  ),

                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      0,
                      AppSpacing.lg,
                      36.0,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        // 1. Doctor Hero Section (Name & Greeting, no queue stats, no blood)
                        AnimatedBuilder(
                          animation: _ambientController,
                          builder: (context, child) {
                            return FadeTransition(
                              opacity: _heroFade,
                              child: SlideTransition(
                                position: _heroSlide,
                                child: DoctorHomeHeroSection(
                                  animationProgress: disableAnimations
                                      ? 0.0
                                      : _ambientController.value,
                                ),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: AppSpacing.md),

                        // 2. Facebook-style "Create Post" Composer Card
                        FadeTransition(
                          opacity: _composerFade,
                          child: SlideTransition(
                            position: _composerSlide,
                            child: const DoctorCreatePostCard(),
                          ),
                        ),

                        const SizedBox(height: AppSpacing.xl),

                        // 3. Community Feed Header
                        FadeTransition(
                          opacity: _feedFade,
                          child: SlideTransition(
                            position: _feedSlide,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.dynamic_feed_rounded,
                                      color: AppColors.primary,
                                      size: 20,
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    Text(
                                      'Community Health Feed',
                                      style: AppTypography.titleMedium.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.navy,
                                      ),
                                    ),
                                  ],
                                ),
                                ListenableBuilder(
                                  listenable: _communityController,
                                  builder: (context, _) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryContainer,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        '${_communityController.articles.length} Posts',
                                        style: AppTypography.labelSmall.copyWith(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 10,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: AppSpacing.md),

                        // 4. Reactive List of Community Post Cards (Facebook feed)
                        ListenableBuilder(
                          listenable: _communityController,
                          builder: (context, _) {
                            final articles = _communityController.articles;

                            if (articles.isEmpty) {
                              return FadeTransition(
                                opacity: _feedFade,
                                child: SlideTransition(
                                  position: _feedSlide,
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(AppSpacing.xl),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: AppColors.borderLight,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        const Icon(
                                          Icons.article_outlined,
                                          size: 40,
                                          color: AppColors.primary,
                                        ),
                                        const SizedBox(height: AppSpacing.sm),
                                        Text(
                                          'No community posts published yet',
                                          style:
                                              AppTypography.titleSmall.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.navy,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Share your first clinical guidance or publish from the Admin Dashboard.',
                                          textAlign: TextAlign.center,
                                          style:
                                              AppTypography.bodySmall.copyWith(
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }

                            return FadeTransition(
                              opacity: _feedFade,
                              child: SlideTransition(
                                position: _feedSlide,
                                child: ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  padding: EdgeInsets.zero,
                                  itemCount: articles.length,
                                  separatorBuilder: (context, index) =>
                                      const SizedBox(height: AppSpacing.md),
                                  itemBuilder: (context, index) {
                                    final article = articles[index];
                                    return ArticleCard(
                                      article: article,
                                      onArticleTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                ArticleDetailScreen(
                                              articleId: article.id,
                                            ),
                                          ),
                                        );
                                      },
                                      onCommentTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                ArticleDetailScreen(
                                              articleId: article.id,
                                              initialScrollToComments: true,
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      ]),
                    ),
                  ),
                ],
              ),
              ),

              // Pinned Floating Top Header (Profile avatar opens Doctor Dashboard)
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  bottom: false,
                  child: HomeHeader(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

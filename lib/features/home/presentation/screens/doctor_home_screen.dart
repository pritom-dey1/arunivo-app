import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../widgets/doctor_consultations_section.dart';
import '../widgets/doctor_home_hero_section.dart';
import '../widgets/doctor_practice_tools_section.dart';
import '../widgets/home_blood_section.dart';
import '../widgets/home_community_section.dart';
import '../widgets/home_header.dart';

/// Doctor-specific Home screen tailored for medical practitioners.
///
/// Eliminates patient-oriented doctor appointment booking widgets (such as
/// "Find Doctor" or "Top Doctors") and replaces them with clinical practice summaries,
/// today's patient consultation queue, clinical tools, and emergency blood coordination.
class DoctorHomeScreen extends StatefulWidget {
  final VoidCallback onNavigateToBlood;
  final VoidCallback? onNavigateToCommunity;
  final bool? enableAmbientAnimation;

  const DoctorHomeScreen({
    super.key,
    required this.onNavigateToBlood,
    this.onNavigateToCommunity,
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

  late final Animation<double> _queueFade;
  late final Animation<Offset> _queueSlide;

  late final Animation<double> _toolsFade;
  late final Animation<Offset> _toolsSlide;

  late final Animation<double> _bloodFade;
  late final Animation<Offset> _bloodSlide;

  late final Animation<double> _communityFade;
  late final Animation<Offset> _communitySlide;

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
      curve: const Interval(0.0, 0.40, curve: Curves.easeOut),
    );
    _heroSlide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.0, 0.40, curve: Curves.easeOutCubic),
          ),
        );

    _queueFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.20, 0.60, curve: Curves.easeOut),
    );
    _queueSlide =
        Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.20, 0.60, curve: Curves.easeOutCubic),
          ),
        );

    _toolsFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.40, 0.75, curve: Curves.easeOut),
    );
    _toolsSlide =
        Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.40, 0.75, curve: Curves.easeOutCubic),
          ),
        );

    _bloodFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.55, 0.90, curve: Curves.easeOut),
    );
    _bloodSlide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.55, 0.90, curve: Curves.easeOutCubic),
          ),
        );

    _communityFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.70, 1.0, curve: Curves.easeOut),
    );
    _communitySlide =
        Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.70, 1.0, curve: Curves.easeOutCubic),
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
              // Ambient atmospheric glowing background orbs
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
                          AppColors.bloodRed.withValues(alpha: 0.09),
                          AppColors.bloodRed.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Main Doctor Home Content
              CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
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
                      24.0,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        // Doctor Hero Section
                        AnimatedBuilder(
                          animation: _ambientController,
                          builder: (context, child) {
                            return FadeTransition(
                              opacity: _heroFade,
                              child: SlideTransition(
                                position: _heroSlide,
                                child: DoctorHomeHeroSection(
                                  onOpenBlood: widget.onNavigateToBlood,
                                  animationProgress: disableAnimations
                                      ? 0.0
                                      : _ambientController.value,
                                ),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: AppSpacing.md),

                        // Today's Patient Consultations Queue
                        FadeTransition(
                          opacity: _queueFade,
                          child: SlideTransition(
                            position: _queueSlide,
                            child: const DoctorConsultationsSection(),
                          ),
                        ),

                        const SizedBox(height: AppSpacing.md),

                        // Clinical Practice Tools
                        FadeTransition(
                          opacity: _toolsFade,
                          child: SlideTransition(
                            position: _toolsSlide,
                            child: const DoctorPracticeToolsSection(),
                          ),
                        ),

                        const SizedBox(height: AppSpacing.md),

                        // Voluntary Blood-Support Highlight
                        FadeTransition(
                          opacity: _bloodFade,
                          child: SlideTransition(
                            position: _bloodSlide,
                            child: HomeBloodSection(
                              onOpenBlood: widget.onNavigateToBlood,
                            ),
                          ),
                        ),

                        const SizedBox(height: AppSpacing.md),

                        // Community Health Guidance & Clinical Articles Preview
                        FadeTransition(
                          opacity: _communityFade,
                          child: SlideTransition(
                            position: _communitySlide,
                            child: HomeCommunitySection(
                              onViewAll: widget.onNavigateToCommunity ?? () {},
                            ),
                          ),
                        ),
                      ]),
                    ),
                  ),
                ],
              ),

              // Pinned Floating Header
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


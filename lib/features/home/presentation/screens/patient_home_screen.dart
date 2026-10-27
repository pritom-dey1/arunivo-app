import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../widgets/home_blood_section.dart';
import '../widgets/home_community_section.dart';
import '../widgets/home_doctors_section.dart';
import '../widgets/home_header.dart';
import '../widgets/home_hero_section.dart';
import '../widgets/home_specialties_section.dart';

/// Fresh, premium, interactive Arunivo Patient Home screen.
///
/// Features coordinated entrance animations, gentle ambient motion on the hero artwork,
/// and clear hierarchy connecting patients to verified doctors, voluntary blood donors,
/// and community health guidance.
class PatientHomeScreen extends StatefulWidget {
  final VoidCallback onNavigateToDoctors;
  final VoidCallback onNavigateToBlood;
  final VoidCallback? onNavigateToCommunity;
  final VoidCallback? onNavigateToAppointments;
  final bool? enableAmbientAnimation;

  const PatientHomeScreen({
    super.key,
    required this.onNavigateToDoctors,
    required this.onNavigateToBlood,
    this.onNavigateToCommunity,
    this.onNavigateToAppointments,
    this.enableAmbientAnimation,
  });

  @override
  State<PatientHomeScreen> createState() => _PatientHomeScreenState();
}

class _PatientHomeScreenState extends State<PatientHomeScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _ambientController;

  // Staggered fade and slide animation curves for smooth entrance
  late final Animation<double> _heroFade;
  late final Animation<Offset> _heroSlide;

  late final Animation<double> _specialtiesFade;
  late final Animation<Offset> _specialtiesSlide;

  late final Animation<double> _doctorsFade;
  late final Animation<Offset> _doctorsSlide;

  late final Animation<double> _bloodFade;
  late final Animation<Offset> _bloodSlide;

  late final Animation<double> _communityFade;
  late final Animation<Offset> _communitySlide;

  @override
  void initState() {
    super.initState();

    // 1. Coordinated entrance sequence (plays once on screen creation)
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

    _specialtiesFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.20, 0.60, curve: Curves.easeOut),
    );
    _specialtiesSlide =
        Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.20, 0.60, curve: Curves.easeOutCubic),
          ),
        );

    _doctorsFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.40, 0.80, curve: Curves.easeOut),
    );
    _doctorsSlide =
        Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.40, 0.80, curve: Curves.easeOutCubic),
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

    // 2. Slow, ambient floating loop for the hero vector illustration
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
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                // Top Header: Official Logo + Profile Avatar with solid white background
                const HomeHeader(),

                // Main Home Content
                Expanded(
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.md,
                          AppSpacing.lg,
                          AppSpacing.xxxl,
                        ),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            // Hero Feature Section with ambient floating animation
                            AnimatedBuilder(
                              animation: _ambientController,
                              builder: (context, child) {
                                return FadeTransition(
                                  opacity: _heroFade,
                                  child: SlideTransition(
                                    position: _heroSlide,
                                    child: HomeHeroSection(
                                      onFindDoctor: widget.onNavigateToDoctors,
                                      onBloodSupport: widget.onNavigateToBlood,
                                      animationProgress: disableAnimations
                                          ? 0.0
                                          : _ambientController.value,
                                    ),
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: AppSpacing.xl),

                            // Specialty Shortcuts
                            FadeTransition(
                              opacity: _specialtiesFade,
                              child: SlideTransition(
                                position: _specialtiesSlide,
                                child: HomeSpecialtiesSection(
                                  onViewAll: widget.onNavigateToDoctors,
                                ),
                              ),
                            ),

                            const SizedBox(height: AppSpacing.xl),

                            // Doctor Discovery Preview
                            FadeTransition(
                              opacity: _doctorsFade,
                              child: SlideTransition(
                                position: _doctorsSlide,
                                child: HomeDoctorsSection(
                                  onViewAll: widget.onNavigateToDoctors,
                                ),
                              ),
                            ),

                            const SizedBox(height: AppSpacing.xl),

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

                            const SizedBox(height: AppSpacing.xl),

                            // Community Health Posts Preview Section
                            FadeTransition(
                              opacity: _communityFade,
                              child: SlideTransition(
                                position: _communitySlide,
                                child: HomeCommunitySection(
                                  onViewAll:
                                      widget.onNavigateToCommunity ?? () {},
                                ),
                              ),
                            ),

                            const SizedBox(height: AppSpacing.xxl),

                            // Responsible Platform Notice Footer
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.sm,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant.withValues(
                                  alpha: 0.5,
                                ),
                                borderRadius: AppSpacing.roundedMd,
                                border: Border.all(
                                  color: AppColors.border.withValues(
                                    alpha: 0.6,
                                  ),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.info_outline_rounded,
                                    size: 14,
                                    color: AppColors.textMuted,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Text(
                                      'Arunivo connects patients, verified doctors, and voluntary blood donors across Bangladesh. It is an independent healthcare directory and appointment facilitator, not an emergency medical responder or pharmacy.',
                                      style: AppTypography.labelSmall.copyWith(
                                        color: AppColors.textMuted,
                                        fontSize: 10.5,
                                        height: 1.45,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                          ]),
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
}

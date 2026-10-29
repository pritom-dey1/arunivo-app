import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../donors/presentation/widgets/donor_onboarding_sheet.dart';
import '../../../donors/presentation/widgets/donor_profile_sheet.dart';
import '../../../home/presentation/widgets/home_header.dart';
import '../../data/blood_state_controller.dart';
import '../../data/models/blood_request_model.dart';
import '../widgets/blood_filter_sheet.dart';
import '../widgets/blood_hero_section.dart';
import '../widgets/blood_request_bottom_sheet.dart';
import '../widgets/blood_request_card.dart';
import '../widgets/donation_offer_bottom_sheet.dart';
import 'donation_tracking_screen.dart';
import 'request_details_screen.dart';

/// Premium, interactive Blood Support screen connecting patients and voluntary
/// blood donors across Bangladesh.
///
/// Integrated seamlessly inside the existing shell with the approved floating
/// HomeHeader and persistent bottom navigation bar.
class BloodSupportScreen extends StatefulWidget {
  const BloodSupportScreen({super.key});

  @override
  State<BloodSupportScreen> createState() => _BloodSupportScreenState();
}

class _BloodSupportScreenState extends State<BloodSupportScreen>
    with SingleTickerProviderStateMixin {
  late final BloodStateController _controller;

  // Filter state
  BloodFilterCriteria _filterCriteria = const BloodFilterCriteria();
  int _activeFeedTab = 0; // 0 = All requests, 1 = My requests

  late final AnimationController _entranceController;
  late final Animation<double> _heroFade;
  late final Animation<Offset> _heroSlide;
  late final Animation<double> _controlsFade;
  late final Animation<Offset> _controlsSlide;
  late final Animation<double> _listFade;
  late final Animation<Offset> _listSlide;

  @override
  void initState() {
    super.initState();
    _controller = BloodStateController();
    _controller.addListener(_onStateChange);

    // Coordinated entrance animations matching DoctorListingScreen
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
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
    _entranceController.dispose();
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) setState(() {});
  }

  bool get _hasActiveFilters => _filterCriteria.hasActiveFilters;

  void _resetFilters() {
    setState(() {
      _filterCriteria = const BloodFilterCriteria();
    });
  }

  Future<void> _openFilterSheet() async {
    final updated = await BloodFilterSheet.show(
      context,
      initialFilters: _filterCriteria,
    );
    if (updated != null) {
      setState(() => _filterCriteria = updated);
    }
  }

  List<BloodRequestModel> _getFilteredRequests() {
    return _controller.requests.where((r) {
      // Feed tab filter: My requests vs All
      if (_activeFeedTab == 1 && !r.isCreatedByCurrentUser) {
        return false;
      }

      // Blood group filter
      if (_filterCriteria.bloodGroup != null &&
          r.bloodGroup != _filterCriteria.bloodGroup) {
        return false;
      }

      // District filter
      if (_filterCriteria.district != null &&
          r.district != _filterCriteria.district) {
        return false;
      }

      // Urgency filter
      if (_filterCriteria.urgency != null &&
          r.urgency != _filterCriteria.urgency) {
        return false;
      }

      return true;
    }).toList();
  }

  void _handleFindBlood() async {
    final result = await BloodRequestBottomSheet.show(context);
    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Demo request created. Pending review.'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }

  void _handleBecomeDonor() {
    if (_controller.hasDonorProfile) {
      DonorProfileSheet.show(context);
    } else {
      DonorOnboardingBottomSheet.show(context);
    }
  }

  void _handleDonateOnCard(BloodRequestModel request) {
    final userOffer = _controller.getOfferForRequest(request.id);
    if (userOffer != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              DonationTrackingScreen(request: request, offer: userOffer),
        ),
      );
      return;
    }

    if (!_controller.hasDonorProfile) {
      // Step A: Complete onboarding, then proceed directly to offer
      DonorOnboardingBottomSheet.show(
        context,
        onCompleted: () {
          DonationOfferBottomSheet.show(context, request: request);
        },
      );
    } else {
      // Step B: Proceed to offer directly
      DonationOfferBottomSheet.show(context, request: request);
    }
  }

  @override
  Widget build(BuildContext context) {
    final requests = _getFilteredRequests();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Stack(
            children: [
              // Scrollable Main Content
              CustomScrollView(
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

                  // 1. Mobile-Native Hero Section
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      child: FadeTransition(
                        opacity: _heroFade,
                        child: SlideTransition(
                          position: _heroSlide,
                          child: BloodHeroSection(
                            onFindBlood: _handleFindBlood,
                            onBecomeDonor: _handleBecomeDonor,
                            hasDonorProfile: _controller.hasDonorProfile,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppSpacing.lg),
                  ),

                  // 2. Feed Section Heading & Tab Switcher
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      child: FadeTransition(
                        opacity: _controlsFade,
                        child: SlideTransition(
                          position: _controlsSlide,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Blood requests',
                                          style: AppTypography.headlineSmall
                                              .copyWith(
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.navy,
                                              ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Explore requests and offer support.',
                                          style: AppTypography.bodySmall
                                              .copyWith(
                                                color: AppColors.textSecondary,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Real Filter Trigger Button matching DoctorFilterSheet trigger
                                  Semantics(
                                    button: true,
                                    label: 'Filter blood requests',
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(14),
                                        onTap: _openFilterSheet,
                                        child: AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 200,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 7,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                _filterCriteria.hasActiveFilters
                                                ? AppColors.primaryContainer
                                                : Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                            border: Border.all(
                                              color:
                                                  _filterCriteria
                                                      .hasActiveFilters
                                                  ? AppColors.primary
                                                  : AppColors.border,
                                              width: 1.2,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(0xFF0F172A)
                                                    .withValues(alpha: 0.04),
                                                blurRadius: 8,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.tune_rounded,
                                                size: 15,
                                                color:
                                                    _filterCriteria
                                                        .hasActiveFilters
                                                    ? AppColors.primary
                                                    : AppColors.navy,
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                'Filter',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      _filterCriteria
                                                          .hasActiveFilters
                                                      ? AppColors.primary
                                                      : AppColors.navy,
                                                ),
                                              ),
                                              if (_filterCriteria
                                                  .hasActiveFilters) ...[
                                                const SizedBox(width: 5),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 5,
                                                        vertical: 1,
                                                      ),
                                                  decoration:
                                                      const BoxDecoration(
                                                        color:
                                                            AppColors.primary,
                                                        shape: BoxShape.circle,
                                                      ),
                                                  child: Text(
                                                    '${_filterCriteria.activeFilterCount}',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: AppSpacing.md),

                              // Feed Tabs: "All requests" vs "My requests"
                              Container(
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.all(3),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _buildFeedTab(
                                        label: 'All requests',
                                        count: _controller.requests.length,
                                        isSelected: _activeFeedTab == 0,
                                        onTap: () =>
                                            setState(() => _activeFeedTab = 0),
                                      ),
                                    ),
                                    Expanded(
                                      child: _buildFeedTab(
                                        label: 'My requests',
                                        count: _controller.requests
                                            .where(
                                              (r) => r.isCreatedByCurrentUser,
                                            )
                                            .length,
                                        isSelected: _activeFeedTab == 1,
                                        onTap: () =>
                                            setState(() => _activeFeedTab = 1),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Active Removable Filter Tags (shown when filters are applied)
                              if (_filterCriteria.hasActiveFilters) ...[
                                const SizedBox(height: AppSpacing.sm),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    if (_filterCriteria.bloodGroup != null)
                                      _buildRemovableTag(
                                        label:
                                            'Group: ${_filterCriteria.bloodGroup}',
                                        onRemove: () => setState(
                                          () => _filterCriteria =
                                              _filterCriteria.copyWith(
                                                bloodGroup: () => null,
                                              ),
                                        ),
                                      ),
                                    if (_filterCriteria.district != null)
                                      _buildRemovableTag(
                                        label: _filterCriteria.district!,
                                        onRemove: () => setState(
                                          () => _filterCriteria =
                                              _filterCriteria.copyWith(
                                                district: () => null,
                                              ),
                                        ),
                                      ),
                                    if (_filterCriteria.urgency != null)
                                      _buildRemovableTag(
                                        label:
                                            _filterCriteria.urgency ==
                                                BloodUrgencyLevel.urgent
                                            ? 'Urgent only'
                                            : 'Standard',
                                        onRemove: () => setState(
                                          () => _filterCriteria =
                                              _filterCriteria.copyWith(
                                                urgency: () => null,
                                              ),
                                        ),
                                      ),
                                    ActionChip(
                                      label: const Text(
                                        'Clear All',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.error,
                                        ),
                                      ),
                                      onPressed: _resetFilters,
                                      backgroundColor: AppColors.errorContainer,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        side: BorderSide.none,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppSpacing.md),
                  ),

                  // 3. Feed Items or Edge States
                  if (requests.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xxl),
                        child: FadeTransition(
                          opacity: _listFade,
                          child: SlideTransition(
                            position: _listSlide,
                            child: AppEmptyState(
                              icon: Icons.search_off_rounded,
                              title: _activeFeedTab == 1
                                  ? 'No requests created by you'
                                  : 'No matching blood requests',
                              description: _activeFeedTab == 1
                                  ? 'You have not created any demo blood requests yet. Tap "Find blood" above to create one.'
                                  : 'Try adjusting your blood group or district filter to view more requests.',
                              actionLabel: _hasActiveFilters
                                  ? 'Clear filters'
                                  : null,
                              onAction: _hasActiveFilters
                                  ? _resetFilters
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        0,
                        AppSpacing.lg,
                        100.0,
                      ),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final req = requests[index];
                          final hasOffered =
                              _controller.getOfferForRequest(req.id) != null;
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.md,
                            ),
                            child: FadeTransition(
                              opacity: _listFade,
                              child: SlideTransition(
                                position: _listSlide,
                                child: BloodRequestCard(
                                  request: req,
                                  hasOffered: hasOffered,
                                  onDonate: () => _handleDonateOnCard(req),
                                  onViewDetails: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            RequestDetailsScreen(
                                              requestId: req.id,
                                            ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          );
                        }, childCount: requests.length),
                      ),
                    ),
                ],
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

  Widget _buildFeedTab({
    required String label,
    required int count,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? AppColors.navy : AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primaryContainer
                    : AppColors.surfaceHover,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Removable active filter tag chip.
  Widget _buildRemovableTag({
    required String label,
    required VoidCallback onRemove,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 4, 6, 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: onRemove,
            borderRadius: BorderRadius.circular(10),
            child: const Icon(
              Icons.close_rounded,
              size: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

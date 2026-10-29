import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../donors/presentation/widgets/donor_onboarding_sheet.dart';
import '../../../donors/presentation/widgets/donor_profile_edit_sheet.dart';
import '../../../donors/presentation/widgets/donor_profile_sheet.dart';
import '../../../home/presentation/widgets/home_header.dart';
import '../../data/blood_state_controller.dart';
import '../../data/models/blood_request_model.dart';
import '../widgets/blood_filter_sheet.dart';
import '../widgets/blood_hero_section.dart';
import '../widgets/blood_request_bottom_sheet.dart';
import '../widgets/blood_request_card.dart';
import '../widgets/donation_history_card.dart';
import '../widgets/donation_offer_bottom_sheet.dart';
import 'donation_tracking_screen.dart';
import 'request_details_screen.dart';

/// Ultra-Premium Blood Support screen featuring frosted glass styling,
/// segmented tabs for Requests, Donor Profile, and verified Donation History.
class BloodSupportScreen extends StatefulWidget {
  const BloodSupportScreen({super.key});

  @override
  State<BloodSupportScreen> createState() => _BloodSupportScreenState();
}

class _BloodSupportScreenState extends State<BloodSupportScreen>
    with SingleTickerProviderStateMixin {
  late final BloodStateController _controller;

  // Primary section tab: 0 = Requests, 1 = Donor Profile, 2 = Donation History
  int _activeMainSectionTab = 0;

  // Filter state for Requests tab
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
      if (_activeFeedTab == 1 && !r.isCreatedByCurrentUser) {
        return false;
      }
      if (_filterCriteria.bloodGroup != null &&
          r.bloodGroup != _filterCriteria.bloodGroup) {
        return false;
      }
      if (_filterCriteria.district != null &&
          r.district != _filterCriteria.district) {
        return false;
      }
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
      DonorOnboardingBottomSheet.show(
        context,
        onCompleted: () {
          DonationOfferBottomSheet.show(context, request: request);
        },
      );
    } else {
      DonationOfferBottomSheet.show(context, request: request);
    }
  }

  Future<void> _handleEditProfile() async {
    final profile = _controller.currentDonorProfile;
    if (profile == null) return;

    final updated = await DonorProfileEditSheet.show(context, profile: profile);
    if (updated == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Donor profile updated successfully!'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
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
              // Scrollable Main Content with hidden scrollbar for a seamless look
              Theme(
                data: Theme.of(context).copyWith(
                  scrollbarTheme: const ScrollbarThemeData(
                    thumbVisibility: WidgetStatePropertyAll(false),
                    trackVisibility: WidgetStatePropertyAll(false),
                    thickness: WidgetStatePropertyAll(0),
                  ),
                ),
                child: ScrollConfiguration(
                  behavior: const _NoScrollbarBehavior(),
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    slivers: [
                      // Space below the floating pill header
                      SliverToBoxAdapter(
                        child: Builder(
                          builder: (context) {
                            final topPadding =
                                MediaQuery.paddingOf(context).top;
                            return SizedBox(height: topPadding + 80.0);
                          },
                        ),
                      ),

                      // 1. Mobile-Native Frosted Glass Hero Section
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

                      // 2. Primary 3-Segment Glass Tab Bar (Requests | Donor Profile | History)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          child: FadeTransition(
                            opacity: _controlsFade,
                            child: SlideTransition(
                              position: _controlsSlide,
                              child: _buildMainSectionTabs(),
                            ),
                          ),
                        ),
                      ),

                      const SliverToBoxAdapter(
                        child: SizedBox(height: AppSpacing.md),
                      ),

                      // 3. Tab-Specific Content
                      if (_activeMainSectionTab == 0)
                        ..._buildRequestsSlivers(requests)
                      else if (_activeMainSectionTab == 1)
                        ..._buildDonorProfileSlivers()
                      else
                        ..._buildDonationHistorySlivers(),
                    ],
                  ),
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

  /// Primary 3-Segment Glass Tab Bar
  Widget _buildMainSectionTabs() {
    final donorProfile = _controller.currentDonorProfile;
    final historyCount = _controller.donationHistory.length;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9).withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: _buildSectionTabButton(
              index: 0,
              icon: Icons.water_drop_rounded,
              label: 'Requests',
              countBadge: '${_controller.requests.length}',
              isSelected: _activeMainSectionTab == 0,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildSectionTabButton(
              index: 1,
              icon: Icons.person_rounded,
              label: 'Donor Profile',
              statusDotColor: donorProfile != null
                  ? (donorProfile.willingToBeContacted
                      ? const Color(0xFF16A34A)
                      : const Color(0xFF94A3B8))
                  : null,
              isSelected: _activeMainSectionTab == 1,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildSectionTabButton(
              index: 2,
              icon: Icons.history_rounded,
              label: 'History',
              countBadge: '$historyCount',
              isSelected: _activeMainSectionTab == 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTabButton({
    required int index,
    required IconData icon,
    required String label,
    String? countBadge,
    Color? statusDotColor,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => setState(() => _activeMainSectionTab = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected ? AppColors.bloodRed : AppColors.textSecondary,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? AppColors.navy : AppColors.textSecondary,
                ),
              ),
            ),
            if (countBadge != null) ...[
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.bloodRedContainer
                      : const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  countBadge,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: isSelected
                        ? AppColors.bloodRed
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
            if (statusDotColor != null) ...[
              const SizedBox(width: 5),
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: statusDotColor,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ==========================================
  // TAB 0: BLOOD REQUESTS
  // ==========================================
  List<Widget> _buildRequestsSlivers(List<BloodRequestModel> requests) {
    return [
      // Feed Section Heading & Tab Switcher
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: FadeTransition(
            opacity: _controlsFade,
            child: SlideTransition(
              position: _controlsSlide,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Blood requests',
                              style: AppTypography.headlineSmall.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppColors.navy,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Explore requests and offer support.',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Real Filter Trigger Button
                      Semantics(
                        button: true,
                        label: 'Filter blood requests',
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: _openFilterSheet,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: _filterCriteria.hasActiveFilters
                                    ? AppColors.primaryContainer
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _filterCriteria.hasActiveFilters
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
                                    color: _filterCriteria.hasActiveFilters
                                        ? AppColors.primary
                                        : AppColors.navy,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Filter',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: _filterCriteria.hasActiveFilters
                                          ? AppColors.primary
                                          : AppColors.navy,
                                    ),
                                  ),
                                  if (_filterCriteria.hasActiveFilters) ...[
                                    const SizedBox(width: 5),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 1,
                                      ),
                                      decoration: const BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        '${_filterCriteria.activeFilterCount}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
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
                            onTap: () => setState(() => _activeFeedTab = 0),
                          ),
                        ),
                        Expanded(
                          child: _buildFeedTab(
                            label: 'My requests',
                            count: _controller.requests
                                .where((r) => r.isCreatedByCurrentUser)
                                .length,
                            isSelected: _activeFeedTab == 1,
                            onTap: () => setState(() => _activeFeedTab = 1),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Active Removable Filter Tags
                  if (_filterCriteria.hasActiveFilters) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (_filterCriteria.bloodGroup != null)
                          _buildRemovableTag(
                            label: 'Group: ${_filterCriteria.bloodGroup}',
                            onRemove: () => setState(
                              () => _filterCriteria = _filterCriteria.copyWith(
                                bloodGroup: () => null,
                              ),
                            ),
                          ),
                        if (_filterCriteria.district != null)
                          _buildRemovableTag(
                            label: _filterCriteria.district!,
                            onRemove: () => setState(
                              () => _filterCriteria = _filterCriteria.copyWith(
                                district: () => null,
                              ),
                            ),
                          ),
                        if (_filterCriteria.urgency != null)
                          _buildRemovableTag(
                            label: _filterCriteria.urgency ==
                                    BloodUrgencyLevel.urgent
                                ? 'Urgent only'
                                : 'Standard',
                            onRemove: () => setState(
                              () => _filterCriteria = _filterCriteria.copyWith(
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

      const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),

      // Feed Items or Empty State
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
                  actionLabel:
                      _hasActiveFilters ? 'Clear filters' : null,
                  onAction: _hasActiveFilters ? _resetFilters : null,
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
              final hasOffered = _controller.getOfferForRequest(req.id) != null;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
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
                            builder: (context) => RequestDetailsScreen(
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
    ];
  }

  // ==========================================
  // TAB 1: DONOR PROFILE
  // ==========================================
  List<Widget> _buildDonorProfileSlivers() {
    final profile = _controller.currentDonorProfile;

    if (profile == null) {
      // Unregistered State
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              100.0,
            ),
            child: GlassCard(
              borderRadius: 22,
              accentColor: AppColors.bloodRed,
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.bloodRedContainer,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.volunteer_activism_rounded,
                          color: AppColors.bloodRed,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Become a Voluntary Donor',
                              style: AppTypography.titleLarge.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppColors.navy,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Join nationwide voluntary lifesavers.',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildProfileBenefitRow(
                    icon: Icons.notifications_active_outlined,
                    title: 'Localized Urgent Alerts',
                    subtitle:
                        'Receive notifications only when blood of your group is needed near you.',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildProfileBenefitRow(
                    icon: Icons.shield_outlined,
                    title: 'Complete Phone Number Privacy',
                    subtitle:
                        'Your contact number is never public. Shared only upon mutual consent.',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildProfileBenefitRow(
                    icon: Icons.workspace_premium_outlined,
                    title: 'Hospital Verified Certificates',
                    subtitle:
                        'Keep a digital verified history of lives impacted with recognition seals.',
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SizedBox(
                    width: double.infinity,
                    child: AppButton.primary(
                      label: 'Be a donor',
                      icon: Icons.favorite_rounded,
                      onPressed: () => DonorOnboardingBottomSheet.show(
                        context,
                        onCompleted: () =>
                            setState(() => _activeMainSectionTab = 1),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ];
    }

    // Registered State with Glass Cards
    final historyCount = _controller.donationHistory.length;

    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            100.0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Signature Glass Donor ID Card
              GlassCard(
                borderRadius: 22,
                accentColor: AppColors.bloodRed,
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Blood Group Badge
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.bloodRed,
                                AppColors.bloodRed.withValues(alpha: 0.85),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    AppColors.bloodRed.withValues(alpha: 0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            profile.bloodGroup,
                            style: AppTypography.headlineSmall.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profile.fullName,
                                style: AppTypography.titleLarge.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.navy,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${profile.area}, ${profile.district}',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDCFCE7),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: const Color(0xFF86EFAC),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.check_circle_rounded,
                                      size: 11,
                                      color: Color(0xFF166534),
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Verified Voluntary Donor',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF166534),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: _handleEditProfile,
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: 20,
                            color: AppColors.navy,
                          ),
                          tooltip: 'Edit Profile',
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.lg),
                    const Divider(height: 1, color: Color(0xFFE2E8F0)),
                    const SizedBox(height: AppSpacing.md),

                    _buildProfileInfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Phone number',
                      value: profile.phone,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _buildProfileInfoRow(
                      icon: Icons.calendar_today_outlined,
                      label: 'Last donation',
                      value: profile.hasNotDonatedBefore
                          ? 'First-time voluntary donor'
                          : profile.lastDonationDate ?? 'Not specified',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _buildProfileInfoRow(
                      icon: Icons.location_on_outlined,
                      label: 'Coverage area',
                      value: profile.preferredArea ??
                          '${profile.area}, ${profile.district}',
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Update Profile Action Button
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _handleEditProfile,
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        label: const Text('Edit donor profile'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              // 2. Donor Stats Quick Grid
              Row(
                children: [
                  Expanded(
                    child: _buildDonorStatCard(
                      label: 'Total Donated',
                      value: '$historyCount Units',
                      icon: Icons.water_drop_rounded,
                      color: AppColors.bloodRed,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _buildDonorStatCard(
                      label: 'Lives Impacted',
                      value: '$historyCount Lives',
                      icon: Icons.favorite_rounded,
                      color: const Color(0xFFE11D48),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _buildDonorStatCard(
                      label: 'Status',
                      value: profile.willingToBeContacted
                          ? 'Available'
                          : 'Paused',
                      icon: profile.willingToBeContacted
                          ? Icons.check_circle_rounded
                          : Icons.pause_circle_rounded,
                      color: profile.willingToBeContacted
                          ? const Color(0xFF16A34A)
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.md),

              // 3. Availability Switch Card
              GlassCard(
                borderRadius: 18,
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: profile.willingToBeContacted
                            ? const Color(0xFFDCFCE7)
                            : AppColors.surfaceVariant,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        profile.willingToBeContacted
                            ? Icons.volunteer_activism_rounded
                            : Icons.pause_circle_outline_rounded,
                        color: profile.willingToBeContacted
                            ? const Color(0xFF16A34A)
                            : AppColors.textSecondary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.willingToBeContacted
                                ? 'Available for Urgent Requests'
                                : 'Temporarily Unavailable',
                            style: AppTypography.titleSmall.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.navy,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            profile.willingToBeContacted
                                ? 'You appear in localized urgent blood searches.'
                                : 'You are currently hidden from urgent requests.',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: profile.willingToBeContacted,
                      activeTrackColor: const Color(0xFF16A34A),
                      onChanged: (val) {
                        _controller.setWillingnessToDonate(val);
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              // 4. Quick Jump to Donation History
              GlassCard(
                borderRadius: 18,
                padding: const EdgeInsets.all(AppSpacing.md),
                onTap: () => setState(() => _activeMainSectionTab = 2),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.bloodRedContainer,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.history_edu_rounded,
                        color: AppColors.bloodRed,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Donation History & Certificates',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.navy,
                            ),
                          ),
                          Text(
                            'View who you have donated to ($historyCount records)',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              // 5. Facility Medical Assessment Disclaimer
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.verified_user_outlined,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Donation suitability is assessed by qualified staff at the facility.\nArunivo records voluntary self-reported interest and does not certify clinical blood eligibility.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ];
  }

  // ==========================================
  // TAB 2: DONATION HISTORY
  // ==========================================
  List<Widget> _buildDonationHistorySlivers() {
    final history = _controller.donationHistory;
    final offers = _controller.offers;
    final donorName = _controller.currentDonorProfile?.fullName ?? 'Pritom Dey';

    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Donation History',
                          style: AppTypography.headlineSmall.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Verified records of voluntary blood donations you provided.',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bloodRedContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${history.length} Completed',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.bloodRed,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.md),

              // Active Donation in Progress Banner (if user has active offers)
              if (offers.isNotEmpty) ...[
                GlassCard(
                  borderRadius: 18,
                  accentColor: AppColors.secondary,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  onTap: () {
                    final firstOffer = offers.first;
                    final req =
                        _controller.getRequestById(firstOffer.requestId) ??
                        _controller.requests.first;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DonationTrackingScreen(
                          request: req,
                          offer: firstOffer,
                        ),
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(
                          color: Color(0xFFDCFCE7),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.local_shipping_rounded,
                          color: Color(0xFF16A34A),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Active Donation in Progress',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppColors.navy,
                              ),
                            ),
                            Text(
                              'Offer status: ${offers.first.progress.name} • Tap to view tracking',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
            ],
          ),
        ),
      ),

      if (history.isEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: AppEmptyState(
              icon: Icons.volunteer_activism_outlined,
              title: 'No donation history yet',
              description:
                  'When you donate blood and complete hospital coordination, verified records and certificates will appear here.',
              actionLabel: 'Browse blood requests',
              onAction: () => setState(() => _activeMainSectionTab = 0),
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
              final record = history[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: DonationHistoryCard(
                  record: record,
                  donorName: donorName,
                ),
              );
            }, childCount: history.length),
          ),
        ),
    ];
  }

  // ==========================================
  // HELPER SUB-WIDGETS
  // ==========================================

  Widget _buildProfileBenefitRow({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: AppColors.bloodRed),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProfileInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: AppSpacing.sm),
        SizedBox(
          width: 105,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDonorStatCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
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

/// Custom scroll behavior that removes scrollbars completely.
class _NoScrollbarBehavior extends ScrollBehavior {
  const _NoScrollbarBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

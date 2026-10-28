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

class _BloodSupportScreenState extends State<BloodSupportScreen> {
  late final BloodStateController _controller;

  // Filter state
  String _selectedBloodGroup = 'All';
  String _selectedDistrict = 'All';
  int _activeFeedTab = 0; // 0 = All requests, 1 = My requests

  // Development demo preview overrides
  bool _demoSimulateEmpty = false;
  bool _demoSimulateError = false;
  bool _showDemoControls = false;

  final List<String> _bloodGroups = [
    'All',
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  final List<String> _districts = [
    'All',
    'Dhaka',
    'Chattogram',
    'Sylhet',
    'Rajshahi',
    'Khulna',
  ];

  @override
  void initState() {
    super.initState();
    _controller = BloodStateController();
    _controller.addListener(_onStateChange);
  }

  @override
  void dispose() {
    _controller.removeListener(_onStateChange);
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) setState(() {});
  }

  bool get _hasActiveFilters =>
      _selectedBloodGroup != 'All' || _selectedDistrict != 'All';

  void _resetFilters() {
    setState(() {
      _selectedBloodGroup = 'All';
      _selectedDistrict = 'All';
      _demoSimulateEmpty = false;
      _demoSimulateError = false;
    });
  }

  List<BloodRequestModel> _getFilteredRequests() {
    if (_demoSimulateEmpty) return [];

    return _controller.requests.where((r) {
      // Feed tab filter: My requests vs All
      if (_activeFeedTab == 1 && !r.isCreatedByCurrentUser) {
        return false;
      }

      // Blood group filter
      if (_selectedBloodGroup != 'All' && r.bloodGroup != _selectedBloodGroup) {
        return false;
      }

      // District filter
      if (_selectedDistrict != 'All' && r.district != _selectedDistrict) {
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
                      child: BloodHeroSection(
                        onFindBlood: _handleFindBlood,
                        onBecomeDonor: _handleBecomeDonor,
                        hasDonorProfile: _controller.hasDonorProfile,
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
                                      style: AppTypography.headlineSmall
                                          .copyWith(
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
                              // Demo Controls toggle button
                              TextButton.icon(
                                onPressed: () {
                                  setState(
                                    () =>
                                        _showDemoControls = !_showDemoControls,
                                  );
                                },
                                icon: Icon(
                                  _showDemoControls
                                      ? Icons.visibility_off_outlined
                                      : Icons.tune_rounded,
                                  size: 15,
                                  color: AppColors.primary,
                                ),
                                label: Text(
                                  _showDemoControls ? 'Hide Demo' : 'Demo Mode',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // Development Demo Helper Controls panel
                          if (_showDemoControls) _buildDemoControlsCard(),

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
                                        .where((r) => r.isCreatedByCurrentUser)
                                        .length,
                                    isSelected: _activeFeedTab == 1,
                                    onTap: () =>
                                        setState(() => _activeFeedTab = 1),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppSpacing.md),
                  ),

                  // 3. Filters: Blood Groups & Districts
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Blood group filter chips
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          child: Row(
                            children: _bloodGroups.map((group) {
                              final isSelected = _selectedBloodGroup == group;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(group),
                                  selected: isSelected,
                                  selectedColor: AppColors.bloodRedContainer,
                                  side: BorderSide(
                                    color: isSelected
                                        ? AppColors.bloodRed
                                        : AppColors.border,
                                  ),
                                  labelStyle: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: isSelected
                                        ? AppColors.bloodRed
                                        : AppColors.navy,
                                    fontSize: 12.5,
                                  ),
                                  onSelected: (val) {
                                    if (val) {
                                      setState(
                                        () => _selectedBloodGroup = group,
                                      );
                                    }
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),

                        // District selector & Reset chips
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          child: Row(
                            children: [
                              ..._districts.map((district) {
                                final isSelected =
                                    _selectedDistrict == district;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(
                                      district == 'All'
                                          ? 'All Districts'
                                          : district,
                                    ),
                                    selected: isSelected,
                                    selectedColor: AppColors.primaryContainer,
                                    side: BorderSide(
                                      color: isSelected
                                          ? AppColors.primary
                                          : AppColors.border,
                                    ),
                                    labelStyle: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: isSelected
                                          ? AppColors.primary
                                          : AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                    onSelected: (val) {
                                      if (val) {
                                        setState(
                                          () => _selectedDistrict = district,
                                        );
                                      }
                                    },
                                  ),
                                );
                              }),
                              if (_hasActiveFilters)
                                ActionChip(
                                  avatar: const Icon(
                                    Icons.close_rounded,
                                    size: 14,
                                    color: AppColors.error,
                                  ),
                                  label: const Text('Reset filters'),
                                  labelStyle: const TextStyle(
                                    color: AppColors.error,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                  side: const BorderSide(
                                    color: AppColors.border,
                                  ),
                                  backgroundColor: Colors.white,
                                  onPressed: _resetFilters,
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppSpacing.md),
                  ),

                  // 4. Feed Items or Edge States
                  if (_demoSimulateError)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xxl),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.wifi_off_rounded,
                                size: 48,
                                color: AppColors.error,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                'Simulated Network Preview',
                                style: AppTypography.titleMedium,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'This is an error state preview for review purposes.',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              OutlinedButton(
                                onPressed: () =>
                                    setState(() => _demoSimulateError = false),
                                child: const Text('Dismiss Error Preview'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else if (requests.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xxl),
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
                          onAction: _hasActiveFilters ? _resetFilters : null,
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
                            child: BloodRequestCard(
                              request: req,
                              hasOffered: hasOffered,
                              onDonate: () => _handleDonateOnCard(req),
                              onViewDetails: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        RequestDetailsScreen(requestId: req.id),
                                  ),
                                );
                              },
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

  // Demo Controls Card for testing all edge cases
  Widget _buildDemoControlsCard() {
    final pendingCount = _controller.requests
        .where((r) => r.status == BloodRequestStatus.pendingReview)
        .length;

    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.developer_mode_rounded,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              const Text(
                'Development-Only Demo Preview Controls',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Use these toggles to inspect empty states, network errors, or approve pending requests locally.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilterChip(
                label: const Text('Simulate Empty Feed'),
                selected: _demoSimulateEmpty,
                onSelected: (val) => setState(() => _demoSimulateEmpty = val),
              ),
              FilterChip(
                label: const Text('Simulate Error State'),
                selected: _demoSimulateError,
                onSelected: (val) => setState(() => _demoSimulateError = val),
              ),
              if (pendingCount > 0)
                ActionChip(
                  avatar: const Icon(
                    Icons.check_circle_outline,
                    size: 15,
                    color: AppColors.success,
                  ),
                  label: Text('Approve $pendingCount Pending Request(s)'),
                  onPressed: () {
                    for (final r in _controller.requests) {
                      if (r.status == BloodRequestStatus.pendingReview) {
                        _controller.updateRequestStatus(
                          r.id,
                          BloodRequestStatus.active,
                        );
                      }
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Demo requests approved to Active status.',
                        ),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
              ActionChip(
                avatar: const Icon(Icons.refresh_rounded, size: 15),
                label: const Text('Reset Demo State'),
                onPressed: () {
                  _controller.resetDemoState();
                  _resetFilters();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Demo state reset to initial fixture.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

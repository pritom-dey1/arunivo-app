import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../blood_requests/data/blood_state_controller.dart';
import '../../../blood_requests/data/models/blood_request_model.dart';
import '../../../blood_requests/presentation/screens/donation_tracking_screen.dart';
import '../../../blood_requests/presentation/screens/request_details_screen.dart';
import '../../../blood_requests/presentation/widgets/blood_request_bottom_sheet.dart';
import '../../../blood_requests/presentation/widgets/donation_history_card.dart';
import '../../../donors/presentation/widgets/donor_onboarding_sheet.dart';
import '../../../donors/presentation/widgets/donor_profile_edit_sheet.dart';

/// Tab 3: Ultra-Premium Blood tab for Patient Dashboard.
///
/// Features:
/// - Frosted glass card UI with real-time backdrop blur and crystalline borders.
/// - Segmented sub-tabs for Requests, Donor Profile, and Donation History.
/// - Interactive Donor Profile editing with instant state reflection.
/// - Comprehensive record of past donations (who they donated to, hospitals, certificates).
class BloodRequestsDashboardTab extends StatefulWidget {
  const BloodRequestsDashboardTab({super.key});

  @override
  State<BloodRequestsDashboardTab> createState() =>
      _BloodRequestsDashboardTabState();
}

class _BloodRequestsDashboardTabState extends State<BloodRequestsDashboardTab> {
  // 0 = Requests, 1 = Donor Profile, 2 = Donation History
  int _activeSubTab = 0;

  void _openCreateRequestSheet(BuildContext context) {
    BloodRequestBottomSheet.show(context);
  }

  void _openRequestDetails(BuildContext context, BloodRequestModel request) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RequestDetailsScreen(requestId: request.id),
      ),
    );
  }

  Future<void> _handleEditProfile(DonorProfileModel profile) async {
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
    final controller = BloodStateController();

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final allRequests = controller.requests;
        final myRequests =
            allRequests.where((r) => r.isCreatedByCurrentUser).toList();

        final activeRequests = myRequests
            .where(
              (r) =>
                  r.status == BloodRequestStatus.active ||
                  r.status == BloodRequestStatus.pendingReview,
            )
            .toList();

        final historyRequests = myRequests
            .where(
              (r) =>
                  r.status == BloodRequestStatus.fulfilled ||
                  r.status == BloodRequestStatus.cancelled ||
                  r.status == BloodRequestStatus.expired,
            )
            .toList();

        final donorProfile = controller.currentDonorProfile;
        final donationHistory = controller.donationHistory;

        return Theme(
          data: Theme.of(context).copyWith(
            scrollbarTheme: const ScrollbarThemeData(
              thumbVisibility: WidgetStatePropertyAll(false),
              trackVisibility: WidgetStatePropertyAll(false),
              thickness: WidgetStatePropertyAll(0),
            ),
          ),
          child: ScrollConfiguration(
            behavior: const _NoScrollbarBehavior(),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row: Heading & Create Button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'My blood requests',
                                  style: AppTypography.titleLarge,
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  'Track voluntary requests, donor readiness & donation history',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          FilledButton.icon(
                            onPressed: () => _openCreateRequestSheet(context),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.bloodRed,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.sm,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Create request'),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSpacing.md),

                      // Segmented Glass Sub-Tabs Controller
                      _buildSubTabsBar(
                        myRequestsCount: myRequests.length,
                        hasDonorProfile: donorProfile != null,
                        isWilling: donorProfile?.willingToBeContacted ?? false,
                        historyCount: donationHistory.length,
                      ),

                      const SizedBox(height: AppSpacing.lg),

                      // Tab Content Rendering
                      if (_activeSubTab == 0)
                        _buildRequestsTabContent(
                          context,
                          myRequests: myRequests,
                          activeRequests: activeRequests,
                          historyRequests: historyRequests,
                        )
                      else if (_activeSubTab == 1)
                        _buildDonorProfileTabContent(
                          context,
                          controller: controller,
                          profile: donorProfile,
                        )
                      else
                        _buildDonationHistoryTabContent(
                          context,
                          controller: controller,
                          history: donationHistory,
                          donorName: donorProfile?.fullName ?? 'Pritom Dey',
                        ),

                      const SizedBox(height: 96),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ==========================================
  // GLASS SUB-TABS BAR
  // ==========================================
  Widget _buildSubTabsBar({
    required int myRequestsCount,
    required bool hasDonorProfile,
    required bool isWilling,
    required int historyCount,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9).withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: _buildSubTabItem(
              index: 0,
              icon: Icons.water_drop_rounded,
              label: 'Requests',
              badge: '$myRequestsCount',
              isSelected: _activeSubTab == 0,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildSubTabItem(
              index: 1,
              icon: Icons.person_rounded,
              label: 'Donor Profile',
              statusDotColor: hasDonorProfile
                  ? (isWilling
                      ? const Color(0xFF16A34A)
                      : const Color(0xFF94A3B8))
                  : null,
              isSelected: _activeSubTab == 1,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildSubTabItem(
              index: 2,
              icon: Icons.history_edu_rounded,
              label: 'History',
              badge: '$historyCount',
              isSelected: _activeSubTab == 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubTabItem({
    required int index,
    required IconData icon,
    required String label,
    String? badge,
    Color? statusDotColor,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => setState(() => _activeSubTab = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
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
            if (badge != null) ...[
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
                  badge,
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
  // SUB-TAB 0: REQUESTS CONTENT
  // ==========================================
  Widget _buildRequestsTabContent(
    BuildContext context, {
    required List<BloodRequestModel> myRequests,
    required List<BloodRequestModel> activeRequests,
    required List<BloodRequestModel> historyRequests,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Privacy & Verification Guideline Glass Card
        GlassCard(
          borderRadius: 16,
          padding: const EdgeInsets.all(AppSpacing.sm + 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.security_rounded,
                  size: 14,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Voluntary support only. Donor numbers are kept private. Hospital staff verify blood suitability directly at transfusion facilities.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        if (myRequests.isEmpty)
          _buildEmptyRequestsState(context)
        else ...[
          // Active Requests Section
          if (activeRequests.isNotEmpty) ...[
            Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AppColors.bloodRed,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  'Active & In Progress (${activeRequests.length})',
                  style: AppTypography.titleSmall.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Column(
              children: [
                for (int i = 0; i < activeRequests.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.xs),
                  _DashboardBloodRequestCard(
                    request: activeRequests[i],
                    onViewDetails: () =>
                        _openRequestDetails(context, activeRequests[i]),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.md),
          ],

          // History Section
          if (historyRequests.isNotEmpty) ...[
            Text(
              'Completed & History (${historyRequests.length})',
              style: AppTypography.titleSmall.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Column(
              children: [
                for (int i = 0; i < historyRequests.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.xs),
                  _DashboardBloodRequestCard(
                    request: historyRequests[i],
                    onViewDetails: () =>
                        _openRequestDetails(context, historyRequests[i]),
                  ),
                ],
              ],
            ),
          ],
        ],
      ],
    );
  }

  Widget _buildEmptyRequestsState(BuildContext context) {
    return GlassCard(
      borderRadius: 20,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xxl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.bloodRedContainer,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.water_drop_outlined,
              color: AppColors.bloodRed,
              size: 32,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text('No blood requests yet', style: AppTypography.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Create a voluntary blood request to reach registered donors across your hospital district.',
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Create a request',
            icon: Icons.add_rounded,
            onPressed: () => _openCreateRequestSheet(context),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SUB-TAB 1: DONOR PROFILE CONTENT
  // ==========================================
  Widget _buildDonorProfileTabContent(
    BuildContext context, {
    required BloodStateController controller,
    required DonorProfileModel? profile,
  }) {
    if (profile == null) {
      // Unregistered State A
      return GlassCard(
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
            _buildBenefitItem(
              icon: Icons.notifications_active_outlined,
              title: 'Localized Urgent Alerts',
              desc: 'Get notified when your blood group is needed in your area.',
            ),
            const SizedBox(height: AppSpacing.md),
            _buildBenefitItem(
              icon: Icons.shield_outlined,
              title: 'Complete Phone Number Privacy',
              desc: 'Your number is never public. Shared only upon mutual consent.',
            ),
            const SizedBox(height: AppSpacing.md),
            _buildBenefitItem(
              icon: Icons.workspace_premium_outlined,
              title: 'Hospital Verified Certificates',
              desc: 'Track lives impacted with digital certificates and seals.',
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: AppButton.primary(
                    label: 'Be a donor',
                    icon: Icons.favorite_rounded,
                    onPressed: () => DonorOnboardingBottomSheet.show(context),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.flash_on_rounded, size: 16),
                    label: const Text('Demo Profile'),
                    onPressed: () {
                      controller.saveDonorProfile(
                        DonorProfileModel(
                          fullName: 'Pritom Dey',
                          phone: '+880 1812-345678',
                          district: 'Chattogram',
                          area: 'Panchlaish',
                          bloodGroup: 'O+',
                          willingToBeContacted: true,
                          lastDonationDate: '15 Jan 2026',
                          registeredAt: DateTime.now(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    // Registered State B
    final historyCount = controller.donationHistory.length;

    return Column(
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
                          color: AppColors.bloodRed.withValues(alpha: 0.3),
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
                    onPressed: () => _handleEditProfile(profile),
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

              _buildDetailRow(
                icon: Icons.phone_outlined,
                label: 'Phone number',
                value: profile.phone,
              ),
              const SizedBox(height: AppSpacing.sm),
              _buildDetailRow(
                icon: Icons.calendar_today_outlined,
                label: 'Last donation',
                value: profile.hasNotDonatedBefore
                    ? 'First-time voluntary donor'
                    : profile.lastDonationDate ?? 'Not specified',
              ),
              const SizedBox(height: AppSpacing.sm),
              _buildDetailRow(
                icon: Icons.health_and_safety_outlined,
                label: 'Recovery status',
                value: profile.cooldownStatusLabel,
              ),
              const SizedBox(height: AppSpacing.sm),
              _buildDetailRow(
                icon: Icons.location_on_outlined,
                label: 'Coverage area',
                value: profile.preferredArea ??
                    '${profile.area}, ${profile.district}',
              ),

              const SizedBox(height: AppSpacing.lg),

              // Edit Action Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _handleEditProfile(profile),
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

        // 2. Quick Donor Stats Grid
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                label: 'Total Donated',
                value: '$historyCount Units',
                icon: Icons.water_drop_rounded,
                color: AppColors.bloodRed,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _buildStatCard(
                label: 'Lives Impacted',
                value: '$historyCount Lives',
                icon: Icons.favorite_rounded,
                color: const Color(0xFFE11D48),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _buildStatCard(
                label: 'Readiness',
                value:
                    profile.willingToBeContacted ? 'Available' : 'Paused',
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

        // 3. Availability Toggle Switch Card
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
                          : 'You are currently hidden from urgent searches.',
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
                  controller.setWillingnessToDonate(val);
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        // 4. Shortcut Card to Donation History
        GlassCard(
          borderRadius: 18,
          padding: const EdgeInsets.all(AppSpacing.md),
          onTap: () => setState(() => _activeSubTab = 2),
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
    );
  }

  // ==========================================
  // SUB-TAB 2: DONATION HISTORY CONTENT
  // ==========================================
  Widget _buildDonationHistoryTabContent(
    BuildContext context, {
    required BloodStateController controller,
    required List<DonationHistoryRecord> history,
    required String donorName,
  }) {
    final activeOffers = controller.activeOffers;

    return Column(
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
                    style: AppTypography.titleLarge.copyWith(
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

        // Active offer in progress banner (rendered only when an offer is genuinely in progress)
        if (activeOffers.isNotEmpty) ...[
          GlassCard(
            borderRadius: 18,
            accentColor: AppColors.secondary,
            padding: const EdgeInsets.all(AppSpacing.md),
            onTap: () {
              final firstOffer = activeOffers.first;
              final req = controller.getRequestById(firstOffer.requestId) ??
                  controller.requests.first;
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
                        'Offer status: ${_formatOfferProgress(activeOffers.first.progress)} • Tap to view tracking',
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

        // History Cards
        if (history.isEmpty)
          GlassCard(
            borderRadius: 20,
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Center(
              child: Column(
                children: [
                  const Icon(
                    Icons.volunteer_activism_outlined,
                    size: 40,
                    color: AppColors.bloodRed,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Text(
                    'No donation history recorded yet',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'When you donate blood and complete hospital coordination, verified records and certificates will appear here.',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Column(
            children: [
              for (int i = 0; i < history.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.sm),
                DonationHistoryCard(
                  record: history[i],
                  donorName: donorName,
                ),
              ],
            ],
          ),
      ],
    );
  }

  // ==========================================
  // HELPERS
  // ==========================================
  Widget _buildBenefitItem({
    required IconData icon,
    required String title,
    required String desc,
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
                desc,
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

  Widget _buildDetailRow({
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

  Widget _buildStatCard({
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

  String _formatOfferProgress(DonationOfferProgress progress) {
    switch (progress) {
      case DonationOfferProgress.offerSent:
        return 'Offer sent';
      case DonationOfferProgress.coordinationConfirmed:
        return 'Coordination confirmed';
      case DonationOfferProgress.onTheWay:
        return 'On the way to hospital';
      case DonationOfferProgress.arrivedAtHospital:
        return 'Arrived at hospital';
      case DonationOfferProgress.donationStarted:
        return 'Donation procedure started';
      case DonationOfferProgress.donationReportedComplete:
        return 'Awaiting receipt confirmation';
      case DonationOfferProgress.unableToProceed:
        return 'Unable to proceed';
      case DonationOfferProgress.withdrawn:
        return 'Withdrawn';
    }
  }
}

/// Frosted Glass Blood Request Card for the Dashboard
class _DashboardBloodRequestCard extends StatelessWidget {
  final BloodRequestModel request;
  final VoidCallback onViewDetails;

  const _DashboardBloodRequestCard({
    required this.request,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    final isFulfilled = request.status == BloodRequestStatus.fulfilled;
    final isPendingReview = request.status == BloodRequestStatus.pendingReview;

    Color statusColor;
    Color statusBg;
    String statusText;

    if (isFulfilled) {
      statusColor = AppColors.secondary;
      statusBg = const Color(0xFFDCFCE7);
      statusText = 'Fulfilled';
    } else if (isPendingReview) {
      statusColor = const Color(0xFFD97706);
      statusBg = const Color(0xFFFEF3C7);
      statusText = 'Pending Review';
    } else {
      statusColor = AppColors.bloodRed;
      statusBg = AppColors.bloodRedContainer;
      statusText = 'Active Request';
    }

    return GlassCard(
      borderRadius: 18,
      accentColor: AppColors.bloodRed,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Blood Group Badge
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.bloodRed,
                      AppColors.bloodRed.withValues(alpha: 0.82),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.bloodRed.withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  request.bloodGroup,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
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
                      request.hospitalName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 13,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            '${request.area}, ${request.district}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  statusText,
                  style: AppTypography.labelSmall.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.sm),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          const SizedBox(height: AppSpacing.sm),

          // Details Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.access_time_rounded,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${_formatDate(request.requiredDate)} • ${request.requiredTime}',
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              Text(
                '${request.unitsCollected}/${request.unitsRequested} Units',
                style: AppTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          // Action button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Contact: ${request.contactName} (${request.relationshipToPatient ?? "Self"})',
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textMuted,
                    fontSize: 11,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              FilledButton.tonalIcon(
                onPressed: onViewDetails,
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                ),
                icon: const Icon(Icons.arrow_forward_rounded, size: 14),
                label: const Text('View details'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]}';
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

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../blood_requests/data/blood_state_controller.dart';
import '../../../blood_requests/data/models/blood_request_model.dart';
import '../../../blood_requests/presentation/screens/donation_tracking_screen.dart';
import '../../../donors/presentation/widgets/donor_onboarding_sheet.dart';
import '../../../donors/presentation/widgets/donor_profile_sheet.dart';

/// Tab 4: Donor Profile screen supporting State A (Not registered) and State B (Registered).
class DonorProfileDashboardTab extends StatelessWidget {
  const DonorProfileDashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = BloodStateController();

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final profile = controller.currentDonorProfile;

        return RefreshIndicator(
          color: AppColors.bloodRed,
          onRefresh: () => controller.loadFromDatabase(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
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
                    // Heading
                    const Text('Donor profile', style: AppTypography.titleLarge),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      'Manage voluntary blood donation readiness & privacy',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // State A or State B
                    if (profile == null)
                      _buildNotRegisteredState(context)
                    else
                      _buildRegisteredProfile(context, profile, controller),

                    const SizedBox(height: AppSpacing.xl),

                    // Mandatory Facility Disclaimer
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: AppSpacing.roundedMd,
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

                    const SizedBox(height: 96),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// State A: Not registered as a voluntary donor yet
  Widget _buildNotRegisteredState(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.bloodRedContainer.withValues(alpha: 0.6),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.volunteer_activism_rounded,
              color: AppColors.bloodRed,
              size: 40,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'Become a Voluntary Blood Donor',
            textAlign: TextAlign.center,
            style: AppTypography.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Join our community of voluntary, non-remunerated donors. When someone in your district urgently needs blood, you may receive a quiet notification and choose whether to help.',
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _buildBenefitRow(
            icon: Icons.shield_outlined,
            title: 'Privacy-focused contact sharing',
            desc: 'Your phone number is never shown publicly to visitors.',
          ),
          const SizedBox(height: AppSpacing.sm),
          _buildBenefitRow(
            icon: Icons.notifications_none_rounded,
            title: 'Full control over availability',
            desc: 'Pause requests anytime with a single toggle.',
          ),
          const SizedBox(height: AppSpacing.sm),
          _buildBenefitRow(
            icon: Icons.local_hospital_outlined,
            title: 'Safe hospital transfusions',
            desc: 'Suitability is checked at authorized medical centers.',
          ),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            width: double.infinity,
            child: AppButton(
              label: 'Become a donor',
              icon: Icons.favorite_rounded,
              onPressed: () => DonorOnboardingBottomSheet.show(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitRow({
    required IconData icon,
    required String title,
    required String desc,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.labelSmall.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                desc,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// State B: Registered profile available
  Widget _buildRegisteredProfile(
    BuildContext context,
    DonorProfileModel profile,
    BloodStateController controller,
  ) {
    final activeOffers = controller.activeOffers;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Donor Badge Card
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.bloodRedContainer,
                      borderRadius: AppSpacing.roundedMd,
                      border: Border.all(
                        color: AppColors.bloodRed.withValues(alpha: 0.3),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      profile.bloodGroup,
                      style: AppTypography.headlineSmall.copyWith(
                        color: AppColors.bloodRed,
                        fontWeight: FontWeight.w800,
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
                          style: AppTypography.titleMedium.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${profile.area}, ${profile.district}',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: AppSpacing.roundedSm,
                          ),
                          child: Text(
                            'Self-reported blood group',
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.lg),
              const Divider(height: 1, color: AppColors.borderSubtle),
              const SizedBox(height: AppSpacing.md),

              // Detail Rows
              _buildProfileDetailRow(
                label: 'Last donation',
                value: profile.hasNotDonatedBefore
                    ? 'First-time voluntary donor'
                    : profile.lastDonationDate ?? 'Not specified',
                icon: Icons.calendar_today_outlined,
              ),
              const SizedBox(height: AppSpacing.sm),
              _buildProfileDetailRow(
                label: 'Willingness to donate',
                value: profile.willingToBeContacted
                    ? 'Available for urgent requests'
                    : 'Temporarily unavailable',
                icon: Icons.favorite_border_rounded,
                valueColor: profile.willingToBeContacted
                    ? AppColors.secondary
                    : AppColors.textSecondary,
              ),
              const SizedBox(height: AppSpacing.sm),
              _buildProfileDetailRow(
                label: 'Contact sharing',
                value: 'Shared only upon your consent',
                icon: Icons.lock_outline_rounded,
              ),

              const SizedBox(height: AppSpacing.lg),

              // Edit Action
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => DonorProfileSheet.show(context),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Edit donor profile'),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        // Donation Offers & Tracking Entry (only shown when an offer is actively in progress)
        if (activeOffers.isNotEmpty) ...[
          Text(
            'Active Donation Offers (${activeOffers.length})',
            style: AppTypography.titleSmall.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Track hospital coordination for your submitted blood offers.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            onTap: () {
              final firstOffer = activeOffers.first;
              final offerRequest =
                  controller.getRequestById(firstOffer.requestId) ??
                  (controller.requests.isNotEmpty ? controller.requests.first : null);
              if (offerRequest == null) return;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DonationTrackingScreen(
                    request: offerRequest,
                    offer: firstOffer,
                  ),
                ),
              );
            },
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.bloodRedContainer,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.timeline_rounded,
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
                        'Donation Tracking Timeline',
                        style: AppTypography.titleSmall,
                      ),
                      Text(
                        'View progress steps and coordination notes',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildProfileDetailRow({
    required String label,
    required String value,
    required IconData icon,
    Color? valueColor,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: AppSpacing.sm),
        Text(
          '$label: ',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTypography.bodySmall.copyWith(
              fontWeight: FontWeight.w600,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

import 'dart:ui';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../data/blood_state_controller.dart';
import '../../data/models/blood_request_model.dart';
import '../screens/donation_tracking_screen.dart';

/// Request-specific donation offer bottom sheet.
///
/// Retains the request context, confirms donor contact disclosure consent,
/// and registers the offer in local state without prematurely claiming
/// donation completion or hospital verification.
class DonationOfferBottomSheet extends StatefulWidget {
  final BloodRequestModel request;
  final VoidCallback? onOfferSubmitted;

  const DonationOfferBottomSheet({
    super.key,
    required this.request,
    this.onOfferSubmitted,
  });

  static Future<bool?> show(
    BuildContext context, {
    required BloodRequestModel request,
    VoidCallback? onOfferSubmitted,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      transitionAnimationController: AnimationController(
        vsync: Navigator.of(context),
        duration: const Duration(milliseconds: 380),
        reverseDuration: const Duration(milliseconds: 280),
      ),
      builder: (context) => DonationOfferBottomSheet(
        request: request,
        onOfferSubmitted: onOfferSubmitted,
      ),
    );
  }

  @override
  State<DonationOfferBottomSheet> createState() =>
      _DonationOfferBottomSheetState();
}

class _DonationOfferBottomSheetState extends State<DonationOfferBottomSheet> {
  final _messageController = TextEditingController();
  final _arrivalTimeController = TextEditingController();
  bool _shareContactConsent = true;
  bool _confirmExchangeDonation = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _messageController.dispose();
    _arrivalTimeController.dispose();
    super.dispose();
  }

  void _submitOffer() async {
    if (widget.request.isCreatedByCurrentUser) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'You cannot submit a donation offer to your own blood request.',
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (!_shareContactConsent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please grant contact sharing consent to coordinate this donation.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final controller = BloodStateController();
    final profile = controller.currentDonorProfile;

    if (profile != null && !profile.isEligibleByCooldown) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Medical safety guard: You are in your 90-day recovery period (${profile.cooldownDaysRemaining} days remaining).',
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final donorGroup = profile?.bloodGroup ?? widget.request.bloodGroup;
    final isDirect = BloodCompatibilityHelper.isDirectMatch(
      donorGroup: donorGroup,
      recipientGroup: widget.request.bloodGroup,
    );

    if (!isDirect && !_confirmExchangeDonation) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Your blood group ($donorGroup) does not directly match ${widget.request.bloodGroup}. Please confirm Hospital Blood Bank Exchange before offering.',
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    controller.submitDonationOffer(
      requestId: widget.request.id,
      donorName: profile?.fullName ?? 'Voluntary Donor (You)',
      donorBloodGroup: profile?.bloodGroup ?? widget.request.bloodGroup,
      donorPhone: profile?.phone ?? '+880 1800-000000',
      preferredArrivalTime: _arrivalTimeController.text.trim().isEmpty
          ? null
          : _arrivalTimeController.text.trim(),
      coordinationMessage: _messageController.text.trim().isEmpty
          ? null
          : _messageController.text.trim(),
    );

    setState(() => _isSubmitting = false);
    Navigator.of(context).pop(true);
    widget.onOfferSubmitted?.call();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Offer sent — awaiting coordination.'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.success,
      ),
    );

    // Open tracking directly for immediate feedback
    final offer = controller.getOfferForRequest(widget.request.id);
    if (offer != null && mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) =>
              DonationTrackingScreen(request: widget.request, offer: offer),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = BloodStateController();
    final profile = controller.currentDonorProfile;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 600,
          maxHeight: MediaQuery.sizeOf(context).height * 0.90,
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.95),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.14),
                    blurRadius: 30,
                    offset: const Offset(0, -8),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              MediaQuery.paddingOf(context).bottom +
                  (bottomInset > 0 ? bottomInset + 12 : AppSpacing.lg),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Drag handle
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),

                // Title
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Offer Blood Donation',
                            style: AppTypography.titleLarge.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.navy,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Coordinate availability with requester',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Request context summary
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: AppColors.bloodRedContainer.withValues(
                              alpha: 0.6,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.bloodRed.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: AppColors.bloodRed,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  widget.request.bloodGroup,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.request.hospitalName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                     Text(
                                      '${widget.request.area}, ${widget.request.district} • ${widget.request.unitsRequested} units (${widget.request.componentType})',
                                      style: AppTypography.bodySmall.copyWith(
                                        color: AppColors.textSecondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),

                        // Smart Compatibility & Cooldown Status Banner
                        Builder(
                          builder: (context) {
                            final donorGroup =
                                profile?.bloodGroup ?? widget.request.bloodGroup;
                            final isDirect =
                                BloodCompatibilityHelper.isDirectMatch(
                                  donorGroup: donorGroup,
                                  recipientGroup: widget.request.bloodGroup,
                                );
                            final inCooldown =
                                profile != null && !profile.isEligibleByCooldown;

                            if (inCooldown) {
                              return Container(
                                margin: const EdgeInsets.only(
                                  bottom: AppSpacing.sm,
                                ),
                                padding: const EdgeInsets.all(AppSpacing.sm + 2),
                                decoration: BoxDecoration(
                                  color: AppColors.errorContainer,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color:
                                        AppColors.error.withValues(alpha: 0.35),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.health_and_safety_rounded,
                                      size: 18,
                                      color: AppColors.error,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '90-Day Recovery Active: ${profile.cooldownDaysRemaining} days left before your next safe whole-blood donation.',
                                        style: AppTypography.bodySmall.copyWith(
                                          color: AppColors.error,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 11.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Container(
                                  margin: const EdgeInsets.only(
                                    bottom: AppSpacing.sm,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDirect
                                        ? AppColors.successContainer
                                        : AppColors.warningContainer,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        isDirect
                                            ? Icons.verified_rounded
                                            : Icons.swap_horiz_rounded,
                                        size: 16,
                                        color: isDirect
                                            ? AppColors.onSuccessContainer
                                            : AppColors.onWarningContainer,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          isDirect
                                              ? 'Compatible Donor Match ($donorGroup → ${widget.request.bloodGroup})'
                                              : 'Exchange Donation Mode ($donorGroup for ${widget.request.bloodGroup} via Hospital Blood Bank)',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: isDirect
                                                ? AppColors.onSuccessContainer
                                                : AppColors.onWarningContainer,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (!isDirect)
                                  Container(
                                    margin: const EdgeInsets.only(
                                      bottom: AppSpacing.sm,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.warningContainer
                                          .withValues(alpha: 0.35),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: AppColors.warning.withValues(
                                          alpha: 0.4,
                                        ),
                                      ),
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: CheckboxListTile(
                                        value: _confirmExchangeDonation,
                                        dense: true,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 8,
                                            ),
                                        controlAffinity:
                                            ListTileControlAffinity.leading,
                                        title: Text(
                                          'I confirm this hospital accepts Blood Bank Exchange ($donorGroup for ${widget.request.bloodGroup}).',
                                          style: AppTypography.bodySmall
                                              .copyWith(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 11.5,
                                                color:
                                                    AppColors.onWarningContainer,
                                              ),
                                        ),
                                        onChanged: (val) => setState(
                                          () => _confirmExchangeDonation =
                                              val ?? false,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: AppSpacing.xs),

                        // Donor Info summary
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Expanded(
                                    child: Text(
                                      'Your Self-Reported Blood Group',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    profile?.bloodGroup ?? 'O+',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.bloodRed,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Expanded(
                                    child: Text(
                                      'Donor Phone (Shared upon confirmation)',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    profile?.phone ?? '+880 1812-345678',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Optional arrival time & message
                        TextFormField(
                          controller: _arrivalTimeController,
                          decoration: InputDecoration(
                            labelText:
                                'Estimated Arrival Date / Time (Optional)',
                            hintText: 'e.g. Tomorrow 10:30 AM',
                            prefixIcon: const Icon(
                              Icons.access_time_rounded,
                              size: 18,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),

                        TextFormField(
                          controller: _messageController,
                          maxLines: 2,
                          decoration: InputDecoration(
                            labelText: 'Short Message to Requester (Optional)',
                            hintText: 'e.g. I live nearby in Panchlaish and can be there by 10 AM',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Consent checkbox
                        CheckboxListTile(
                          value: _shareContactConsent,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(
                            'I consent to share my contact information with the requester for donation coordination.',
                            style: AppTypography.bodySmall.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                          onChanged: (val) => setState(
                            () => _shareContactConsent = val ?? false,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),

                        // Supporting note
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                size: 16,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'This offers your availability. Donation is subject to coordination and clinical assessment at the facility.',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                    fontSize: 11,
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

                const SizedBox(height: AppSpacing.md),

                // Action button
                AppButton(
                  label: 'Offer to donate',
                  icon: Icons.volunteer_activism_rounded,
                  isLoading: _isSubmitting,
                  onPressed: _submitOffer,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  ),
),
);
  }
}

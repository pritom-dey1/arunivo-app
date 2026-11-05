import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/blood_state_controller.dart';
import '../../data/models/blood_request_model.dart';

enum TrackingDemoRole { donor, requester }

/// Premium interactive donation coordination tracking screen with a vertical
/// timeline and development-only demo controls for both donor and requester viewpoints.
class DonationTrackingScreen extends StatefulWidget {
  final BloodRequestModel request;
  final DonationOfferModel offer;

  const DonationTrackingScreen({
    super.key,
    required this.request,
    required this.offer,
  });

  @override
  State<DonationTrackingScreen> createState() => _DonationTrackingScreenState();
}

class _DonationTrackingScreenState extends State<DonationTrackingScreen> {
  late TrackingDemoRole _activeRole;
  late BloodStateController _controller;
  final TextEditingController _thankYouNoteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = BloodStateController();
    _controller.addListener(_onStateChanged);
    _activeRole = widget.request.isCreatedByCurrentUser
        ? TrackingDemoRole.requester
        : TrackingDemoRole.donor;
  }

  @override
  void dispose() {
    _controller.removeListener(_onStateChanged);
    _thankYouNoteController.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  BloodRequestModel _getCurrentRequest() {
    return _controller.getRequestById(widget.request.id) ?? widget.request;
  }

  DonationOfferModel _getCurrentOffer() {
    final found = _controller.getOfferForRequest(widget.request.id);
    return found ?? widget.offer;
  }

  void _withdrawOffer() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Withdraw Offer?'),
        content: const Text(
          'Are you sure you are unable to proceed with this donation? This will notify the requester so they can coordinate other donors.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Stay Available'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Withdraw Offer'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      _controller.withdrawOffer(
        _getCurrentOffer().id,
        reason: 'Donor reported unable to continue with this donation.',
      );
    }
  }

  void _advanceDonorProgress(DonationOfferProgress nextStep, String note) {
    _controller.updateOfferProgress(_getCurrentOffer().id, nextStep, note);
  }

  void _confirmReceipt(bool received) {
    final req = _getCurrentRequest();
    if (received) {
      final shouldFulfill =
          req.unitsRequested <= 1 ||
          (req.unitsCollected + 1 >= req.unitsRequested);
      _controller.updateReceiptConfirmation(
        req.id,
        BloodReceiptConfirmation.bloodReceived,
        note: 'Requester confirmed blood support received.',
        unitsCollected: req.unitsCollected + 1,
        markFulfilled: shouldFulfill,
        thankYouMessage: _thankYouNoteController.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Blood receipt confirmed! Donor certificate issued & 90-day recovery started.',
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } else {
      _controller.updateReceiptConfirmation(
        req.id,
        BloodReceiptConfirmation.notReceivedNeedsFollowUp,
        note: 'Requester noted support not yet received or coordination required follow-up.',
      );
    }
  }

  Future<void> _showReportFraudDialog() async {
    String selectedReason = 'Asked for advance bKash/Nagad travel fare';
    final reasons = [
      'Asked for advance bKash/Nagad travel fare',
      'Demanded money for blood bag or hospital test',
      'Suspected broker / commercial blood seller',
      'Unresponsive or misleading coordination',
    ];

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.gpp_bad_rounded, color: AppColors.error, size: 22),
              SizedBox(width: 8),
              Expanded(child: Text('Report Fraud / Safety Issue')),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Blood donation on Arunivo is strictly voluntary and free. Select the issue to immediately terminate this offer and flag the account:',
                style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
              RadioGroup<String>(
                groupValue: selectedReason,
                onChanged: (val) {
                  if (val != null) {
                    setDialogState(() => selectedReason = val);
                  }
                },
                child: Column(
                  children: reasons
                      .map(
                        (r) => RadioListTile<String>(
                          value: r,
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            r,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Report & Block Offer'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      _controller.reportOfferFraud(_getCurrentOffer().id, selectedReason);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Safety report submitted. Offer terminated & account flagged for review.',
            ),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentReq = _getCurrentRequest();
    final currentOffer = _getCurrentOffer();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Donation Tracking'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          // Demo Role Selector
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: PopupMenuButton<TrackingDemoRole>(
              initialValue: _activeRole,
              tooltip: 'Switch Demo Role Preview',
              onSelected: (role) => setState(() => _activeRole = role),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _activeRole == TrackingDemoRole.donor
                          ? Icons.volunteer_activism_rounded
                          : Icons.person_pin_rounded,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _activeRole == TrackingDemoRole.donor
                          ? 'Donor View'
                          : 'Requester View',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    const Icon(
                      Icons.arrow_drop_down,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: TrackingDemoRole.donor,
                  child: Text('Preview as Voluntary Donor'),
                ),
                const PopupMenuItem(
                  value: TrackingDemoRole.requester,
                  child: Text('Preview as Patient / Requester'),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 3-Part Status Overview Card
                _buildOverviewCard(currentReq, currentOffer),
                const SizedBox(height: AppSpacing.md),

                // Self-reported prototype disclaimer notice
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'Updates are self-reported in this prototype and are not hospital verification.',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Discrepancy Alert if Requester marked Not Received
                if (currentReq.receiptConfirmation ==
                    BloodReceiptConfirmation.notReceivedNeedsFollowUp)
                  Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.md),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.warningContainer,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.warning.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.report_problem_rounded,
                          size: 18,
                          color: AppColors.onWarningContainer,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Follow-up Needed',
                                style: AppTypography.titleSmall.copyWith(
                                  color: AppColors.onWarningContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Requester noted support has not yet been received or requires mutual coordination. Donor progress history is preserved.',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.onWarningContainer,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                // Timeline Section
                Text(
                  'Coordination Timeline',
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Step-by-step progress reported between donor and requester',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Vertical Timeline
                _buildVerticalTimeline(currentReq, currentOffer),
                const SizedBox(height: AppSpacing.xl),

                // Action Controls based on demo role
                _buildRoleActions(currentReq, currentOffer),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Top Overview Card presenting the 3 separate concepts
  Widget _buildOverviewCard(
    BloodRequestModel request,
    DonationOfferModel offer,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.bloodRedContainer,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.bloodRed.withValues(alpha: 0.2),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  request.bloodGroup,
                  style: const TextStyle(
                    color: AppColors.bloodRed,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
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
                      style: AppTypography.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${request.area}, ${request.district} • Demo ID: ${request.id}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: AppColors.borderLight),
          const SizedBox(height: AppSpacing.md),

          // The 3 Separate Status Dimensions
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              // 1. Blood Request Status
              _buildConceptChip(
                label: 'Request',
                value: _getRequestStatusLabel(request.status),
                color: _getRequestStatusColor(request.status),
              ),

              // 2. Offer Progress
              _buildConceptChip(
                label: 'Offer',
                value: _getOfferProgressLabel(offer.progress),
                color: _getOfferProgressColor(offer.progress),
              ),

              // 3. Requester Receipt
              _buildConceptChip(
                label: 'Receipt',
                value: _getReceiptLabel(request.receiptConfirmation),
                color: _getReceiptColor(request.receiptConfirmation),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),

          // Two-Way Handshake Phone Privacy & Anti-Scam Shield
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: offer.isContactRevealed
                  ? AppColors.successContainer.withValues(alpha: 0.65)
                  : AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: offer.isContactRevealed
                    ? AppColors.success.withValues(alpha: 0.3)
                    : AppColors.border,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      offer.isContactRevealed
                          ? Icons.lock_open_rounded
                          : Icons.lock_outline_rounded,
                      size: 14,
                      color: offer.isContactRevealed
                          ? AppColors.onSuccessContainer
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        offer.isContactRevealed
                            ? (_activeRole == TrackingDemoRole.donor
                                  ? 'Requester (${request.contactName}): ${request.contactPhone}'
                                  : 'Donor (${offer.donorName}): ${offer.donorPhone}')
                            : (_activeRole == TrackingDemoRole.donor
                                  ? 'Requester Phone: ${BloodCompatibilityHelper.maskPhoneNumber(request.contactPhone)} (Unlocks on confirmation)'
                                  : 'Donor Phone: ${BloodCompatibilityHelper.maskPhoneNumber(offer.donorPhone)} (Accept offer to unlock)'),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: offer.isContactRevealed
                              ? AppColors.onSuccessContainer
                              : AppColors.navy,
                        ),
                      ),
                    ),
                    if (offer.isContactRevealed) ...[
                      const SizedBox(width: 6),
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () {
                          final phoneToCopy =
                              _activeRole == TrackingDemoRole.donor
                              ? request.contactPhone
                              : offer.donorPhone;
                          Clipboard.setData(ClipboardData(text: phoneToCopy));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Copied $phoneToCopy to clipboard',
                              ),
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: AppColors.navy,
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.success.withValues(alpha: 0.4),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.copy_rounded,
                                size: 12,
                                color: AppColors.onSuccessContainer,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Copy Number',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.onSuccessContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                const Text(
                  'সতর্কতা: রক্তদান সম্পূর্ণ বিনামূল্যে। যাতায়াত ভাড়া বা অন্য কোনো অজুহাতে অগ্রিম বিকাশ/নগদে টাকা পাঠাবেন না।',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.bloodRed,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConceptChip({
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // Vertical Timeline with clear icons, text, and actor labels
  Widget _buildVerticalTimeline(
    BloodRequestModel request,
    DonationOfferModel offer,
  ) {
    final stages = [
      _TimelineStage(
        stage: DonationOfferProgress.offerSent,
        title: 'Offer Sent',
        defaultDesc: 'Donor offered availability to requester.',
      ),
      _TimelineStage(
        stage: DonationOfferProgress.coordinationConfirmed,
        title: 'Coordination Confirmed',
        defaultDesc: 'Requester and donor confirmed timing & location.',
      ),
      _TimelineStage(
        stage: DonationOfferProgress.onTheWay,
        title: 'On the Way',
        defaultDesc: 'Donor reported traveling to the hospital.',
      ),
      _TimelineStage(
        stage: DonationOfferProgress.arrivedAtHospital,
        title: 'Arrived at Hospital',
        defaultDesc: 'Donor reported arrival at the donation facility.',
      ),
      _TimelineStage(
        stage: DonationOfferProgress.donationStarted,
        title: 'Donation Started',
        defaultDesc: 'Donation collection procedure reported underway.',
      ),
      _TimelineStage(
        stage: DonationOfferProgress.donationReportedComplete,
        title: 'Donation Reported Complete',
        defaultDesc: 'Confirmed completed upon blood receipt.',
      ),
    ];

    final isWithdrawn =
        offer.progress == DonationOfferProgress.withdrawn ||
        offer.progress == DonationOfferProgress.unableToProceed;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          ...List.generate(stages.length, (index) {
            final stage = stages[index];
            final event = offer.timeline.firstWhere(
              (e) => e.title == stage.title,
              orElse: () => TimelineEvent(
                title: stage.title,
                description: stage.defaultDesc,
                actorLabel: 'Self-reported',
                timestamp: DateTime.now(),
                isCompleted: false,
                isCurrent: false,
              ),
            );

            final isDonationCompleted =
                stage.stage == DonationOfferProgress.donationReportedComplete;
            final isCompleted = _isStagePassed(offer.progress, stage.stage) ||
                (isDonationCompleted &&
                    request.receiptConfirmation ==
                        BloodReceiptConfirmation.bloodReceived);
            final isCurrent = offer.progress == stage.stage &&
                !(isDonationCompleted &&
                    request.receiptConfirmation ==
                        BloodReceiptConfirmation.bloodReceived);
            final isUpcoming = !isCompleted && !isCurrent;
            final isLast = index == stages.length - 1;

            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Step Indicator and Line
                  Column(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isCompleted
                              ? AppColors.success
                              : (isCurrent
                                    ? AppColors.primary
                                    : AppColors.surfaceVariant),
                          border: Border.all(
                            color: isCompleted
                                ? AppColors.success
                                : (isCurrent
                                      ? AppColors.primary
                                      : AppColors.border),
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          isCompleted
                              ? Icons.check_rounded
                              : (isCurrent
                                    ? Icons.radio_button_checked
                                    : Icons.circle_outlined),
                          size: 16,
                          color: isCompleted || isCurrent
                              ? Colors.white
                              : AppColors.textMuted,
                        ),
                      ),
                      if (!isLast)
                        Expanded(
                          child: Container(
                            width: 2,
                            color: isCompleted
                                ? AppColors.success.withValues(alpha: 0.5)
                                : AppColors.border,
                            margin: const EdgeInsets.symmetric(vertical: 4),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: AppSpacing.md),

                  // Step Content
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                stage.title,
                                style: AppTypography.titleSmall.copyWith(
                                  fontWeight: isCurrent || isCompleted
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isUpcoming
                                      ? AppColors.textMuted
                                      : AppColors.navy,
                                ),
                              ),
                              if (isCompleted || isCurrent)
                                Text(
                                  '${event.timestamp.hour.toString().padLeft(2, '0')}:${event.timestamp.minute.toString().padLeft(2, '0')}',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textMuted,
                                    fontSize: 11,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            event.description,
                            style: AppTypography.bodySmall.copyWith(
                              color: isUpcoming
                                  ? AppColors.textMuted
                                  : AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          if (isCompleted || isCurrent) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.person_outline,
                                  size: 12,
                                  color: AppColors.textMuted,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  event.actorLabel,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textMuted,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),

          // Withdrawn Event if present
          if (isWithdrawn) ...[
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.error,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Offer Withdrawn',
                          style: AppTypography.titleSmall.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.error,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Donor reported unable to proceed with this donation.',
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
          ],
        ],
      ),
    );
  }

  // Interactive controls based on viewpoint
  Widget _buildRoleActions(
    BloodRequestModel request,
    DonationOfferModel offer,
  ) {
    final isWithdrawn =
        offer.progress == DonationOfferProgress.withdrawn ||
        offer.progress == DonationOfferProgress.unableToProceed;

    if (isWithdrawn) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: const Center(
          child: Text(
            'This offer was withdrawn. No further actions can be recorded.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    if (_activeRole == TrackingDemoRole.donor) {
      return _buildDonorControls(request, offer);
    } else {
      return _buildRequesterControls(request, offer);
    }
  }

  Widget _buildDonorControls(
    BloodRequestModel request,
    DonationOfferModel offer,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Donor Demo Actions',
          style: AppTypography.titleSmall.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Advance your self-reported journey sequentially without skipping:',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textMuted,
            fontSize: 11.5,
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        if (offer.progress == DonationOfferProgress.offerSent)
          FilledButton.icon(
            icon: const Icon(Icons.check_circle_outline, size: 18),
            label: const Text('Confirm Availability with Requester'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              _advanceDonorProgress(
                DonationOfferProgress.coordinationConfirmed,
                'Donor confirmed availability directly with requester.',
              );
            },
          )
        else if (offer.progress == DonationOfferProgress.coordinationConfirmed)
          FilledButton.icon(
            icon: const Icon(Icons.directions_car_rounded, size: 18),
            label: const Text('Mark "On the Way"'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              _advanceDonorProgress(
                DonationOfferProgress.onTheWay,
                'Donor reported traveling to donation hospital.',
              );
            },
          )
        else if (offer.progress == DonationOfferProgress.onTheWay)
          FilledButton.icon(
            icon: const Icon(Icons.local_hospital_rounded, size: 18),
            label: const Text('Report Arrival at Hospital'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              _advanceDonorProgress(
                DonationOfferProgress.arrivedAtHospital,
                'Donor arrived at hospital donation room.',
              );
            },
          )
        else if (offer.progress == DonationOfferProgress.arrivedAtHospital)
          FilledButton.icon(
            icon: const Icon(Icons.play_circle_outline_rounded, size: 18),
            label: const Text('Report Donation Started'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              _advanceDonorProgress(
                DonationOfferProgress.donationStarted,
                'Collection procedure started at facility.',
              );
            },
          )
        else if (offer.progress == DonationOfferProgress.donationStarted)
          FilledButton.icon(
            icon: const Icon(Icons.task_alt_rounded, size: 18),
            label: const Text('Report Donation Completed'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.success,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              _advanceDonorProgress(
                DonationOfferProgress.donationReportedComplete,
                'Donor reported completion of blood donation.',
              );
            },
          )
        else if (offer.progress ==
            DonationOfferProgress.donationReportedComplete) ...[
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.successContainer,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.success.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  request.receiptConfirmation ==
                          BloodReceiptConfirmation.bloodReceived
                      ? Icons.verified_rounded
                      : Icons.check_circle_rounded,
                  color: AppColors.onSuccessContainer,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    request.receiptConfirmation ==
                            BloodReceiptConfirmation.bloodReceived
                        ? 'Blood receipt confirmed by requester! Appreciation certificate issued and 90-day recovery cycle started.'
                        : 'Donation reported complete. Awaiting requester receipt acknowledgement.',
                    style: const TextStyle(
                      color: AppColors.onSuccessContainer,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],

        if (offer.progress == DonationOfferProgress.arrivedAtHospital ||
            offer.progress == DonationOfferProgress.donationStarted) ...[
          OutlinedButton.icon(
            icon: const Icon(Icons.medical_services_outlined, size: 17),
            label: const Text('Medically Deferred at Hospital Screening'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.warning,
              side: const BorderSide(color: AppColors.warning),
              padding: const EdgeInsets.symmetric(vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              _controller.markMedicallyDeferred(offer.id);
            },
          ),
          const SizedBox(height: AppSpacing.sm),
        ],

        if (offer.progress != DonationOfferProgress.donationReportedComplete)
          OutlinedButton(
            onPressed: _withdrawOffer,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Unable to continue / Withdraw offer'),
          ),
      ],
    );
  }

  Widget _buildRequesterControls(
    BloodRequestModel request,
    DonationOfferModel offer,
  ) {
    final isReceiptConfirmed =
        request.receiptConfirmation == BloodReceiptConfirmation.bloodReceived;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Requester Coordination Actions',
          style: AppTypography.titleSmall.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          isReceiptConfirmed
              ? 'Blood receipt has been confirmed. Thank you note and donor certificate issued.'
              : 'Accept donor coordination, confirm blood receipt, or report safety issues:',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textMuted,
            fontSize: 11.5,
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        if (offer.progress == DonationOfferProgress.offerSent &&
            !isReceiptConfirmed) ...[
          FilledButton.icon(
            icon: const Icon(Icons.handshake_outlined, size: 18),
            label: const Text('Acknowledge Coordination with Donor'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              _controller.acceptOffer(offer.id);
            },
          ),
          const SizedBox(height: AppSpacing.sm),
        ],

        if (!isReceiptConfirmed) ...[
          TextField(
            controller: _thankYouNoteController,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'Thank-You Note for Donor Certificate (Optional)',
              hintText:
                  'e.g. আপনার এক ব্যাগ রক্তে আমার বাবার অপারেশন সফলভাবে সম্পন্ন হয়েছে।',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],

        // Confirm Receipt / Completed Status Banner
        if (isReceiptConfirmed)
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.successContainer,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.success.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.verified_rounded,
                  color: AppColors.onSuccessContainer,
                  size: 22,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Support Successfully Completed',
                        style: AppTypography.titleSmall.copyWith(
                          color: AppColors.onSuccessContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'You verified blood receipt. Donor certificate issued and 90-day recovery active.',
                        style: TextStyle(
                          color: AppColors.onSuccessContainer,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else
          FilledButton.icon(
            icon: const Icon(Icons.check_rounded, size: 18),
            label: const Text('Confirm Blood Received / Support Completed'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.success,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => _confirmReceipt(true),
          ),
        const SizedBox(height: AppSpacing.sm),

        // Report Not Received / Needs Follow-up (Only if not yet confirmed)
        if (!isReceiptConfirmed) ...[
          OutlinedButton.icon(
            icon: const Icon(Icons.error_outline_rounded, size: 18),
            label: const Text('Report "Not Received / Needs Follow-up"'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.warning,
              side: const BorderSide(color: AppColors.warning),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => _confirmReceipt(false),
          ),
          const SizedBox(height: AppSpacing.sm),

          // Anti-Scam Safety Action: Report Fraud / Asked for Money
          OutlinedButton.icon(
            icon: const Icon(Icons.gpp_bad_outlined, size: 18),
            label: const Text('Report Fraud / Asked for Money'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: _showReportFraudDialog,
          ),
        ],
      ],
    );
  }

  bool _isStagePassed(
    DonationOfferProgress current,
    DonationOfferProgress check,
  ) {
    final order = [
      DonationOfferProgress.offerSent,
      DonationOfferProgress.coordinationConfirmed,
      DonationOfferProgress.onTheWay,
      DonationOfferProgress.arrivedAtHospital,
      DonationOfferProgress.donationStarted,
      DonationOfferProgress.donationReportedComplete,
    ];
    final currentIndex = order.indexOf(current);
    final checkIndex = order.indexOf(check);
    if (currentIndex == -1 || checkIndex == -1) return false;
    return currentIndex > checkIndex;
  }

  String _getRequestStatusLabel(BloodRequestStatus status) {
    switch (status) {
      case BloodRequestStatus.pendingReview:
        return 'Pending review';
      case BloodRequestStatus.active:
        return 'Active';
      case BloodRequestStatus.fulfilled:
        return 'Fulfilled';
      case BloodRequestStatus.expired:
        return 'Expired';
      case BloodRequestStatus.cancelled:
        return 'Cancelled';
      case BloodRequestStatus.rejected:
        return 'Rejected';
    }
  }

  Color _getRequestStatusColor(BloodRequestStatus status) {
    switch (status) {
      case BloodRequestStatus.pendingReview:
        return AppColors.warning;
      case BloodRequestStatus.active:
        return AppColors.primary;
      case BloodRequestStatus.fulfilled:
        return AppColors.success;
      case BloodRequestStatus.expired:
      case BloodRequestStatus.cancelled:
      case BloodRequestStatus.rejected:
        return AppColors.textMuted;
    }
  }

  String _getOfferProgressLabel(DonationOfferProgress progress) {
    switch (progress) {
      case DonationOfferProgress.offerSent:
        return 'Offer sent';
      case DonationOfferProgress.coordinationConfirmed:
        return 'Coordination confirmed';
      case DonationOfferProgress.onTheWay:
        return 'On the way';
      case DonationOfferProgress.arrivedAtHospital:
        return 'Arrived at hospital';
      case DonationOfferProgress.donationStarted:
        return 'Donation started';
      case DonationOfferProgress.donationReportedComplete:
        return 'Donation reported complete';
      case DonationOfferProgress.unableToProceed:
        return 'Unable to proceed';
      case DonationOfferProgress.withdrawn:
        return 'Withdrawn';
    }
  }

  Color _getOfferProgressColor(DonationOfferProgress progress) {
    switch (progress) {
      case DonationOfferProgress.offerSent:
      case DonationOfferProgress.coordinationConfirmed:
      case DonationOfferProgress.onTheWay:
      case DonationOfferProgress.arrivedAtHospital:
      case DonationOfferProgress.donationStarted:
        return AppColors.primary;
      case DonationOfferProgress.donationReportedComplete:
        return AppColors.success;
      case DonationOfferProgress.unableToProceed:
      case DonationOfferProgress.withdrawn:
        return AppColors.error;
    }
  }

  String _getReceiptLabel(BloodReceiptConfirmation confirmation) {
    switch (confirmation) {
      case BloodReceiptConfirmation.awaitingConfirmation:
        return 'Awaiting confirmation';
      case BloodReceiptConfirmation.bloodReceived:
        return 'Blood received';
      case BloodReceiptConfirmation.notReceivedNeedsFollowUp:
        return 'Needs follow-up';
    }
  }

  Color _getReceiptColor(BloodReceiptConfirmation confirmation) {
    switch (confirmation) {
      case BloodReceiptConfirmation.awaitingConfirmation:
        return AppColors.textMuted;
      case BloodReceiptConfirmation.bloodReceived:
        return AppColors.success;
      case BloodReceiptConfirmation.notReceivedNeedsFollowUp:
        return AppColors.warning;
    }
  }
}

class _TimelineStage {
  final DonationOfferProgress stage;
  final String title;
  final String defaultDesc;

  _TimelineStage({
    required this.stage,
    required this.title,
    required this.defaultDesc,
  });
}

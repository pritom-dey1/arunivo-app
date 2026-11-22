import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../donors/presentation/widgets/donor_onboarding_sheet.dart';
import '../../data/blood_state_controller.dart';
import '../../data/models/blood_request_model.dart';
import '../widgets/donation_offer_bottom_sheet.dart';
import 'donation_tracking_screen.dart';

/// Full request information screen providing privacy-conscious contact disclosure,
/// donation coordination summary, and direct entry points to tracking.
class RequestDetailsScreen extends StatefulWidget {
  final String requestId;

  const RequestDetailsScreen({super.key, required this.requestId});

  @override
  State<RequestDetailsScreen> createState() => _RequestDetailsScreenState();
}

class _RequestDetailsScreenState extends State<RequestDetailsScreen> {
  late BloodStateController _controller;

  @override
  void initState() {
    super.initState();
    _controller = BloodStateController();
    _controller.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  String _formatDate(DateTime date) {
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
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  void _handleDonate(BloodRequestModel request) {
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

  @override
  Widget build(BuildContext context) {
    final request = _controller.getRequestById(widget.requestId);

    if (request == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Blood Request')),
        body: const Center(child: Text('Blood request not found.')),
      );
    }

    final isUrgent = request.urgency == BloodUrgencyLevel.urgent;
    final isPending = request.status == BloodRequestStatus.pendingReview;
    final isFulfilled = request.status == BloodRequestStatus.fulfilled;
    final isCancelled = request.status == BloodRequestStatus.cancelled;
    final userOffer = request.isCreatedByCurrentUser
        ? null
        : _controller.getUserOfferForRequest(request.id);
    final allOffers = _controller.getOffersForRequest(request.id);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Request Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: RefreshIndicator(
            color: AppColors.bloodRed,
            onRefresh: () => _controller.loadFromDatabase(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // SECTION A: Request Summary Card
                  _buildSummaryCard(
                    request,
                    isUrgent,
                    isPending,
                    isFulfilled,
                    isCancelled,
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // SECTION B: Request Information & Safe Notes
                  _buildDetailsCard(request),
                  const SizedBox(height: AppSpacing.md),

                  // Privacy-Conscious Contact Section
                  _buildContactSection(request, userOffer),
                  const SizedBox(height: AppSpacing.md),

                  // SECTION C: Donation Coordination & Offers
                  _buildCoordinationSection(request, userOffer, allOffers),
                  const SizedBox(height: AppSpacing.xl),

                  // SECTION D: Primary Action
                  _buildBottomAction(
                    request,
                    userOffer,
                    isPending,
                    isFulfilled,
                    isCancelled,
                    allOffers,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    BloodRequestModel request,
    bool isUrgent,
    bool isPending,
    bool isFulfilled,
    bool isCancelled,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isUrgent
              ? AppColors.bloodRed.withValues(alpha: 0.3)
              : AppColors.border,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.bloodRedContainer,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.bloodRed.withValues(alpha: 0.25),
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  request.bloodGroup,
                  style: const TextStyle(
                    color: AppColors.bloodRed,
                    fontSize: 22,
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
                      request.hospitalName,
                      style: AppTypography.titleLarge.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 14,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${request.area}, ${request.district}',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: AppColors.borderLight),
          const SizedBox(height: AppSpacing.md),

          // Units & Status Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Units Requested',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${request.unitsRequested} ${request.unitsRequested == 1 ? 'unit' : 'units'} (${request.unitsCollected} collected)',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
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
                  color: isPending
                      ? AppColors.warningContainer
                      : (isCancelled
                            ? AppColors.errorContainer
                            : (isFulfilled
                                  ? AppColors.successContainer
                                  : AppColors.primaryContainer)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  isPending
                      ? 'Pending Review'
                      : (isCancelled
                            ? 'Cancelled'
                            : (isFulfilled ? 'Fulfilled' : 'Active Request')),
                  style: TextStyle(
                    color: isPending
                        ? AppColors.onWarningContainer
                        : (isCancelled
                              ? AppColors.onErrorContainer
                              : (isFulfilled
                                    ? AppColors.onSuccessContainer
                                    : AppColors.onPrimaryContainer)),
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),

          // Required Schedule
          Row(
            children: [
              const Icon(
                Icons.calendar_today_rounded,
                size: 14,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 6),
              Text(
                'Required: ${_formatDate(request.requiredDate)} at ${request.requiredTime}',
                style: AppTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsCard(BloodRequestModel request) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              const Text(
                'Request Information',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          _buildInfoRow('Reference ID', request.id),
          _buildInfoRow('Component Needed', request.componentType),
          _buildInfoRow('Medical Case', request.patientCondition),
          _buildInfoRow(
            'Reported Urgency',
            request.urgency == BloodUrgencyLevel.urgent ? 'Urgent' : 'Standard',
          ),
          _buildInfoRow(
            'Created',
            '${_formatDate(request.createdAt)} at ${request.createdAt.hour}:${request.createdAt.minute.toString().padLeft(2, '0')}',
          ),
          if (request.coordinationNote != null) ...[
            const SizedBox(height: 6),
            const Text(
              'Coordination Note:',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 2),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                request.coordinationNote!,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.navy,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildContactSection(
    BloodRequestModel request,
    DonationOfferModel? userOffer,
  ) {
    final isContactUnlocked =
        request.isCreatedByCurrentUser ||
        (userOffer != null && userOffer.isContactRevealed);
    final hasPendingOffer =
        userOffer != null && !userOffer.isContactRevealed;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                size: 16,
                color: AppColors.secondaryDark,
              ),
              const SizedBox(width: 6),
              const Text(
                'Contact & Coordination Privacy',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (isContactUnlocked) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.successContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.phone_rounded,
                        size: 15,
                        color: AppColors.onSuccessContainer,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Requester Contact: ${request.contactName} (${request.relationshipToPatient ?? 'Attendant'})',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onSuccessContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Phone: ${request.contactPhone}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.onSuccessContainer,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: request.contactPhone),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Copied ${request.contactPhone} to clipboard',
                              ),
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: AppColors.navy,
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.copy_rounded,
                          size: 14,
                          color: AppColors.onSuccessContainer,
                        ),
                        label: const Text(
                          'Copy Number',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.onSuccessContainer,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ] else if (hasPendingOffer) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Requester: ${request.contactName} (${request.relationshipToPatient ?? 'Attendant'})',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Phone: ${BloodCompatibilityHelper.maskPhoneNumber(request.contactPhone)} (Awaiting Handshake)',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Full contact number unlocks as soon as the requester accepts your donation offer.',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.privacy_tip_outlined,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Contact (${BloodCompatibilityHelper.maskPhoneNumber(request.contactPhone)}) is masked for privacy. Full phone coordination unlocks after mutual offer confirmation.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),

          // Anti-Scam Shield Banner
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.bloodRedContainer.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.bloodRed.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.gpp_maybe_rounded,
                  size: 16,
                  color: AppColors.bloodRed,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'সতর্কতা: রক্তদান সম্পূর্ণ বিনামূল্যে। যাতায়াত ভাড়া বা অন্য কোনো অজুহাতে অগ্রিম বিকাশ/নগদে টাকা পাঠাবেন না।',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.navy,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoordinationSection(
    BloodRequestModel request,
    DonationOfferModel? userOffer,
    List<DonationOfferModel> allOffers,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: const [
                    Icon(
                      Icons.people_outline_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Donation Coordination',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${allOffers.length} ${allOffers.length == 1 ? 'donor offer' : 'donor offers'}',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),

          if (allOffers.isNotEmpty && request.isCreatedByCurrentUser) ...[
            ...allOffers.map((offer) {
              final isPendingAccept =
                  offer.progress == DonationOfferProgress.offerSent;
              final displayedPhone = offer.isContactRevealed
                  ? offer.donorPhone
                  : BloodCompatibilityHelper.maskPhoneNumber(offer.donorPhone);
              return Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.bloodRedContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            offer.donorBloodGroup,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.bloodRed,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                offer.donorName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                'Phone: $displayedPhone • ${_getOfferStatusText(offer.progress)}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (offer.isContactRevealed) ...[
                          TextButton.icon(
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(text: offer.donorPhone),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Copied donor phone ${offer.donorPhone}',
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: AppColors.navy,
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.copy_rounded,
                              size: 13,
                              color: AppColors.primary,
                            ),
                            label: const Text(
                              'Copy Number',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        if (isPendingAccept) ...[
                          FilledButton.icon(
                            onPressed: () {
                              _controller.acceptOffer(offer.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Donor offer accepted! Phone number unlocked for coordination.',
                                  ),
                                  backgroundColor: AppColors.success,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                            icon: const Icon(Icons.check_rounded, size: 15),
                            label: const Text(
                              'Accept Offer',
                              style: TextStyle(fontSize: 11.5),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.success,
                              minimumSize: const Size(0, 34),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        OutlinedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => DonationTrackingScreen(
                                  request: request,
                                  offer: offer,
                                ),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 34),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                          ),
                          child: const Text(
                            'Open Timeline',
                            style: TextStyle(fontSize: 11.5),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ] else if (userOffer != null) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.volunteer_activism_rounded,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Your Offer is Active',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          'Latest: ${_getOfferStatusText(userOffer.progress)}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DonationTrackingScreen(
                            request: request,
                            offer: userOffer,
                          ),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      side: const BorderSide(color: AppColors.primary),
                    ),
                    child: const Text(
                      'Open Timeline',
                      style: TextStyle(fontSize: 11.5),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            Text(
              request.isCreatedByCurrentUser
                  ? 'No voluntary donor offers received yet. Eligible donors in ${request.district} will see your request and coordinate here.'
                  : 'No donation offers submitted by you yet. You can volunteer to support this hospital request below.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
                fontSize: 11.5,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomAction(
    BloodRequestModel request,
    DonationOfferModel? userOffer,
    bool isPending,
    bool isFulfilled,
    bool isCancelled,
    List<DonationOfferModel> allOffers,
  ) {
    if (userOffer != null) {
      return AppButton.primary(
        label: 'View Donation Timeline & Coordination',
        icon: Icons.timeline_rounded,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  DonationTrackingScreen(request: request, offer: userOffer),
            ),
          );
        },
      );
    }

    if (isPending) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton(
            onPressed: null,
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
            child: const Text('This request is pending review'),
          ),
          if (request.isCreatedByCurrentUser) ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton.primary(
              label: 'Verify & Activate Request Now',
              icon: Icons.verified_rounded,
              onPressed: () {
                _controller.updateRequestStatus(
                  request.id,
                  BloodRequestStatus.active,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Blood request activated and visible to voluntary donors.',
                    ),
                    backgroundColor: AppColors.success,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
          ],
        ],
      );
    }

    if (isCancelled) {
      return OutlinedButton(
        onPressed: null,
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
        child: const Text('This request has been cancelled'),
      );
    }

    if (isFulfilled) {
      return OutlinedButton(
        onPressed: null,
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
        child: const Text('This request has been fulfilled'),
      );
    }

    if (request.isCreatedByCurrentUser) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (allOffers.isNotEmpty) ...[
            AppButton.primary(
              label: 'View Donor Coordination (${allOffers.length} offer)',
              icon: Icons.handshake_rounded,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DonationTrackingScreen(
                      request: request,
                      offer: allOffers.first,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          AppButton(
            label: 'Mark Request Fulfilled',
            icon: Icons.check_circle_outline_rounded,
            onPressed: () {
              _controller.updateRequestStatus(
                request.id,
                BloodRequestStatus.fulfilled,
              );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Blood request marked as fulfilled.'),
                  backgroundColor: AppColors.success,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            icon: const Icon(Icons.cancel_outlined, size: 18),
            label: const Text('Cancel Request'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error),
              minimumSize: const Size(0, 46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => _confirmCancelRequest(request),
          ),
        ],
      );
    }

    return AppButton(
      label: 'I want to donate',
      icon: Icons.favorite_rounded,
      onPressed: () => _handleDonate(request),
    );
  }

  Future<void> _confirmCancelRequest(BloodRequestModel request) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Blood Request?'),
        content: const Text(
          'Are you sure you want to cancel this request? It will no longer appear as active to voluntary donors.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep Active'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Yes, Cancel Request'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      _controller.updateRequestStatus(request.id, BloodRequestStatus.cancelled);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Blood request has been cancelled.'),
          backgroundColor: AppColors.navy,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
        ],
      ),
    );
  }

  String _getOfferStatusText(DonationOfferProgress progress) {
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
        return 'Donation reported complete';
      case DonationOfferProgress.unableToProceed:
        return 'Unable to proceed';
      case DonationOfferProgress.withdrawn:
        return 'Withdrawn';
    }
  }
}

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../blood_requests/data/blood_state_controller.dart';
import '../../../blood_requests/data/models/blood_request_model.dart';
import '../../../blood_requests/presentation/screens/request_details_screen.dart';
import '../../../blood_requests/presentation/widgets/blood_request_bottom_sheet.dart';

/// Tab 3: Blood Requests screen for Patient Dashboard.
class BloodRequestsDashboardTab extends StatelessWidget {
  const BloodRequestsDashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = BloodStateController();

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final allRequests = controller.requests;
        final myRequests = allRequests
            .where((r) => r.isCreatedByCurrentUser)
            .toList();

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

        return SingleChildScrollView(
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
                  // Heading & Create Button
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
                              'Track voluntary requests and coordination',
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
                        ),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Create request'),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // Privacy & Verification Guideline Card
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
                          Icons.security_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Voluntary support only. Donor numbers are kept private. Hospital staff verify blood suitability directly at transfusion facilities.',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  if (myRequests.isEmpty)
                    _buildEmptyState(context)
                  else ...[
                    // Active Requests Section
                    if (activeRequests.isNotEmpty) ...[
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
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
                      const SizedBox(height: AppSpacing.sm),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: activeRequests.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          final request = activeRequests[index];
                          return _DashboardBloodRequestCard(
                            request: request,
                            onViewDetails: () =>
                                _openRequestDetails(context, request),
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.xl),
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
                      const SizedBox(height: AppSpacing.sm),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: historyRequests.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          final request = historyRequests[index];
                          return _DashboardBloodRequestCard(
                            request: request,
                            onViewDetails: () =>
                                _openRequestDetails(context, request),
                          );
                        },
                      ),
                    ],
                  ],

                  const SizedBox(height: 96),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xxl,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppSpacing.roundedLg,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.bloodRedContainer.withValues(alpha: 0.5),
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
}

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
      statusBg = AppColors.secondaryContainer;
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

    return AppCard(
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
                  color: AppColors.bloodRedContainer,
                  borderRadius: AppSpacing.roundedSm,
                  border: Border.all(
                    color: AppColors.bloodRed.withValues(alpha: 0.3),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  request.bloodGroup,
                  style: AppTypography.titleLarge.copyWith(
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
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.sm),
          const Divider(height: 1, color: AppColors.borderSubtle),
          const SizedBox(height: AppSpacing.sm),

          // Details row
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

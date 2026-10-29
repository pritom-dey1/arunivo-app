import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../appointments/data/appointments_state_controller.dart';
import '../../../appointments/data/models/appointment_model.dart';
import '../../../blood_requests/data/blood_state_controller.dart';
import '../../../blood_requests/data/models/blood_request_model.dart';
import '../../../blood_requests/presentation/screens/request_details_screen.dart';
import '../../../donors/presentation/widgets/donor_onboarding_sheet.dart';
import '../../../donors/presentation/widgets/donor_profile_sheet.dart';

/// Tab 0: Dashboard Overview Landing Screen.
///
/// Provides a calm, well-organized personal healthcare summary:
/// - Patient identity card.
/// - Quick workspace shortcuts to navigate to appointments, blood, and settings.
/// - Prominent upcoming appointment card with quick details action.
/// - Blood coordination / voluntary donor preview card.
class DashboardOverviewTab extends StatelessWidget {
  final ValueChanged<int> onSwitchTab;
  final VoidCallback onFindDoctor;

  const DashboardOverviewTab({
    super.key,
    required this.onSwitchTab,
    required this.onFindDoctor,
  });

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

  @override
  Widget build(BuildContext context) {
    final appointmentsController = AppointmentsStateController();
    final bloodController = BloodStateController();

    return ListenableBuilder(
      listenable: Listenable.merge([appointmentsController, bloodController]),
      builder: (context, _) {
        final appointments = appointmentsController.appointments;
        final upcomingAppointments = appointments
            .where(
              (a) =>
                  a.status == AppointmentStatus.confirmed ||
                  a.status == AppointmentStatus.pending,
            )
            .toList();

        final userRequests = bloodController.requests
            .where((r) => r.isCreatedByCurrentUser)
            .toList();
        final activeRequests = userRequests
            .where(
              (r) =>
                  r.status != BloodRequestStatus.fulfilled &&
                  r.status != BloodRequestStatus.cancelled,
            )
            .toList();

        final hasDonor = bloodController.hasDonorProfile;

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
                  // 1. Patient Profile Summary Card
                  _buildPatientProfileCard(context),

                  const SizedBox(height: AppSpacing.lg),

                  // 2. Quick Workspace Care Shortcuts
                  _buildCareShortcuts(
                    context,
                    upcomingCount: upcomingAppointments.length,
                    activeRequestsCount: activeRequests.length,
                    isDonor: hasDonor,
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // 3. Upcoming Appointment Spotlight
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Upcoming Appointment',
                          style: AppTypography.titleMedium.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.navy,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      TextButton(
                        onPressed: () => onSwitchTab(1),
                        child: Text(
                          'View all (${appointments.length})',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),

                  if (upcomingAppointments.isEmpty)
                    _buildNoUpcomingCard(context)
                  else
                    _buildUpcomingSpotlightCard(
                      context,
                      upcomingAppointments.first,
                    ),

                  const SizedBox(height: AppSpacing.xl),

                  // 4. Blood Coordination & Donor Spotlight
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Voluntary Blood Support',
                          style: AppTypography.titleMedium.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.navy,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      TextButton(
                        onPressed: () => onSwitchTab(2),
                        child: const Text(
                          'Open Blood Hub',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),

                  _buildBloodSpotlightCard(
                    context,
                    activeRequests: activeRequests,
                    hasDonor: hasDonor,
                    bloodController: bloodController,
                  ),

                  // Clearance for the floating pill nav bar
                  const SizedBox(height: 96),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPatientProfileCard(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.25),
                width: 2,
              ),
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/patient_avatar.jpg',
                width: 52,
                height: 52,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: AppColors.primaryContainer,
                    alignment: Alignment.center,
                    child: Text(
                      'JD',
                      style: AppTypography.titleMedium.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Patient Guest', style: AppTypography.titleMedium),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 13,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Text(
                      'Bangladesh',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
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
                    'Prototype Session • UI Demo',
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
    );
  }

  Widget _buildCareShortcuts(
    BuildContext context, {
    required int upcomingCount,
    required int activeRequestsCount,
    required bool isDonor,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - AppSpacing.sm) / 2;

        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            _buildShortcutTile(
              width: cardWidth,
              title: 'Appointment',
              value: '$upcomingCount Upcoming',
              icon: Icons.calendar_today_rounded,
              color: AppColors.primary,
              onTap: () => onSwitchTab(1),
            ),
            _buildShortcutTile(
              width: cardWidth,
              title: 'Blood Support',
              value: activeRequestsCount > 0
                  ? '$activeRequestsCount Active'
                  : (isDonor ? 'Donor Active' : 'Get Help'),
              icon: Icons.water_drop_rounded,
              color: AppColors.bloodRed,
              onTap: () => onSwitchTab(2),
            ),
            _buildShortcutTile(
              width: cardWidth,
              title: 'Donor Profile',
              value: isDonor ? 'Registered' : 'Join as donor',
              icon: Icons.volunteer_activism_rounded,
              color: AppColors.secondary,
              onTap: () {
                if (isDonor) {
                  DonorProfileSheet.show(context);
                } else {
                  DonorOnboardingBottomSheet.show(context);
                }
              },
            ),
            _buildShortcutTile(
              width: cardWidth,
              title: 'Setting',
              value: 'Preferences & info',
              icon: Icons.settings_outlined,
              color: AppColors.navy,
              onTap: () => onSwitchTab(3),
            ),
          ],
        );
      },
    );
  }

  Widget _buildShortcutTile({
    required double width,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: width,
      child: Material(
        color: AppColors.surface,
        borderRadius: AppSpacing.roundedMd,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppSpacing.roundedMd,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.borderSubtle),
              borderRadius: AppSpacing.roundedMd,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNoUpcomingCard(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.calendar_month_outlined,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'No upcoming appointments',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                Text(
                  'Book a chamber visit with a verified doctor',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          TextButton(
            onPressed: onFindDoctor,
            child: const Text(
              'Find Doctor',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingSpotlightCard(
    BuildContext context,
    AppointmentModel appointment,
  ) {
    return AppCard(
      onTap: () => onSwitchTab(1),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.primaryContainer,
                backgroundImage: AssetImage(appointment.doctorAvatar),
                onBackgroundImageError: (exception, stackTrace) {},
                child: appointment.doctorAvatar.isEmpty
                    ? Text(
                        appointment.doctorName.isNotEmpty
                            ? appointment.doctorName[0]
                            : 'D',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      )
                    : null,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appointment.doctorName,
                      style: AppTypography.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      appointment.specialty,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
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
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  appointment.status.name.toUpperCase(),
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Divider(height: 1, color: AppColors.borderSubtle),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              const Icon(
                Icons.access_time_rounded,
                size: 13,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '${_formatDate(appointment.dateTime)} • ${appointment.timeSlot}',
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 12,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBloodSpotlightCard(
    BuildContext context, {
    required List activeRequests,
    required bool hasDonor,
    required BloodStateController bloodController,
  }) {
    if (activeRequests.isNotEmpty) {
      final request = activeRequests.first;
      return AppCard(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RequestDetailsScreen(requestId: request.id),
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
                Icons.water_drop_rounded,
                color: AppColors.bloodRed,
                size: 22,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.bloodRed,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          request.bloodGroup,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          request.hospitalName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Active request • ${request.unitsRequested} units needed',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textMuted,
              size: 20,
            ),
          ],
        ),
      );
    }

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.bloodRedContainer.withValues(alpha: 0.6),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.volunteer_activism_rounded,
              color: AppColors.bloodRed,
              size: 22,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasDonor
                      ? 'You are a Registered Donor'
                      : 'Be a Voluntary Donor',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                Text(
                  hasDonor
                      ? 'Your profile is ready to help patients in emergency'
                      : 'Join voluntary blood network across Bangladesh',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          TextButton(
            onPressed: () {
              if (hasDonor) {
                DonorProfileSheet.show(context);
              } else {
                DonorOnboardingBottomSheet.show(context);
              }
            },
            child: Text(
              hasDonor ? 'Profile' : 'Register',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

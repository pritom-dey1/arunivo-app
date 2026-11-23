import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../appointments/data/appointments_state_controller.dart';
import '../../../appointments/data/models/appointment_model.dart';
import '../../../blood_requests/data/blood_state_controller.dart';
import '../../../blood_requests/data/models/blood_request_model.dart';
import '../../../blood_requests/presentation/screens/request_details_screen.dart';
import '../../../donors/presentation/widgets/donor_onboarding_sheet.dart';
import '../../../donors/presentation/widgets/donor_profile_sheet.dart';
import '../widgets/appointment_calendar_strip.dart';
import '../widgets/glass_summary_card.dart';
import '../widgets/health_activity_graph_card.dart';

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

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            await Future.wait([
              appointmentsController.loadFromDatabase(),
              bloodController.loadFromDatabase(),
            ]);
          },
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
                  // 1. Health Activity & Trend Graph Card (at the very top)
                  HealthActivityGraphCard(
                    totalAppointments: appointments.length,
                    totalPrescriptions:
                        appointmentsController.prescriptions.length,
                    appointments: appointments,
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // 2. Signature Frosted Glass Summary Card
                  GlassSummaryCard(
                    upcomingCount: upcomingAppointments.length,
                    prescriptionsCount:
                        appointmentsController.prescriptions.length,
                    isDonor: hasDonor,
                    onAppointmentsTap: () => onSwitchTab(1),
                    onBloodTap: () => onSwitchTab(2),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // 3. Interactive Appointment Calendar Strip
                  AppointmentCalendarStrip(
                    appointments: appointments,
                    onAppointmentTap: (apt) => onSwitchTab(1),
                    onFindDoctorTap: onFindDoctor,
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
          ),
        );
      },
    );
  }

  Widget _buildNoUpcomingCard(BuildContext context) {
    return GlassCard(
      accentColor: AppColors.primary,
      borderRadius: 20,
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

  Widget _buildDoctorAvatar(
    String avatarSource,
    String doctorName, {
    double radius = 20,
  }) {
    final cleaned = doctorName
        .replaceAll(RegExp(r'^Dr\.\s*', caseSensitive: false), '')
        .trim();
    final parts = cleaned.split(RegExp(r'\s+'));
    final initials = parts.length >= 2 &&
            parts.first.isNotEmpty &&
            parts.last.isNotEmpty
        ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
        : (cleaned.isNotEmpty ? cleaned[0].toUpperCase() : 'DR');

    ImageProvider? imageProvider;
    if (avatarSource.startsWith('http')) {
      imageProvider = NetworkImage(avatarSource);
    } else if (avatarSource.startsWith('assets/')) {
      imageProvider = AssetImage(avatarSource);
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.primaryContainer,
      backgroundImage: imageProvider,
      onBackgroundImageError: imageProvider != null ? (_, _) {} : null,
      child: imageProvider == null
          ? Text(
              initials,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            )
          : null,
    );
  }

  Widget _buildUpcomingSpotlightCard(
    BuildContext context,
    AppointmentModel appointment,
  ) {
    return GlassCard(
      onTap: () => onSwitchTab(1),
      accentColor: AppColors.primary,
      borderRadius: 20,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildDoctorAvatar(
                appointment.doctorAvatar,
                appointment.doctorName,
                radius: 20,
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
      return GlassCard(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RequestDetailsScreen(requestId: request.id),
            ),
          );
        },
        accentColor: AppColors.bloodRed,
        borderRadius: 20,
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

    return GlassCard(
      accentColor: AppColors.bloodRed,
      borderRadius: 20,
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

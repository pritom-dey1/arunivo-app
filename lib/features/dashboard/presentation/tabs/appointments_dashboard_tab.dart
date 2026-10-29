import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../appointments/data/appointments_state_controller.dart';
import '../../../appointments/data/models/appointment_model.dart';

/// Tab 1: Appointments Landing Screen for the Patient Dashboard.
class AppointmentsDashboardTab extends StatefulWidget {
  final VoidCallback onFindDoctor;
  final ValueChanged<int>? onSwitchTab;

  const AppointmentsDashboardTab({
    super.key,
    required this.onFindDoctor,
    this.onSwitchTab,
  });

  @override
  State<AppointmentsDashboardTab> createState() =>
      _AppointmentsDashboardTabState();
}

class _AppointmentsDashboardTabState extends State<AppointmentsDashboardTab> {
  int _selectedFilterIndex = 0; // 0: Upcoming, 1: Past, 2: Cancelled

  @override
  Widget build(BuildContext context) {
    final controller = AppointmentsStateController();

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final allAppointments = controller.appointments;

        final upcomingList = allAppointments
            .where(
              (a) =>
                  a.status == AppointmentStatus.confirmed ||
                  a.status == AppointmentStatus.pending,
            )
            .toList();
        final pastList = allAppointments
            .where((a) => a.status == AppointmentStatus.completed)
            .toList();
        final cancelledList = allAppointments
            .where((a) => a.status == AppointmentStatus.cancelled)
            .toList();

        final currentList = _selectedFilterIndex == 0
            ? upcomingList
            : _selectedFilterIndex == 1
            ? pastList
            : cancelledList;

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
                  // 1. Patient Profile Summary Card (reused from overview)
                  _buildPatientProfileCard(context),

                  const SizedBox(height: AppSpacing.lg),

                  // 2. Quick Care Workspace Shortcuts / Counters
                  _buildCareShortcuts(
                    context,
                    upcomingCount: upcomingList.length,
                    prescriptionsCount: controller.prescriptions.length,
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // 3. Section Heading
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'My appointments',
                        style: AppTypography.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        'Consultation bookings & chamber schedules',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // 4. Filter Chips
                  _buildFilterChips(
                    upcomingCount: upcomingList.length,
                    pastCount: pastList.length,
                    cancelledCount: cancelledList.length,
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // 5. Appointments List or Empty State
                  if (currentList.isEmpty)
                    _buildEmptyState(context)
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: currentList.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final appointment = currentList[index];
                        return _AppointmentCard(
                          appointment: appointment,
                          onViewDetails: () =>
                              _showAppointmentDetails(context, appointment),
                        );
                      },
                    ),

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
    required int prescriptionsCount,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 420;
        final cardWidth = isNarrow
            ? (constraints.maxWidth - AppSpacing.sm) / 2
            : (constraints.maxWidth - AppSpacing.sm * 3) / 4;

        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            _buildShortcutTile(
              width: cardWidth,
              title: 'My Appointments',
              value: '$upcomingCount Active',
              icon: Icons.calendar_today_rounded,
              color: AppColors.primary,
              onTap: () => setState(() => _selectedFilterIndex = 0),
            ),
            _buildShortcutTile(
              width: cardWidth,
              title: 'My Prescriptions',
              value: '$prescriptionsCount Records',
              icon: Icons.receipt_long_rounded,
              color: AppColors.secondary,
              onTap: () => widget.onSwitchTab?.call(1),
            ),
            _buildShortcutTile(
              width: cardWidth,
              title: 'Donor Profile & Status',
              value: 'Voluntary',
              icon: Icons.water_drop_rounded,
              color: AppColors.bloodRed,
              onTap: () => widget.onSwitchTab?.call(3),
            ),
            _buildShortcutTile(
              width: cardWidth,
              title: 'Settings & Privacy',
              value: 'Manage',
              icon: Icons.settings_outlined,
              color: AppColors.navy,
              onTap: () => widget.onSwitchTab?.call(4),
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
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.borderSubtle),
              borderRadius: AppSpacing.roundedMd,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelSmall.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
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

  Widget _buildFilterChips({
    required int upcomingCount,
    required int pastCount,
    required int cancelledCount,
  }) {
    final filters = [
      'Upcoming ($upcomingCount)',
      'Past ($pastCount)',
      'Cancelled ($cancelledCount)',
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(filters.length, (index) {
          final isSelected = _selectedFilterIndex == index;
          return Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: FilterChip(
              selected: isSelected,
              label: Text(filters[index]),
              labelStyle: AppTypography.labelSmall.copyWith(
                color: isSelected ? AppColors.primary : AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
              backgroundColor: AppColors.surface,
              selectedColor: AppColors.primaryContainer.withValues(alpha: 0.6),
              side: BorderSide(
                color: isSelected ? AppColors.primary : AppColors.borderSubtle,
                width: isSelected ? 1.4 : 1.0,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              onSelected: (_) => setState(() => _selectedFilterIndex = index),
            ),
          );
        }),
      ),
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
              color: AppColors.primaryContainer.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.calendar_today_outlined,
              color: AppColors.primary,
              size: 32,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text('No appointments yet', style: AppTypography.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            _selectedFilterIndex == 0
                ? 'Book an online video consultation with a verified specialist to see your schedule here.'
                : 'No records found in this view.',
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Find a doctor',
            icon: Icons.search_rounded,
            onPressed: widget.onFindDoctor,
          ),
        ],
      ),
    );
  }

  void _showAppointmentDetails(
    BuildContext context,
    AppointmentModel appointment,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) => _AppointmentDetailsModal(
        appointment: appointment,
        onViewPrescription: (rxId) {
          Navigator.pop(modalContext);
          widget.onSwitchTab?.call(1);
        },
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final AppointmentModel appointment;
  final VoidCallback onViewDetails;

  const _AppointmentCard({
    required this.appointment,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    Color statusBg;
    String statusLabel;

    switch (appointment.status) {
      case AppointmentStatus.confirmed:
        statusColor = AppColors.primary;
        statusBg = AppColors.primaryContainer;
        statusLabel = 'Confirmed';
        break;
      case AppointmentStatus.completed:
        statusColor = AppColors.secondary;
        statusBg = AppColors.secondaryContainer;
        statusLabel = 'Completed';
        break;
      case AppointmentStatus.cancelled:
        statusColor = AppColors.textSecondary;
        statusBg = AppColors.surfaceVariant;
        statusLabel = 'Cancelled';
        break;
      case AppointmentStatus.pending:
        statusColor = const Color(0xFFD97706);
        statusBg = const Color(0xFFFEF3C7);
        statusLabel = 'Pending';
        break;
    }

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Doctor Avatar
              CircleAvatar(
                radius: 24,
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
              const SizedBox(width: AppSpacing.md),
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
                    const SizedBox(height: 4),
                    Text(
                      'Ref: ${appointment.referenceNumber}',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              // Status Badge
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
                  statusLabel,
                  style: AppTypography.labelSmall.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: AppColors.borderSubtle),
          const SizedBox(height: AppSpacing.sm),
          // Time & Location Info
          Row(
            children: [
              const Icon(
                Icons.access_time_rounded,
                size: 14,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  '${_formatDate(appointment.dateTime)} • ${appointment.timeSlot}',
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(
                Icons.videocam_outlined,
                size: 14,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  appointment.chamberOrHospital,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          // Actions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (appointment.hasPrescription)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryContainer.withValues(alpha: 0.5),
                    borderRadius: AppSpacing.roundedSm,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.receipt_long_rounded,
                        size: 12,
                        color: AppColors.secondary,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        'Prescription ready',
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.secondary,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                )
              else
                const SizedBox.shrink(),
              TextButton.icon(
                onPressed: onViewDetails,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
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
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }
}

class _AppointmentDetailsModal extends StatefulWidget {
  final AppointmentModel appointment;
  final ValueChanged<String>? onViewPrescription;

  const _AppointmentDetailsModal({
    required this.appointment,
    this.onViewPrescription,
  });

  @override
  State<_AppointmentDetailsModal> createState() =>
      _AppointmentDetailsModalState();
}

class _AppointmentDetailsModalState extends State<_AppointmentDetailsModal> {
  late AppointmentModel _currentAppointment;

  @override
  void initState() {
    super.initState();
    _currentAppointment = widget.appointment;
  }

  @override
  Widget build(BuildContext context) {
    final appointment = _currentAppointment;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.borderSubtle,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Title and Reference
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Appointment Details', style: AppTypography.titleLarge),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              Text(
                'Reference ID: ${appointment.referenceNumber}',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.textMuted,
                ),
              ),

              const SizedBox(height: AppSpacing.md),
              const Divider(height: 1, color: AppColors.borderSubtle),
              const SizedBox(height: AppSpacing.md),

              // Doctor Summary
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.primaryContainer,
                    backgroundImage: AssetImage(appointment.doctorAvatar),
                    onBackgroundImageError: (exception, stackTrace) {},
                  ),
                  const SizedBox(width: AppSpacing.md),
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
                        Text(
                          'Fee: ৳ ${appointment.consultationFee.toInt()}',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.lg),

              // Schedule info
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: AppSpacing.roundedMd,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            '${_formatDate(appointment.dateTime)} • ${appointment.timeSlot}',
                            style: AppTypography.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        const Icon(
                          Icons.videocam_outlined,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            appointment.chamberOrHospital,
                            style: AppTypography.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Symptoms summary
              Text(
                'Reported Symptoms / Reason',
                style: AppTypography.labelLarge.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                appointment.symptomsSummary,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),

              if (appointment.isCancelled &&
                  appointment.cancellationReason != null) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    border: Border.all(color: const Color(0xFFFECACA)),
                    borderRadius: AppSpacing.roundedSm,
                  ),
                  child: Text(
                    'Cancellation Reason: ${appointment.cancellationReason}',
                    style: AppTypography.bodySmall.copyWith(
                      color: const Color(0xFF991B1B),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: AppSpacing.lg),

              // Status Timeline
              Text(
                'Status Timeline',
                style: AppTypography.labelLarge.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _buildTimeline(appointment),

              const SizedBox(height: AppSpacing.xl),

              // Actions
              if (appointment.hasPrescription) ...[
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      widget.onViewPrescription?.call(
                        appointment.prescriptionId!,
                      );
                    },
                    icon: const Icon(Icons.receipt_long_rounded),
                    label: const Text('View digital prescription'),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],

              if (appointment.isUpcoming) ...[
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.bloodRed,
                      side: const BorderSide(color: AppColors.bloodRed),
                    ),
                    onPressed: () => _confirmCancelAppointment(context),
                    icon: const Icon(Icons.cancel_outlined),
                    label: const Text('Cancel appointment (Demo preview)'),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],

              Center(
                child: Text(
                  'Local demo session • No external clinics are notified',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textMuted,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimeline(AppointmentModel appointment) {
    final isCancelled = appointment.isCancelled;
    final isCompleted = appointment.isCompleted;

    return Column(
      children: [
        _buildTimelineItem(
          title: 'Appointment Booked & Confirmed',
          subtitle: 'Verified specialist slot reserved',
          isDone: true,
          isLast: false,
        ),
        _buildTimelineItem(
          title: 'Consultation & Clinical Review',
          subtitle: isCompleted
              ? 'Completed online video session'
              : isCancelled
              ? 'Consultation cancelled'
              : 'Scheduled consultation session',
          isDone: isCompleted,
          isWarning: isCancelled,
          isLast: false,
        ),
        _buildTimelineItem(
          title: 'Prescription & Follow-up',
          subtitle: appointment.hasPrescription
              ? 'Finalized prescription provided'
              : 'Provided upon consultation completion',
          isDone: appointment.hasPrescription,
          isLast: true,
        ),
      ],
    );
  }

  Widget _buildTimelineItem({
    required String title,
    required String subtitle,
    required bool isDone,
    bool isWarning = false,
    required bool isLast,
  }) {
    final iconColor = isWarning
        ? const Color(0xFFDC2626)
        : isDone
        ? AppColors.primary
        : AppColors.textMuted;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(
              isWarning
                  ? Icons.cancel_rounded
                  : isDone
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 18,
              color: iconColor,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 24,
                color: isDone ? AppColors.primary : AppColors.borderSubtle,
              ),
          ],
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isDone
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                ),
              ),
              Text(
                subtitle,
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ],
    );
  }

  void _confirmCancelAppointment(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel Appointment?'),
        content: const Text(
          'This is a local demo cancellation. Your visit status will be marked as cancelled locally.\n\nNo real medical clinics will be charged or notified.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Keep Appointment'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.bloodRed),
            onPressed: () {
              Navigator.pop(dialogContext); // close dialog
              AppointmentsStateController().cancelAppointment(
                _currentAppointment.id,
                'Cancelled by patient in demo session',
              );
              setState(() {
                _currentAppointment = _currentAppointment.copyWith(
                  status: AppointmentStatus.cancelled,
                  cancellationReason: 'Cancelled by patient in demo session',
                );
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Appointment marked as cancelled in local demo.',
                  ),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Confirm Cancellation'),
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
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }
}

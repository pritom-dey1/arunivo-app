import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../appointments/data/appointments_state_controller.dart';
import '../../../appointments/data/models/appointment_model.dart';
import '../../../appointments/presentation/widgets/doctor_review_sheet.dart';
import '../../../prescriptions/data/models/prescription_model.dart';
import '../../../prescriptions/presentation/widgets/prescription_details_sheet.dart';

Widget _buildDoctorCircleAvatar(
  String avatarSource,
  String doctorName, {
  double radius = 24,
  Color backgroundColor = AppColors.primaryContainer,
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
    backgroundColor: backgroundColor,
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

/// Tab 1: Appointments & Prescriptions Landing Screen for the Patient Dashboard.
///
/// Features:
/// - 3 Content Sub-Tabs: Upcoming, History (with Doctor Review option), and Prescriptions.
/// - Signature frosted GlassCard UI for all appointments and digital Rx cards.
/// - Full interactive review modal with rating stars, feedback tags, and comment submission.
/// - Comprehensive prescription viewing with medications and clinical advice.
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
  // 0: Upcoming, 1: History, 2: Prescriptions
  int _selectedContentTab = 0;

  // History sub-filter: 0: All, 1: Completed, 2: Cancelled
  int _historyFilterIndex = 0;

  final TextEditingController _rxSearchController = TextEditingController();
  String _rxSearchQuery = '';

  @override
  void dispose() {
    _rxSearchController.dispose();
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
    final controller = AppointmentsStateController();

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final allAppointments = controller.appointments;
        final allPrescriptions = controller.prescriptions;

        final upcomingList = allAppointments.where((a) => a.isUpcoming).toList();
        final completedList =
            allAppointments.where((a) => a.isCompleted).toList();
        final cancelledList =
            allAppointments.where((a) => a.isCancelled).toList();
        final historyList = allAppointments
            .where((a) => a.isCompleted || a.isCancelled)
            .toList();

        final filteredHistory = _historyFilterIndex == 1
            ? completedList
            : _historyFilterIndex == 2
                ? cancelledList
                : historyList;

        final filteredPrescriptions = allPrescriptions.where((p) {
          if (_rxSearchQuery.isEmpty) return true;
          final q = _rxSearchQuery.toLowerCase();
          return p.doctorName.toLowerCase().contains(q) ||
              p.doctorSpecialty.toLowerCase().contains(q) ||
              p.referenceNumber.toLowerCase().contains(q);
        }).toList();

        return RefreshIndicator(
          color: AppColors.primary,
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
                  // 1. Section Title
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'My appointments',
                        style: AppTypography.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        'Consultations, digital prescriptions & doctor reviews',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // 2. Main Content Segment Tabs: Upcoming | History | Prescriptions
                  _buildContentSegmentBar(
                    upcomingCount: upcomingList.length,
                    historyCount: historyList.length,
                    prescriptionsCount: allPrescriptions.length,
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // 3. Tab Contents
                  if (_selectedContentTab == 0)
                    _buildUpcomingSection(context, upcomingList)
                  else if (_selectedContentTab == 1)
                    _buildHistorySection(
                      context,
                      historyList: filteredHistory,
                      completedCount: completedList.length,
                      cancelledCount: cancelledList.length,
                    )
                  else
                    _buildPrescriptionsSection(context, filteredPrescriptions),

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

  // Segment Tab Bar for [Upcoming] | [History] | [Prescriptions]
  Widget _buildContentSegmentBar({
    required int upcomingCount,
    required int historyCount,
    required int prescriptionsCount,
  }) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildSegmentButton(
              index: 0,
              label: 'Upcoming ($upcomingCount)',
              icon: Icons.event_available_rounded,
            ),
          ),
          Expanded(
            child: _buildSegmentButton(
              index: 1,
              label: 'History ($historyCount)',
              icon: Icons.history_rounded,
            ),
          ),
          Expanded(
            child: _buildSegmentButton(
              index: 2,
              label: 'Prescription ($prescriptionsCount)',
              icon: Icons.receipt_long_rounded,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentButton({
    required int index,
    required String label,
    required IconData icon,
  }) {
    final isSelected = _selectedContentTab == index;

    return GestureDetector(
      onTap: () => setState(() => _selectedContentTab = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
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
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: isSelected ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Tab 0: Upcoming Consultations
  Widget _buildUpcomingSection(
    BuildContext context,
    List<AppointmentModel> upcomingList,
  ) {
    if (upcomingList.isEmpty) {
      return _buildEmptyState(
        context,
        title: 'No upcoming appointments',
        message:
            'Book an online video consultation with a verified specialist to see your schedule here.',
        icon: Icons.calendar_today_outlined,
        actionLabel: 'Find a doctor',
        onAction: widget.onFindDoctor,
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: upcomingList.length,
      separatorBuilder: (context, index) =>
          const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final appointment = upcomingList[index];
        return _buildUpcomingAppointmentCard(context, appointment);
      },
    );
  }

  Widget _buildUpcomingAppointmentCard(
    BuildContext context,
    AppointmentModel appointment,
  ) {
    return GlassCard(
      accentColor: AppColors.primary,
      borderRadius: 20,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDoctorCircleAvatar(
                appointment.doctorAvatar,
                appointment.doctorName,
                radius: 24,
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
                    const SizedBox(height: 3),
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
                  appointment.status == AppointmentStatus.confirmed
                      ? 'Confirmed'
                      : 'Pending',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 10.5,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: AppColors.borderSubtle),
          const SizedBox(height: AppSpacing.sm),

          Row(
            children: [
              const Icon(
                Icons.access_time_rounded,
                size: 14,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  '${_formatDate(appointment.dateTime)} • ${appointment.timeSlot}',
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '৳ ${appointment.consultationFee.toInt()}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: AppColors.navy,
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
                    fontSize: 11.5,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.shield_outlined, size: 12, color: AppColors.primary),
                    SizedBox(width: 4),
                    Text(
                      'Verified Chamber',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: () => _showAppointmentDetails(context, appointment),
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

  // Tab 1: History Section (Completed & Cancelled with Review Option)
  Widget _buildHistorySection(
    BuildContext context, {
    required List<AppointmentModel> historyList,
    required int completedCount,
    required int cancelledCount,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Sub-chips: All | Past / Completed | Cancelled
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildHistoryFilterChip(
                index: 0,
                label: 'All (${completedCount + cancelledCount})',
              ),
              const SizedBox(width: AppSpacing.xs),
              _buildHistoryFilterChip(
                index: 1,
                label: 'Past ($completedCount)',
              ),
              const SizedBox(width: AppSpacing.xs),
              _buildHistoryFilterChip(
                index: 2,
                label: 'Cancelled ($cancelledCount)',
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        if (historyList.isEmpty)
          _buildEmptyState(
            context,
            title: 'No consultation history',
            message: 'Your completed or cancelled visits will appear here.',
            icon: Icons.history_rounded,
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: historyList.length,
            separatorBuilder: (context, index) =>
                const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final appointment = historyList[index];
              return _buildHistoryAppointmentCard(context, appointment);
            },
          ),
      ],
    );
  }

  Widget _buildHistoryFilterChip({required int index, required String label}) {
    final isSelected = _historyFilterIndex == index;

    return FilterChip(
      selected: isSelected,
      label: Text(label),
      labelStyle: TextStyle(
        fontSize: 11.5,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        color: isSelected ? AppColors.primary : AppColors.textPrimary,
      ),
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.primaryContainer.withValues(alpha: 0.6),
      side: BorderSide(
        color: isSelected ? AppColors.primary : AppColors.borderSubtle,
        width: isSelected ? 1.4 : 1.0,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: (_) => setState(() => _historyFilterIndex = index),
    );
  }

  Widget _buildHistoryAppointmentCard(
    BuildContext context,
    AppointmentModel appointment,
  ) {
    final isCompleted = appointment.isCompleted;
    final isCancelled = appointment.isCancelled;

    final accentColor = isCompleted
        ? AppColors.secondary
        : (isCancelled ? AppColors.textSecondary : AppColors.primary);

    return GlassCard(
      accentColor: accentColor,
      borderRadius: 20,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDoctorCircleAvatar(
                appointment.doctorAvatar,
                appointment.doctorName,
                radius: 24,
                backgroundColor: isCompleted
                    ? AppColors.secondaryContainer.withValues(alpha: 0.6)
                    : AppColors.surfaceVariant,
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
                    const SizedBox(height: 3),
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
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: isCompleted
                      ? AppColors.secondaryContainer
                      : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isCompleted ? 'Completed' : 'Cancelled',
                  style: AppTypography.labelSmall.copyWith(
                    color: isCompleted
                        ? AppColors.secondary
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 10.5,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: AppColors.borderSubtle),
          const SizedBox(height: AppSpacing.sm),

          Row(
            children: [
              const Icon(
                Icons.calendar_month_outlined,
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
              Text(
                '৳ ${appointment.consultationFee.toInt()}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                  color: AppColors.navy,
                ),
              ),
            ],
          ),

          // Cancellation note if cancelled
          if (isCancelled && appointment.cancellationReason != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: Text(
                'Cancelled: ${appointment.cancellationReason}',
                style: const TextStyle(fontSize: 11, color: Color(0xFF991B1B)),
              ),
            ),
          ],

          // Rating & Review Display or Action for Completed Appointments
          if (isCompleted) ...[
            const SizedBox(height: AppSpacing.sm),
            if (appointment.isReviewed)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Row(
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (starIdx) {
                        final isFilled =
                            starIdx < (appointment.rating ?? 0).round();
                        return Icon(
                          isFilled
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          size: 15,
                          color: const Color(0xFFF59E0B),
                        );
                      }),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${appointment.rating!.toStringAsFixed(1)} • ${appointment.reviewComment ?? "Consultation reviewed"}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF92400E),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => DoctorReviewSheet.show(
                        context,
                        appointment: appointment,
                      ),
                      child: const Text(
                        'Edit',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.90)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.star_outline_rounded,
                      size: 18,
                      color: Color(0xFFF59E0B),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'How was your consultation experience?',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFF59E0B),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => DoctorReviewSheet.show(
                        context,
                        appointment: appointment,
                      ),
                      child: const Text(
                        'Review',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],

          const SizedBox(height: AppSpacing.md),

          // Bottom Action Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (appointment.hasPrescription)
                InkWell(
                  onTap: () {
                    final rx = AppointmentsStateController()
                        .getPrescriptionById(appointment.prescriptionId!);
                    if (rx != null) {
                      PrescriptionDetailsSheet.show(context, prescription: rx);
                    }
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(
                          Icons.receipt_long_rounded,
                          size: 13,
                          color: AppColors.secondary,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'View Rx',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.secondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                const SizedBox.shrink(),
              TextButton.icon(
                onPressed: () => _showAppointmentDetails(context, appointment),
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

  // Tab 2: Prescriptions Section
  Widget _buildPrescriptionsSection(
    BuildContext context,
    List<PrescriptionModel> prescriptions,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search & Filter Box
        TextField(
          controller: _rxSearchController,
          onChanged: (val) => setState(() => _rxSearchQuery = val),
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: 'Search prescription by doctor or ref ID...',
            hintStyle: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
            prefixIcon: const Icon(Icons.search_rounded, size: 18),
            suffixIcon: _rxSearchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded, size: 16),
                    onPressed: () {
                      _rxSearchController.clear();
                      setState(() => _rxSearchQuery = '');
                    },
                  )
                : null,
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.borderSubtle),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.borderSubtle),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        if (prescriptions.isEmpty)
          _buildEmptyState(
            context,
            title: 'No prescriptions found',
            message: _rxSearchQuery.isNotEmpty
                ? 'No digital prescriptions match your search term.'
                : 'Digital prescriptions issued by doctors will appear here automatically.',
            icon: Icons.receipt_long_outlined,
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: prescriptions.length,
            separatorBuilder: (context, index) =>
                const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final rx = prescriptions[index];
              return _buildPrescriptionCard(context, rx);
            },
          ),
      ],
    );
  }

  Widget _buildPrescriptionCard(
    BuildContext context,
    PrescriptionModel prescription,
  ) {
    final isAmended = prescription.status == PrescriptionStatus.amended;

    return GlassCard(
      accentColor: AppColors.secondary,
      borderRadius: 20,
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: () => PrescriptionDetailsSheet.show(context, prescription: prescription),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: isAmended
                      ? const Color(0xFFFEF3C7)
                      : AppColors.secondaryContainer.withValues(alpha: 0.7),
                  borderRadius: AppSpacing.roundedSm,
                ),
                child: Icon(
                  Icons.receipt_long_rounded,
                  color: isAmended
                      ? const Color(0xFFD97706)
                      : AppColors.secondary,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      prescription.doctorName,
                      style: AppTypography.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      prescription.doctorSpecialty,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      prescription.doctorBmdc,
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 10,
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
                  color: isAmended
                      ? const Color(0xFFFEF3C7)
                      : AppColors.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isAmended
                      ? 'v${prescription.versionNumber} Amended'
                      : 'Finalized',
                  style: AppTypography.labelSmall.copyWith(
                    color: isAmended
                        ? const Color(0xFFB45309)
                        : AppColors.secondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: AppColors.borderSubtle),
          const SizedBox(height: AppSpacing.sm),

          // Date & Ref ID
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.event_note_rounded,
                    size: 13,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(prescription.prescriptionDate),
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Text(
                'ID: ${prescription.referenceNumber}',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),

          const SizedBox(height: 4),

          // Clinical impression preview
          Text(
            prescription.clinicalImpression,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontSize: 11.5,
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          // Medications preview pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withValues(alpha: 0.90)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.medication_rounded,
                  size: 14,
                  color: AppColors.secondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${prescription.medications.length} Medications prescribed',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.navy,
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context, {
    required String title,
    required String message,
    required IconData icon,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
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
            child: Icon(icon, color: AppColors.primary, size: 30),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(title, style: AppTypography.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: actionLabel,
              icon: Icons.search_rounded,
              onPressed: onAction,
            ),
          ],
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
          final rx =
              AppointmentsStateController().getPrescriptionById(rxId);
          if (rx != null) {
            PrescriptionDetailsSheet.show(context, prescription: rx);
          }
        },
      ),
    );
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
        child: Theme(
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
                  _buildDoctorCircleAvatar(
                    appointment.doctorAvatar,
                    appointment.doctorName,
                    radius: 26,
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
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Row(
                            children: [
                              const Icon(
                                Icons.videocam_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  'Connecting to consultation room with ${appointment.doctorName}...',
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                          backgroundColor: AppColors.primary,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.videocam_rounded),
                    label: const Text(
                      'Join Consultation',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],

              Center(
                child: Text(
                  'Arunivo verified consultation • Synced with your account',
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
}

/// Custom scroll behavior that completely removes scrollbars and overscroll indicators.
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

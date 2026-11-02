import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/glass_card.dart';

/// Doctor Appointments Dashboard Tab:
///
/// Features:
/// - Sub-filters: All, Upcoming, Completed, Cancelled.
/// - Today's Schedule Overview metrics banner.
/// - Detailed Patient queue & appointment cards.
/// - Interactive modal sheet with complete patient medical context.
class DoctorAppointmentsDashboardTab extends StatefulWidget {
  final VoidCallback? onScheduleChamber;

  const DoctorAppointmentsDashboardTab({super.key, this.onScheduleChamber});

  @override
  State<DoctorAppointmentsDashboardTab> createState() =>
      _DoctorAppointmentsDashboardTabState();
}

class _DoctorAppointmentsDashboardTabState
    extends State<DoctorAppointmentsDashboardTab> {
  int _selectedFilterIndex = 0; // 0: All, 1: Upcoming, 2: Completed, 3: Cancelled

  final List<Map<String, dynamic>> _appointments = [
    {
      'patientName': 'Nasreen Akter',
      'patientDetails': '32 yrs • Female • Banani, Dhaka',
      'timeSlot': '11:15 AM (Next)',
      'visitType': 'Follow-Up Visit',
      'status': 'Waiting in Chamber',
      'statusColor': const Color(0xFF10B981),
      'statusBgColor': const Color(0xFFD1FAE5),
      'chiefComplaint': 'Blood pressure monitoring & medication adjustment',
      'category': 'Upcoming',
      'isPriority': true,
      'isOnline': false,
    },
    {
      'patientName': 'Rafiqul Islam',
      'patientDetails': '45 yrs • Male • Gulshan-2, Dhaka',
      'timeSlot': '10:30 AM',
      'visitType': 'In-Person Consultation',
      'status': 'Confirmed',
      'statusColor': AppColors.primary,
      'statusBgColor': AppColors.primaryContainer,
      'chiefComplaint': 'Persistent fever and joint aches for 3 days',
      'category': 'Upcoming',
      'isPriority': false,
      'isOnline': false,
    },
    {
      'patientName': 'Suraiya Parveen',
      'patientDetails': '50 yrs • Female • Uttara, Dhaka',
      'timeSlot': '05:30 PM',
      'visitType': 'Online Video Chamber',
      'status': 'Confirmed',
      'statusColor': const Color(0xFF6366F1),
      'statusBgColor': const Color(0xFFEEF2FF),
      'chiefComplaint': 'Type 2 diabetes quarterly HbA1c review and insulin dosage',
      'category': 'Upcoming',
      'isPriority': false,
      'isOnline': true,
    },
    {
      'patientName': 'Fahim Chowdhury',
      'patientDetails': '28 yrs • Male • Dhanmondi, Dhaka',
      'timeSlot': 'Yesterday • 04:00 PM',
      'visitType': 'General Consultation',
      'status': 'Completed',
      'statusColor': const Color(0xFF10B981),
      'statusBgColor': const Color(0xFFD1FAE5),
      'chiefComplaint': 'Seasonal allergic rhinitis check and nasal congestion',
      'category': 'Completed',
      'isPriority': false,
      'isOnline': false,
    },
    {
      'patientName': 'Tanvir Hossain',
      'patientDetails': '38 yrs • Male • Mirpur-10, Dhaka',
      'timeSlot': 'Nov 1 • 02:30 PM',
      'visitType': 'Cardiology Follow-Up',
      'status': 'Completed',
      'statusColor': const Color(0xFF10B981),
      'statusBgColor': const Color(0xFFD1FAE5),
      'chiefComplaint': 'Post-stent routine ECG review and lipid profile analysis',
      'category': 'Completed',
      'isPriority': false,
      'isOnline': false,
    },
    {
      'patientName': 'Kazi Rahmat',
      'patientDetails': '62 yrs • Male • Badda, Dhaka',
      'timeSlot': 'Oct 30 • 03:00 PM',
      'visitType': 'Chamber Visit',
      'status': 'Cancelled',
      'statusColor': AppColors.error,
      'statusBgColor': const Color(0xFFFEE2E2),
      'chiefComplaint': 'Rescheduled by patient due to emergency travel',
      'category': 'Cancelled',
      'isPriority': false,
      'isOnline': false,
    },
  ];

  List<Map<String, dynamic>> get _filteredAppointments {
    if (_selectedFilterIndex == 1) {
      return _appointments.where((a) => a['category'] == 'Upcoming').toList();
    } else if (_selectedFilterIndex == 2) {
      return _appointments.where((a) => a['category'] == 'Completed').toList();
    } else if (_selectedFilterIndex == 3) {
      return _appointments.where((a) => a['category'] == 'Cancelled').toList();
    }
    return _appointments;
  }

  void _showAppointmentDetails(Map<String, dynamic> apt) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXl),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          apt['patientName'] as String,
                          style: AppTypography.titleLarge.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          apt['patientDetails'] as String,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: apt['statusBgColor'] as Color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      apt['status'] as String,
                      style: AppTypography.labelSmall.copyWith(
                        color: apt['statusColor'] as Color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 28),
              Text(
                'Schedule & Mode:',
                style: AppTypography.labelSmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    apt['isOnline'] == true
                        ? Icons.videocam_rounded
                        : Icons.local_hospital_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${apt['timeSlot']} • ${apt['visitType']}',
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.navy,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Chief Complaint / Clinical Notes:',
                style: AppTypography.labelSmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Text(
                  apt['chiefComplaint'] as String,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.navy,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Patient history for ${apt['patientName']} will open soon.',
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      icon: const Icon(Icons.history_edu_rounded, size: 18),
                      label: const Text('Past History'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Launching consultation room for ${apt['patientName']}...',
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      icon: Icon(
                        apt['isOnline'] == true
                            ? Icons.video_call_rounded
                            : Icons.meeting_room_rounded,
                        size: 18,
                      ),
                      label: Text(
                        apt['isOnline'] == true
                            ? 'Enter Chamber'
                            : 'Call Patient',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredAppointments;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        100, // padding for floating bottom bar
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Summary Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF1E3A8A),
                      AppColors.primary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.calendar_month_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Today's Patient Consultations",
                            style: AppTypography.titleMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '3 active visits scheduled • 1 waiting in chamber',
                            style: AppTypography.bodySmall.copyWith(
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Sub-Filter Tabs
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    'All Visits (${_appointments.length})',
                    'Upcoming (3)',
                    'Completed (2)',
                    'Cancelled (1)',
                  ].asMap().entries.map((entry) {
                    final idx = entry.key;
                    final title = entry.value;
                    final isSelected = _selectedFilterIndex == idx;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(title),
                        selected: isSelected,
                        onSelected: (_) =>
                            setState(() => _selectedFilterIndex = idx),
                        selectedColor: AppColors.primaryContainer,
                        labelStyle: TextStyle(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          fontSize: 12,
                        ),
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.borderLight,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              // Appointment List
              if (filtered.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  alignment: Alignment.center,
                  child: Column(
                    children: [
                      const Icon(
                        Icons.event_busy_rounded,
                        size: 48,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No appointments found for this filter.',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final apt = filtered[index];
                    return GestureDetector(
                      onTap: () => _showAppointmentDetails(apt),
                      child: GlassCard(
                        borderRadius: 18,
                        accentColor: apt['isPriority'] == true
                            ? apt['statusColor'] as Color
                            : null,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 18,
                                        backgroundColor:
                                            AppColors.primaryContainer,
                                        child: Text(
                                          (apt['patientName'] as String)
                                              .split(' ')
                                              .map((p) => p.isNotEmpty ? p[0] : '')
                                              .take(2)
                                              .join(),
                                          style: AppTypography.labelSmall
                                              .copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              apt['patientName'] as String,
                                              style: AppTypography.titleSmall
                                                  .copyWith(
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.navy,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              apt['patientDetails'] as String,
                                              style: AppTypography.bodySmall
                                                  .copyWith(
                                                color: AppColors.textSecondary,
                                                fontSize: 11,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: apt['statusBgColor'] as Color,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    apt['status'] as String,
                                    style: AppTypography.labelSmall.copyWith(
                                      color: apt['statusColor'] as Color,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              children: [
                                Icon(
                                  apt['isOnline'] == true
                                      ? Icons.videocam_outlined
                                      : Icons.access_time_rounded,
                                  size: 14,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  apt['timeSlot'] as String,
                                  style: AppTypography.labelSmall.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '• ${apt['visitType']}',
                                    style: AppTypography.labelSmall.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              apt['chiefComplaint'] as String,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.navy,
                                fontSize: 12,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

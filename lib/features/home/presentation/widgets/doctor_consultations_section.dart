import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../dashboard/presentation/screens/doctor_dashboard_screen.dart';

class DoctorConsultationsSection extends StatelessWidget {
  final VoidCallback? onViewAll;

  const DoctorConsultationsSection({super.key, this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      "Today's Patient Queue",
                      style: AppTypography.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '3 Scheduled',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            TextButton(
              key: const Key('doctor_home_view_all_consultations'),
              onPressed: onViewAll ??
                  () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const DoctorDashboardScreen(),
                      ),
                    );
                  },
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Full Queue',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 11,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.sm),

        // Consultation Card 1: Nasreen Akter (Arrived / Waiting)
        _ConsultationCard(
          patientName: 'Nasreen Akter',
          patientDetails: '32 yrs • Female • Banani, Dhaka',
          timeSlot: '11:15 AM (Next)',
          visitType: 'Follow-Up Visit',
          status: 'Waiting in Chamber',
          statusColor: const Color(0xFF10B981),
          statusBgColor: const Color(0xFFD1FAE5),
          chiefComplaint: 'Blood pressure monitoring & medication adjustment',
          isPriority: true,
        ),

        const SizedBox(height: AppSpacing.sm),

        // Consultation Card 2: Rafiqul Islam (Confirmed)
        _ConsultationCard(
          patientName: 'Rafiqul Islam',
          patientDetails: '45 yrs • Male • Gulshan-2, Dhaka',
          timeSlot: '10:30 AM',
          visitType: 'In-Person Consultation',
          status: 'Confirmed',
          statusColor: AppColors.primary,
          statusBgColor: AppColors.primaryContainer,
          chiefComplaint: 'Persistent fever and joint aches for 3 days',
          isPriority: false,
        ),

        const SizedBox(height: AppSpacing.sm),

        // Consultation Card 3: Fahim Chowdhury (Upcoming)
        _ConsultationCard(
          patientName: 'Fahim Chowdhury',
          patientDetails: '28 yrs • Male • Dhanmondi, Dhaka',
          timeSlot: '04:00 PM',
          visitType: 'General Consultation',
          status: 'Confirmed',
          statusColor: AppColors.primary,
          statusBgColor: AppColors.primaryContainer,
          chiefComplaint: 'Seasonal allergic rhinitis check and nasal congestion',
          isPriority: false,
        ),
      ],
    );
  }
}

class _ConsultationCard extends StatelessWidget {
  final String patientName;
  final String patientDetails;
  final String timeSlot;
  final String visitType;
  final String status;
  final Color statusColor;
  final Color statusBgColor;
  final String chiefComplaint;
  final bool isPriority;

  const _ConsultationCard({
    required this.patientName,
    required this.patientDetails,
    required this.timeSlot,
    required this.visitType,
    required this.status,
    required this.statusColor,
    required this.statusBgColor,
    required this.chiefComplaint,
    required this.isPriority,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 18,
      accentColor: isPriority ? statusColor : null,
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
                      radius: 17,
                      backgroundColor: AppColors.primaryContainer,
                      child: Text(
                        patientName.split(' ').map((p) => p.isNotEmpty ? p[0] : '').take(2).join(),
                        style: AppTypography.labelSmall.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            patientName,
                            style: AppTypography.titleSmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            patientDetails,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      status,
                      style: AppTypography.labelSmall.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.sm),

          // Time slot and visit type badge row
          Row(
            children: [
              Icon(Icons.access_time_rounded, size: 13, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(
                timeSlot,
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Icon(Icons.medical_services_outlined, size: 13, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(
                visitType,
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // Chief complaint preview
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.background.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.grey.withValues(alpha: 0.15),
              ),
            ),
            child: Text(
              'Complaint: $chiefComplaint',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic,
                fontSize: 11,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}


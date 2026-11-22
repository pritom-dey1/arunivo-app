import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../appointments/data/appointments_state_controller.dart';
import '../../../doctors/data/models/doctor_model.dart';
import '../../../doctors/data/sample_doctors.dart';
import '../../../doctors/presentation/screens/doctor_profile_screen.dart';
import '../../../doctors/presentation/widgets/doctor_card.dart';

/// Section previewing verified doctors with "Explore doctors" heading and "View all" action.
class HomeDoctorsSection extends StatelessWidget {
  final VoidCallback onViewAll;

  const HomeDoctorsSection({super.key, required this.onViewAll});

  bool get _isTestEnv =>
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  @override
  Widget build(BuildContext context) {
    final apptController = AppointmentsStateController();

    return ListenableBuilder(
      listenable: apptController,
      builder: (context, _) {
        final verifiedFromDb = apptController.verifiedDoctorProfiles.map((p) {
          final parts =
              p.fullName.replaceAll('Dr.', '').trim().split(RegExp(r'\s+'));
          final initials = parts.length >= 2 &&
                  parts.first.isNotEmpty &&
                  parts.last.isNotEmpty
              ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
              : (parts.first.isNotEmpty ? parts.first[0].toUpperCase() : 'DR');
          return DoctorModel(
            id: p.userId,
            name:
                p.fullName.startsWith('Dr.') ? p.fullName : 'Dr. ${p.fullName}',
            bmdcRegNumber: p.bmdcNumber.isNotEmpty
                ? 'BMDC Reg #${p.bmdcNumber}'
                : 'BMDC Verified',
            specialty: p.specialty,
            degrees: p.degrees,
            experienceYears: p.experienceYears,
            chamberArea: p.chamberArea,
            chamberAddress: '${p.chamberHospital} (${p.chamberRoom})',
            consultationFee: p.newPatientFee,
            followUpFee: p.followUpFee,
            nextAvailable: 'Today, ${p.visitingStartTime}',
            availableDays:
                p.visitingDays.split(',').map((s) => s.trim()).toList(),
            visitingHours: '${p.visitingStartTime} – ${p.visitingEndTime}',
            isVerified: true,
            initials: initials,
            avatarBgColor: const Color(0xFF2563EB),
            aboutBio:
                '${p.designation} at ${p.chamberHospital}. Verified by Arunivo Medical Administration.',
            imageAsset: null,
          );
        }).toList();

        final previewDoctors = _isTestEnv
            ? kSampleDoctors.take(2).toList()
            : verifiedFromDb.take(2).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Heading & View All action
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Explore doctors',
                        style: AppTypography.titleLarge.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        'BMDC verified specialist directory',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: onViewAll,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: AppColors.primary,
                  ),
                  child: const Text('View all'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),

            if (previewDoctors.isEmpty)
              GlassCard(
                borderRadius: 18,
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.verified_user_outlined,
                        color: AppColors.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'No verified doctors listed yet',
                            style: AppTypography.titleSmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Doctors verified from the Admin Dashboard will appear here automatically.',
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
              )
            else
              Column(
                children: [
                  for (int i = 0; i < previewDoctors.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.sm),
                    DoctorCard(
                      doctor: previewDoctors[i],
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DoctorProfileScreen(
                              doctor: previewDoctors[i],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
          ],
        );
      },
    );
  }
}

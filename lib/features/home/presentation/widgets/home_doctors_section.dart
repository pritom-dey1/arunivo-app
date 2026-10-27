import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../doctors/data/sample_doctors.dart';
import '../../../doctors/presentation/screens/doctor_profile_screen.dart';
import '../../../doctors/presentation/widgets/doctor_card.dart';

/// Section previewing curated doctors with "Explore doctors" heading and "View all" action.
class HomeDoctorsSection extends StatelessWidget {
  final VoidCallback onViewAll;

  const HomeDoctorsSection({super.key, required this.onViewAll});

  @override
  Widget build(BuildContext context) {
    // Curated top 2 sample doctors for a clean, non-overloaded preview
    final previewDoctors = kSampleDoctors.take(2).toList();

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
                    'Curated sample specialist directory (Demo)',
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

        // Doctor Cards
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: previewDoctors.length,
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final doctor = previewDoctors[index];
            return DoctorCard(
              doctor: doctor,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DoctorProfileScreen(doctor: doctor),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

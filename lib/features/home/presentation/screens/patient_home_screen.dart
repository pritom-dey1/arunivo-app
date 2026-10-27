import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_search_field.dart';
import '../../../blood_requests/presentation/screens/blood_support_placeholder_screen.dart';
import '../../../doctors/data/sample_doctors.dart';
import '../../../doctors/presentation/screens/doctor_listing_screen.dart';
import '../../../doctors/presentation/screens/doctor_profile_screen.dart';
import '../../../doctors/presentation/widgets/doctor_card.dart';

/// Patient Home dashboard introducing brand identity, search entry point,
/// specialties, curated doctors, and blood support.
class PatientHomeScreen extends StatelessWidget {
  final VoidCallback onNavigateToDoctors;
  final VoidCallback onNavigateToAppointments;

  const PatientHomeScreen({
    super.key,
    required this.onNavigateToDoctors,
    required this.onNavigateToAppointments,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: Row(
          children: [
            // Official Arunivo Logo
            ClipRRect(
              borderRadius: AppSpacing.roundedSm,
              child: Image.asset(
                'assets/images/arunivo_logo.png',
                height: 38,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: AppSpacing.roundedSm,
                    ),
                    child: Text(
                      'ARUNIVO',
                      style: AppTypography.titleMedium.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xxs + 1,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: AppSpacing.roundedFull,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    size: 13,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    'Bangladesh',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.navy,
            ),
            tooltip: 'Notifications',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Notifications will be enabled in Phase 3.'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.xxxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome & Search Hero Card
              AppCard(
                backgroundColor: AppColors.navy,
                borderColor: AppColors.navyLight,
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.25),
                            borderRadius: AppSpacing.roundedFull,
                          ),
                          child: Text(
                            'Healthcare Platform',
                            style: AppTypography.labelSmall.copyWith(
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Find verified doctors in Bangladesh',
                      style: AppTypography.displayMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Browse verified medical specialists and schedule chamber visits with privacy-conscious care.',
                      style: AppTypography.bodyMedium.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Tap-to-search entry field
                    AppSearchField(
                      readOnly: true,
                      hintText: 'Search doctor, specialty, area...',
                      onTap: onNavigateToDoctors,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Primary CTA
                    AppButton.primary(
                      label: 'Browse All Doctors',
                      icon: Icons.search_rounded,
                      onPressed: onNavigateToDoctors,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Emergency Blood Support Entry Card
              AppCard(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const BloodSupportScreen(),
                    ),
                  );
                },
                backgroundColor: AppColors.bloodRedContainer,
                borderColor: AppColors.bloodRed.withValues(alpha: 0.2),
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: const BoxDecoration(
                        color: AppColors.bloodRed,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.water_drop_rounded,
                        color: Colors.white,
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
                              Text(
                                'Emergency Blood Support',
                                style: AppTypography.titleMedium.copyWith(
                                  color: AppColors.onBloodRedContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            'Voluntary donor directory and hospital requests in Bangladesh',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.onBloodRedContainer.withValues(
                                alpha: 0.85,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: AppColors.bloodRed,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Medical Specialties Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Doctor Specialties',
                    style: AppTypography.titleLarge,
                  ),
                  TextButton(
                    onPressed: onNavigateToDoctors,
                    child: Text(
                      'View All',
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),

              // Specialties Grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: kSpecialtyShortcuts.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: AppSpacing.sm,
                  crossAxisSpacing: AppSpacing.sm,
                  childAspectRatio: 0.95,
                ),
                itemBuilder: (context, index) {
                  final item = kSpecialtyShortcuts[index];
                  return AppCard(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              DoctorListingScreen(initialSpecialty: item.name),
                        ),
                      );
                    },
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: item.tintColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            item.icon,
                            size: 24,
                            color: item.iconColor,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          item.name,
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: AppSpacing.xl),

              // Upcoming Appointments Section (With Thoughtful Empty State)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Your Appointments',
                    style: AppTypography.titleLarge,
                  ),
                  TextButton(
                    onPressed: onNavigateToAppointments,
                    child: Text(
                      'View All',
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),

              AppCard(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        borderRadius: AppSpacing.roundedMd,
                      ),
                      child: const Icon(
                        Icons.calendar_today_rounded,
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
                            'No Upcoming Appointments',
                            style: AppTypography.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            'Book a consultation with a verified specialist',
                            style: AppTypography.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    AppButton.outline(
                      label: 'Book',
                      fullWidth: false,
                      height: 36,
                      onPressed: onNavigateToDoctors,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Curated Doctors Preview Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Verified Doctors',
                    style: AppTypography.titleLarge,
                  ),
                  TextButton(
                    onPressed: onNavigateToDoctors,
                    child: Text(
                      'See All',
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),

              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 3, // Curated top 3 preview
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, index) {
                  final doctor = kSampleDoctors[index];
                  return DoctorCard(
                    doctor: doctor,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              DoctorProfileScreen(doctor: doctor),
                        ),
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}

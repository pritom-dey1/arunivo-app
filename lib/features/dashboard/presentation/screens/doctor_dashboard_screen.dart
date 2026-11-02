import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/screens/auth_screen.dart';
import '../../../home/presentation/widgets/doctor_consultations_section.dart';
import '../../../home/presentation/widgets/doctor_practice_tools_section.dart';
import '../tabs/doctor_appointments_dashboard_tab.dart';
import '../tabs/doctor_settings_dashboard_tab.dart';
import '../widgets/dashboard_bottom_nav_bar.dart';
import '../widgets/doctor_practice_analytics_card.dart';
import '../widgets/patient_dashboard_header.dart';

/// Doctor Dashboard Screen for verified/registered doctors on Arunivo.
///
/// Features:
/// - Clean, patient-dashboard styled transparent header with doctor name and greeting.
/// - 3-destination contextual floating bottom navigation bar:
///   1. Dashboard (Practice Overview, tools, queue, and quick actions)
///   2. Appointment (Full patient appointments list, filterable by status)
///   3. Setting (Doctor preferences, visiting hours, notifications, and security)
/// - Back navigation smoothly returns to Doctor Home Screen.
/// - Logout confirmation dialog revokes session and navigates to [AuthScreen].
class DoctorDashboardScreen extends StatefulWidget {
  final int initialTab;

  const DoctorDashboardScreen({super.key, this.initialTab = 0});

  @override
  State<DoctorDashboardScreen> createState() => _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState extends State<DoctorDashboardScreen> {
  late int _currentIndex;
  bool _isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTab;
  }

  void _onTabChanged(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: AppColors.error,
                size: 22,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Expanded(
              child: Text('Confirm Logout'),
            ),
          ],
        ),
        content: const Text(
          'Are you sure you want to log out of your Arunivo doctor session?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isLoggingOut = true);

    try {
      await AuthController.instance.signOut();
    } finally {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Logged out successfully.'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const AuthScreen()),
          (route) => false,
        );
      }
    }
  }

  Widget _buildOverviewTab(
    String doctorName,
    String doctorEmail,
    bool isApproved,
  ) {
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
              // Hero Profile & Status Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.navy,
                      Color(0xFF1E3A8A),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.navy.withValues(alpha: 0.25),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: Colors.white.withValues(alpha: 0.15),
                          child: const Icon(
                            Icons.medical_services_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Doctor Dashboard',
                                style: AppTypography.labelSmall.copyWith(
                                  color: Colors.white.withValues(alpha: 0.75),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                doctorName,
                                style: AppTypography.titleMedium.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                doctorEmail,
                                style: AppTypography.bodySmall.copyWith(
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    // BMDC Status Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs + 2,
                      ),
                      decoration: BoxDecoration(
                        color: isApproved
                            ? AppColors.secondary.withValues(alpha: 0.2)
                            : Colors.amber.withValues(alpha: 0.2),
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusFull),
                        border: Border.all(
                          color: isApproved ? AppColors.secondary : Colors.amber,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isApproved
                                ? Icons.verified_rounded
                                : Icons.hourglass_top_rounded,
                            size: 14,
                            color: isApproved ? AppColors.secondary : Colors.amber,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            isApproved
                                ? 'BMDC Verified Practitioner'
                                : 'BMDC Verification In Review',
                            style: AppTypography.labelSmall.copyWith(
                              color: isApproved
                                  ? AppColors.secondary
                                  : Colors.amber,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Practice Analytics & Trend Graph Card
              const DoctorPracticeAnalyticsCard(),

              const SizedBox(height: AppSpacing.xl),

              // Practice Tools
              DoctorPracticeToolsSection(
                onToolTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('This clinical tool will be available soon.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),

              const SizedBox(height: AppSpacing.xl),

              // Consultations Queue
              DoctorConsultationsSection(
                onViewAll: () => _onTabChanged(1), // Switch to Appointment tab
              ),

              const SizedBox(height: AppSpacing.xl),

              // Overview Logout Action Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  key: const Key('doctor_dashboard_logout_button'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                  ),
                  onPressed: _isLoggingOut ? null : _handleLogout,
                  icon: const Icon(Icons.logout_rounded, size: 20),
                  label: Text(
                    _isLoggingOut ? 'Logging out...' : 'Log out',
                    style: AppTypography.labelLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = AuthController.instance.currentUser;
    final doctorName = currentUser?.fullName.isNotEmpty == true
        ? (currentUser!.fullName.startsWith('Dr.')
            ? currentUser.fullName
            : 'Dr. ${currentUser.fullName}')
        : 'Dr. Tanvir Rahman';
    final doctorEmail = currentUser?.email ?? 'doctor@arunivo.com';
    final isApproved = currentUser?.isDoctorApproved ?? false;

    return PopScope(
      canPop: true,
      child: Scaffold(
        backgroundColor: AppColors.background,
        extendBody: true,
        appBar: PatientDashboardHeader(
          onBackToHome: () => Navigator.of(context).maybePop(),
          patientName: doctorName,
          greeting: 'Good Morning,',
          avatarPath: 'assets/images/doctor_tanvir.jpg',
          hasAvatar: true,
          backButtonKey: const Key('doctor_dashboard_back_button'),
        ),
        body: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: _currentIndex,
            children: [
              // Tab 0: Dashboard (Overview)
              _buildOverviewTab(doctorName, doctorEmail, isApproved),

              // Tab 1: Appointment
              DoctorAppointmentsDashboardTab(
                onScheduleChamber: () {},
              ),

              // Tab 2: Setting
              DoctorSettingsDashboardTab(
                onLogout: _handleLogout,
              ),
            ],
          ),
        ),
        bottomNavigationBar: DashboardBottomNavBar(
          currentIndex: _currentIndex,
          onTap: _onTabChanged,
          items: DashboardBottomNavBar.doctorDestinations,
        ),
      ),
    );
  }
}

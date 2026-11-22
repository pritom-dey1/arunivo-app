import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../appointments/data/appointments_state_controller.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/screens/auth_screen.dart';
import '../../../home/presentation/widgets/doctor_consultations_section.dart';
import '../../data/user_profile_controller.dart';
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

  Widget _buildOverviewTab() {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => AppointmentsStateController().loadFromDatabase(),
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
                // Title Header
                Text(
                  'Doctor Dashboard',
                  style: AppTypography.titleLarge.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Practice analytics, patient flow, and clinical queue',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: AppSpacing.md),

                // Practice Analytics & Trend Graph Card
                const DoctorPracticeAnalyticsCard(),

                const SizedBox(height: AppSpacing.xl),

                // Consultations Queue
                DoctorConsultationsSection(
                  onViewAll: () => _onTabChanged(1), // Switch to Appointment tab
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileCtrl = UserProfileController();
    final apptCtrl = AppointmentsStateController();

    return ListenableBuilder(
      listenable: Listenable.merge([
        AuthController.instance,
        profileCtrl,
        apptCtrl,
      ]),
      builder: (context, _) {
        final currentUser = AuthController.instance.currentUser;
        final doctorName = currentUser?.fullName.isNotEmpty == true
            ? (currentUser!.fullName.startsWith('Dr.')
                ? currentUser.fullName
                : 'Dr. ${currentUser.fullName}')
            : (apptCtrl.doctorProfile.fullName.isNotEmpty
                ? apptCtrl.doctorProfile.fullName
                : 'Doctor');

        final remoteAvatar = currentUser?.avatarUrl;
        final hasRealAvatar =
            (remoteAvatar != null && remoteAvatar.isNotEmpty) ||
                (profileCtrl.avatarBytes != null &&
                    profileCtrl.avatarBytes!.isNotEmpty);

        return PopScope(
          canPop: true,
          child: Scaffold(
            backgroundColor: AppColors.background,
            extendBody: true,
            appBar: PatientDashboardHeader(
              onBackToHome: () => Navigator.of(context).maybePop(),
              patientName: doctorName,
              greeting: 'Good Morning,',
              avatarUrl: remoteAvatar ?? profileCtrl.avatarUrl,
              avatarBytes: profileCtrl.avatarBytes,
              avatarPath: null,
              hasAvatar: hasRealAvatar,
              backButtonKey: const Key('doctor_dashboard_back_button'),
            ),
            body: SafeArea(
              bottom: false,
              child: IndexedStack(
                index: _currentIndex,
                children: [
                  // Tab 0: Dashboard (Overview)
                  _buildOverviewTab(),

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
      },
    );
  }
}

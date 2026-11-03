import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/user_profile_controller.dart';
import '../tabs/appointments_dashboard_tab.dart';
import '../tabs/blood_requests_dashboard_tab.dart';
import '../tabs/dashboard_overview_tab.dart';
import '../tabs/settings_dashboard_tab.dart';
import '../widgets/dashboard_bottom_nav_bar.dart';
import '../widgets/patient_dashboard_header.dart';
import '../../../auth/presentation/screens/auth_screen.dart';

/// Contextual Patient Dashboard Shell with its own 4-destination bottom navigation:
/// 1. Dashboard (Overview)
/// 2. Appointment
/// 3. Blood
/// 4. Setting
///
/// Features:
/// - Distinct contextual bottom navigation bar that applies ONLY inside the Dashboard.
/// - Clear "Return to Arunivo Home" top action returning to the main 4-tab shell.
/// - Preserves tab state and scroll positions via [IndexedStack].
/// - Predictable system back navigation without traps or duplicate shells.
class PatientDashboardScreen extends StatefulWidget {
  final int initialTab;

  const PatientDashboardScreen({super.key, this.initialTab = 0});

  @override
  State<PatientDashboardScreen> createState() => _PatientDashboardScreenState();
}

class _PatientDashboardScreenState extends State<PatientDashboardScreen> {
  late int _currentIndex;
  final _profileController = UserProfileController();

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTab;
  }

  void _onTabChanged(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
  }

  void _returnToHome() {
    Navigator.of(context).pop();
  }

  void _handleLogout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const AuthScreen(),
      ),
      (route) => false,
    );
  }

  String get _patientDisplayName {
    final user = AuthController.instance.currentUser;
    if (user != null && user.fullName.trim().isNotEmpty) {
      return user.fullName.trim();
    }
    return _profileController.nickName;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_profileController, AuthController.instance]),
      builder: (context, _) {
        final displayName = _patientDisplayName;
        return PopScope(
          canPop: true,
          child: Scaffold(
            backgroundColor: AppColors.background,
            extendBody: true,
            appBar: PatientDashboardHeader(
              onBackToHome: _returnToHome,
              patientName: displayName,
              avatarPath: _profileController.avatarPath,
              avatarBytes: _profileController.avatarBytes,
              avatarUrl: _profileController.avatarUrl,
              hasAvatar: _profileController.hasAvatar,
              greeting: 'Good Morning,',
            ),
            body: SafeArea(
              bottom: false,
              child: IndexedStack(
                index: _currentIndex,
                children: [
                  // Tab 0: Dashboard (Overview)
                  DashboardOverviewTab(
                    onSwitchTab: _onTabChanged,
                    onFindDoctor: () =>
                        Navigator.of(context).pop('navigate_to_doctors'),
                  ),

                  // Tab 1: Appointment
                  AppointmentsDashboardTab(
                    onFindDoctor: () =>
                        Navigator.of(context).pop('navigate_to_doctors'),
                    onSwitchTab: _onTabChanged,
                  ),

                  // Tab 2: Blood
                  const BloodRequestsDashboardTab(),

                  // Tab 3: Setting
                  SettingsDashboardTab(
                    onLogout: _handleLogout,
                  ),
                ],
              ),
            ),
            bottomNavigationBar: DashboardBottomNavBar(
              currentIndex: _currentIndex,
              onTap: _onTabChanged,
            ),
          ),
        );
      },
    );
  }
}

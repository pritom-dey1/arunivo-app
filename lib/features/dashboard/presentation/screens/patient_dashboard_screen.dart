import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../tabs/appointments_dashboard_tab.dart';
import '../tabs/blood_requests_dashboard_tab.dart';
import '../tabs/dashboard_overview_tab.dart';
import '../tabs/settings_dashboard_tab.dart';
import '../widgets/dashboard_bottom_nav_bar.dart';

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

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      child: Scaffold(
        backgroundColor: AppColors.background,
        extendBody: true,
        appBar: AppBar(
          title: const Text('Patient Dashboard'),
          leadingWidth: 92,
          leading: Semantics(
            label: 'Return to Arunivo Home',
            button: true,
            child: IconButton(
              tooltip: 'Back to Home',
              onPressed: _returnToHome,
              icon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.home_rounded,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Home',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.md),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AppColors.secondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Demo',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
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
              const SettingsDashboardTab(),
            ],
          ),
        ),
        bottomNavigationBar: DashboardBottomNavBar(
          currentIndex: _currentIndex,
          onTap: _onTabChanged,
        ),
      ),
    );
  }
}

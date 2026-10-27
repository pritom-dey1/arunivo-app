import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../features/blood_requests/presentation/screens/blood_support_placeholder_screen.dart';
import '../features/community/presentation/screens/community_coming_soon_screen.dart';
import '../features/doctors/presentation/screens/doctor_listing_screen.dart';
import '../features/home/presentation/screens/patient_home_screen.dart';

/// Main scaffold hosting the bottom navigation bar with exactly four approved destinations:
/// 1. Home
/// 2. Doctors
/// 3. Blood
/// 4. Community
///
/// Styled with a crisp solid white background and clear active indicators.
class MainShell extends StatefulWidget {
  final int initialIndex;

  const MainShell({super.key, this.initialIndex = 0});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onTabSelected(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      PatientHomeScreen(
        onNavigateToDoctors: () => _onTabSelected(1),
        onNavigateToBlood: () => _onTabSelected(2),
        onNavigateToCommunity: () => _onTabSelected(3),
      ),
      const DoctorListingScreen(),
      const BloodSupportScreen(),
      const CommunityComingSoonScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(
            top: BorderSide(color: AppColors.border, width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              offset: const Offset(0, -2),
              blurRadius: 8,
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.only(top: 2, bottom: 4),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: _onTabSelected,
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.white,
              elevation: 0,
              selectedItemColor: AppColors.primary,
              unselectedItemColor: AppColors.textSecondary,
              selectedFontSize: 12,
              unselectedFontSize: 12,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  activeIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.medical_services_outlined),
                  activeIcon: Icon(Icons.medical_services_rounded),
                  label: 'Doctors',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.water_drop_outlined),
                  activeIcon: Icon(Icons.water_drop_rounded),
                  label: 'Blood',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.groups_outlined),
                  activeIcon: Icon(Icons.groups_rounded),
                  label: 'Community',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

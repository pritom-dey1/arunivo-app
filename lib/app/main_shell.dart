import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../features/appointments/presentation/screens/appointments_placeholder_screen.dart';
import '../features/doctors/presentation/screens/doctor_listing_screen.dart';
import '../features/home/presentation/screens/patient_home_screen.dart';
import '../features/profile/presentation/screens/profile_placeholder_screen.dart';

/// Main scaffold hosting the bottom navigation bar and primary patient experience tabs.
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
        onNavigateToAppointments: () => _onTabSelected(2),
      ),
      const DoctorListingScreen(),
      AppointmentsPlaceholderScreen(onFindDoctor: () => _onTabSelected(1)),
      const ProfilePlaceholderScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border, width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onTabSelected,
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
              icon: Icon(Icons.calendar_today_outlined),
              activeIcon: Icon(Icons.calendar_today_rounded),
              label: 'Appointments',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

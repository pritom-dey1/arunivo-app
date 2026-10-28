import 'package:flutter/material.dart';

import '../features/blood_requests/presentation/screens/blood_support_placeholder_screen.dart';
import '../features/community/presentation/screens/community_coming_soon_screen.dart';
import '../features/doctors/presentation/screens/doctor_listing_screen.dart';
import '../features/home/presentation/screens/patient_home_screen.dart';
import 'widgets/arunivo_bottom_nav_bar.dart';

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
      extendBody: true,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 320),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final isOutgoing = (child.key as ValueKey<int>?)?.value != _currentIndex;
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: isOutgoing ? const Offset(-0.03, 0.0) : const Offset(0.03, 0.0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: KeyedSubtree(
          key: ValueKey<int>(_currentIndex),
          child: screens[_currentIndex],
        ),
      ),
      bottomNavigationBar: ArunivoBottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onTabSelected,
        items: const [
          ArunivoNavItem(
            icon: Icons.home_outlined,
            activeIcon: Icons.home_rounded,
            label: 'Home',
          ),
          ArunivoNavItem(
            icon: Icons.medical_services_outlined,
            activeIcon: Icons.medical_services_rounded,
            label: 'Doctors',
          ),
          ArunivoNavItem(
            icon: Icons.water_drop_outlined,
            activeIcon: Icons.water_drop_rounded,
            label: 'Blood',
          ),
          ArunivoNavItem(
            icon: Icons.groups_outlined,
            activeIcon: Icons.groups_rounded,
            label: 'Community',
          ),
        ],
      ),
    );
  }
}

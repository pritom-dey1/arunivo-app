import 'package:flutter/material.dart';

import '../features/blood_requests/presentation/screens/blood_support_placeholder_screen.dart';
import '../features/community/presentation/screens/community_feed_screen.dart';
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
  int _previousIndex = 0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _previousIndex = widget.initialIndex;
  }

  void _onTabSelected(int index) {
    if (index == _currentIndex) return;
    setState(() {
      _previousIndex = _currentIndex;
      _currentIndex = index;
    });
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
      const CommunityFeedScreen(),
    ];

    return Scaffold(
      extendBody: true,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 320),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final childIndex =
              (child.key as ValueKey<int>?)?.value ?? _currentIndex;
          final isEntering = childIndex == _currentIndex;
          final isMovingForward = _currentIndex >= _previousIndex;

          final double slideOffset = isMovingForward ? 0.16 : -0.16;
          final Offset beginOffset = isEntering
              ? Offset(slideOffset, 0.0)
              : Offset(-slideOffset, 0.0);

          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: isEntering ? Curves.easeOut : Curves.easeIn,
            ),
            child: SlideTransition(
              position: Tween<Offset>(begin: beginOffset, end: Offset.zero)
                  .animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                      reverseCurve: Curves.easeInCubic,
                    ),
                  ),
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

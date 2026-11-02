import 'package:flutter/material.dart';

import '../features/auth/presentation/controllers/auth_controller.dart';
import '../features/blood_requests/presentation/screens/blood_support_placeholder_screen.dart';
import '../features/community/presentation/screens/community_feed_screen.dart';
import '../features/doctors/presentation/screens/doctor_listing_screen.dart';
import '../features/home/presentation/screens/doctor_home_screen.dart';
import '../features/home/presentation/screens/patient_home_screen.dart';
import 'widgets/arunivo_bottom_nav_bar.dart';

/// Main navigation shell hosting role-adapted bottom navigation destinations:
///
/// For Patients:
/// 1. Home (Patient discovery & health hub)
/// 2. Doctors (Verified doctor directory & booking)
/// 3. Blood (Voluntary blood donor support)
/// 4. Community (Health feed & editorial guidance)
///
/// For Doctors:
/// 1. Home (Clinical practice hub, consultations queue & tools)
/// 2. Blood (Emergency blood network coordination)
/// 3. Community (Medical editorial & community knowledge)
/// (Doctor discovery tab is omitted as doctors do not book doctor appointments)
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
    return ListenableBuilder(
      listenable: AuthController.instance,
      builder: (context, _) {
        final isDoctor = AuthController.instance.currentUser?.isDoctor == true;

        final List<Widget> screens;
        final List<ArunivoNavItem> navItems;

        if (isDoctor) {
          screens = [
            DoctorHomeScreen(
              onNavigateToBlood: () => _onTabSelected(1),
              onNavigateToCommunity: () => _onTabSelected(2),
            ),
            const BloodSupportScreen(),
            const CommunityFeedScreen(),
          ];
          navItems = const [
            ArunivoNavItem(
              icon: Icons.home_outlined,
              activeIcon: Icons.home_rounded,
              label: 'Home',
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
          ];
        } else {
          screens = [
            PatientHomeScreen(
              onNavigateToDoctors: () => _onTabSelected(1),
              onNavigateToBlood: () => _onTabSelected(2),
              onNavigateToCommunity: () => _onTabSelected(3),
            ),
            const DoctorListingScreen(),
            const BloodSupportScreen(),
            const CommunityFeedScreen(),
          ];
          navItems = const [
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
          ];
        }

        final activeIndex = _currentIndex >= screens.length ? 0 : _currentIndex;

        return Scaffold(
          extendBody: true,
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              final childIndex =
                  (child.key as ValueKey<int>?)?.value ?? activeIndex;
              final isEntering = childIndex == activeIndex;
              final isMovingForward = activeIndex >= _previousIndex;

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
              key: ValueKey<int>(activeIndex),
              child: screens[activeIndex],
            ),
          ),
          bottomNavigationBar: ArunivoBottomNavBar(
            currentIndex: activeIndex,
            onTap: _onTabSelected,
            items: navItems,
          ),
        );
      },
    );
  }
}

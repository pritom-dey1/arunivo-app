import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../features/auth/presentation/controllers/auth_controller.dart';
import '../features/blood_requests/presentation/screens/blood_support_placeholder_screen.dart';
import '../features/community/presentation/screens/community_feed_screen.dart';
import '../features/doctors/presentation/screens/doctor_listing_screen.dart';
import '../features/home/presentation/screens/doctor_home_screen.dart';
import '../features/home/presentation/screens/patient_home_screen.dart';
import '../features/notifications/data/push_notification_controller.dart';
import '../features/notifications/presentation/widgets/notification_center_sheet.dart';
import 'widgets/arunivo_bottom_nav_bar.dart';

/// Main navigation shell hosting role-adapted view architecture:
///
/// For Patients:
/// - Full 4-destination bottom navigation bar:
///   1. Home (Patient discovery & health hub)
///   2. Doctors (Verified doctor directory & booking)
///   3. Blood (Voluntary blood donor support)
///   4. Community (Health feed & editorial guidance)
///
/// For Doctors:
/// - Single-screen feed architecture (no bottom navigation bar, no blood view):
///   - Doctor Home (Facebook-style clinical advice feed, doctor greeting & post composer).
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
    PushNotificationController().setForegroundPushHandler((notification) {
      if (mounted) {
        NotificationCenterSheet.showForegroundBanner(context, notification);
      }
    });
    PushNotificationController().setSystemTrayTapHandler((notification) {
      if (mounted) {
        NotificationCenterSheet.navigateForNotification(context, notification);
      }
    });
  }

  @override
  void dispose() {
    PushNotificationController().setForegroundPushHandler(null);
    PushNotificationController().setSystemTrayTapHandler(null);
    super.dispose();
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

        if (isDoctor) {
          // Doctor has a single-screen feed layout without bottom navigation or blood view
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: DoctorHomeScreen(),
          );
        }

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

        const navItems = [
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

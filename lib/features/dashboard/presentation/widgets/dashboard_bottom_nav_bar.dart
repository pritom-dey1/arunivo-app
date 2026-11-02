import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';

/// Specification for a single item in the Patient Dashboard bottom bar.
class DashboardNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String semanticLabel;
  final String tooltip;

  const DashboardNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.semanticLabel,
    required this.tooltip,
  });
}

/// A premium floating pill bottom navigation bar for the Patient Dashboard.
///
/// Styled to match Arunivo's signature floating pill design system:
/// - Floating capsule silhouette with stadium border radius (30) and soft elevation shadows.
/// - Translucent frosted glassmorphism body with BackdropFilter blur.
/// - Elevated circular active indicator with Arunivo brand gradient and luminous glow.
/// - Fluid animated glide when switching between the 5 dashboard destinations.
/// - Minimalist outline icons for inactive tabs and bold white glyphs for the active tab.
/// - Crisp, responsive micro-typography labels aligned to a shared baseline.
class DashboardBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<DashboardNavItem>? items;

  const DashboardBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.items,
  });

  static const List<DashboardNavItem> destinations = [
    DashboardNavItem(
      icon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard_rounded,
      label: 'Dashboard',
      semanticLabel: 'Dashboard tab, personal healthcare overview',
      tooltip: 'Patient Dashboard',
    ),
    DashboardNavItem(
      icon: Icons.calendar_today_outlined,
      activeIcon: Icons.calendar_today_rounded,
      label: 'Appointment',
      semanticLabel: 'Appointment tab, view consultations and bookings',
      tooltip: 'My appointments',
    ),
    DashboardNavItem(
      icon: Icons.water_drop_outlined,
      activeIcon: Icons.water_drop_rounded,
      label: 'Blood',
      semanticLabel: 'Blood tab, voluntary blood requests and donors',
      tooltip: 'Blood support',
    ),
    DashboardNavItem(
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings_rounded,
      label: 'Setting',
      semanticLabel: 'Setting tab, account preferences and notifications',
      tooltip: 'Settings & preferences',
    ),
  ];

  static const List<DashboardNavItem> doctorDestinations = [
    DashboardNavItem(
      icon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard_rounded,
      label: 'Dashboard',
      semanticLabel: 'Dashboard tab, doctor practice overview',
      tooltip: 'Doctor Dashboard',
    ),
    DashboardNavItem(
      icon: Icons.calendar_today_outlined,
      activeIcon: Icons.calendar_today_rounded,
      label: 'Appointment',
      semanticLabel: 'Appointment tab, patient appointments and schedule',
      tooltip: 'Appointments',
    ),
    DashboardNavItem(
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings_rounded,
      label: 'Setting',
      semanticLabel: 'Setting tab, account preferences and clinical settings',
      tooltip: 'Settings',
    ),
  ];

  void _handleTap(int index) {
    if (index == currentIndex) return;
    HapticFeedback.lightImpact();
    onTap(index);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final bottomMargin = math.max(bottomInset, 12.0);

    return SizedBox(
      height: 74 + bottomMargin,
      child: SafeArea(
        top: false,
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Padding(
              padding: EdgeInsets.fromLTRB(14, 0, 14, bottomMargin),
              child: SizedBox(
                height: 72,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.bottomCenter,
                  children: [
                    // 1. Floating Pill Body (Translucent Frosted Glassmorphism)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 58,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0F172A)
                                  .withValues(alpha: 0.08),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                              spreadRadius: -2,
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(30),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.75),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.88),
                                  width: 1.2,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // 2. Layout & Animated Gliding Elevated Active Indicator
                    Positioned.fill(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final navItems = items ?? destinations;
                          final tabWidth =
                              constraints.maxWidth / navItems.length;
                          const buttonSize = 46.0;
                          final indicatorLeft =
                              (currentIndex * tabWidth) +
                              (tabWidth - buttonSize) / 2;

                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              // Gliding elevated circular indicator with brand gradient
                              AnimatedPositioned(
                                duration: const Duration(milliseconds: 320),
                                curve: Curves.fastOutSlowIn,
                                left: indicatorLeft,
                                top: 0,
                                child: Container(
                                  width: buttonSize,
                                  height: buttonSize,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(0xFF5389F5),
                                        AppColors.primary,
                                        AppColors.primaryDark,
                                      ],
                                      stops: [0.0, 0.52, 1.0],
                                    ),
                                    border: Border.all(
                                      color: Colors.white.withValues(
                                        alpha: 0.45,
                                      ),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primary.withValues(
                                          alpha: 0.35,
                                        ),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                      BoxShadow(
                                        color: AppColors.primaryLight
                                            .withValues(alpha: 0.20),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: AnimatedSwitcher(
                                      duration: const Duration(
                                        milliseconds: 220,
                                      ),
                                      transitionBuilder: (child, animation) =>
                                          ScaleTransition(
                                            scale: animation,
                                            child: child,
                                          ),
                                      child: Icon(
                                        navItems[currentIndex.clamp(0, navItems.length - 1)].activeIcon,
                                        key: ValueKey<int>(currentIndex),
                                        size: 22,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              // Destination Items Row (interactive touch targets & labels)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: List.generate(navItems.length, (
                                  i,
                                ) {
                                  final item = navItems[i];
                                  final isSelected = i == currentIndex;

                                  return Expanded(
                                    child: Semantics(
                                      button: true,
                                      selected: isSelected,
                                      label: item.semanticLabel,
                                      child: Tooltip(
                                        message: item.tooltip,
                                        child: GestureDetector(
                                          behavior: HitTestBehavior.opaque,
                                          onTap: () => _handleTap(i),
                                          child: Stack(
                                            clipBehavior: Clip.none,
                                            alignment: Alignment.bottomCenter,
                                            children: [
                                              Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.end,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  // Inactive Icon slot (smoothly cross-fades)
                                                  AnimatedOpacity(
                                                    duration: const Duration(
                                                      milliseconds: 200,
                                                    ),
                                                    opacity: isSelected
                                                        ? 0.0
                                                        : 1.0,
                                                    child: Icon(
                                                      item.icon,
                                                      size: 22,
                                                      color: AppColors
                                                          .textSecondary,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 5),

                                                  // Destination Label
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                          bottom: 7.0,
                                                          left: 2,
                                                          right: 2,
                                                        ),
                                                    child: AnimatedDefaultTextStyle(
                                                      duration: const Duration(
                                                        milliseconds: 200,
                                                      ),
                                                      style: TextStyle(
                                                        fontFamily: 'Inter',
                                                        fontSize: 10.5,
                                                        fontWeight: isSelected
                                                            ? FontWeight.w700
                                                            : FontWeight.w500,
                                                        color: isSelected
                                                            ? AppColors.primary
                                                            : AppColors
                                                                  .textSecondary,
                                                        letterSpacing: -0.2,
                                                      ),
                                                      child: FittedBox(
                                                        fit: BoxFit.scaleDown,
                                                        child: Text(
                                                          item.label,
                                                          maxLines: 1,
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

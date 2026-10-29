import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';

/// Navigation item definition for Arunivo's bottom navigation bar.
class ArunivoNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String? tooltip;

  const ArunivoNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.tooltip,
  });
}

/// A premium floating bottom navigation bar tailored for Arunivo.
///
/// Features:
/// - Floating capsule silhouette with stadium border radius and multi-layer soft shadows.
/// - Elevated circular active indicator with radial/linear brand gradient and soft glow.
/// - Smooth contoured seat/collar cradling the active tab button.
/// - Fluid animated glide when switching between destinations.
/// - Minimalist outline icons for inactive tabs and bold white glyphs for the active tab.
/// - Crisp, accessible micro-typography labels aligned to a shared baseline.
class ArunivoBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<ArunivoNavItem> items;

  const ArunivoBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  }) : assert(items.length >= 2, 'Must have at least 2 navigation items');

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
              padding: EdgeInsets.fromLTRB(16, 0, 16, bottomMargin),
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
                                  .withValues(alpha: 0.06),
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
                                color: Colors.white.withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  width: 1.2,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // 2. Layout & Animated Glide Active Pill Indicator
                    Positioned.fill(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final tabWidth = constraints.maxWidth / items.length;
                          const buttonSize = 46.0;
                          final indicatorLeft =
                              (currentIndex * tabWidth) +
                              (tabWidth - buttonSize) / 2;

                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              // Animated gliding elevated circular indicator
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
                                        alpha: 0.4,
                                      ),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primary.withValues(
                                          alpha: 0.32,
                                        ),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                      BoxShadow(
                                        color: AppColors.primaryLight
                                            .withValues(alpha: 0.18),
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
                                        items[currentIndex].activeIcon,
                                        key: ValueKey<int>(currentIndex),
                                        size: 23,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              // Persistent Destination Items Row (interactive hit targets & labels)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: List.generate(items.length, (i) {
                                  final item = items[i];
                                  final isSelected = i == currentIndex;

                                  return Expanded(
                                    child: Semantics(
                                      button: true,
                                      selected: isSelected,
                                      label: item.tooltip ?? item.label,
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
                                                    color:
                                                        AppColors.textSecondary,
                                                  ),
                                                ),
                                                const SizedBox(height: 5),

                                                // Destination Label
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        bottom: 7.0,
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
                                                      letterSpacing: -0.15,
                                                    ),
                                                    child: Text(
                                                      item.label,
                                                      maxLines: 1,
                                                      textAlign:
                                                          TextAlign.center,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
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

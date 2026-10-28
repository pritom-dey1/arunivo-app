import 'dart:math' as math;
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
                  // 1. Floating Pill Body
                  Container(
                    height: 58,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white,
                          Color(0xFFFAFBFE),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: const Color(0xFFDEDCF7),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0F172A).withValues(alpha: 0.07),
                          blurRadius: 22,
                          offset: const Offset(0, 8),
                          spreadRadius: -2,
                        ),
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),

                  // 2. Animated Contoured Collar & Elevated Active Circular Button
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Align(
                        alignment: Alignment(
                          -1.0 + currentIndex * (2.0 / (items.length - 1)),
                          -1.15,
                        ),
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            // Contoured collar that blends the capsule top with the circle
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFDEDCF7),
                                  width: 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF0F172A).withValues(alpha: 0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                            ),

                            // Floating glowing circular button with brand gradient
                            Container(
                              width: 46,
                              height: 46,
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
                                  color: Colors.white.withValues(alpha: 0.4),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(alpha: 0.38),
                                    blurRadius: 14,
                                    offset: const Offset(0, 5),
                                  ),
                                  BoxShadow(
                                    color: AppColors.primaryLight.withValues(alpha: 0.22),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Icon(
                                  items[currentIndex].activeIcon,
                                  size: 23,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // 3. Persistent 4-Destination Items Row
                  Positioned.fill(
                    child: Row(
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
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  // Inactive Icon slot (visually hidden when active circle floats above)
                                  Opacity(
                                    opacity: isSelected ? 0.0 : 1.0,
                                    child: Icon(
                                      item.icon,
                                      size: 22,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 5),

                                  // Persistent Destination Label
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 7.0),
                                    child: Text(
                                      item.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? AppColors.primary
                                            : AppColors.textSecondary,
                                        letterSpacing: -0.15,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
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

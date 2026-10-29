import 'dart:ui';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../doctors/presentation/screens/doctor_listing_screen.dart';

class _SpecialtyShortcut {
  final String name;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;

  const _SpecialtyShortcut({
    required this.name,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
  });
}

const List<_SpecialtyShortcut> _kHomeSpecialties = [
  _SpecialtyShortcut(
    name: 'General Medicine',
    icon: Icons.medical_services_outlined,
    iconColor: AppColors.primary,
    bgColor: AppColors.primaryContainer,
  ),
  _SpecialtyShortcut(
    name: 'Cardiology',
    icon: Icons.favorite_outline_rounded,
    iconColor: AppColors.bloodRed,
    bgColor: AppColors.bloodRedContainer,
  ),
  _SpecialtyShortcut(
    name: 'Pediatrics',
    icon: Icons.child_care_rounded,
    iconColor: AppColors.secondary,
    bgColor: AppColors.secondaryContainer,
  ),
  _SpecialtyShortcut(
    name: 'Dermatology',
    icon: Icons.healing_outlined,
    iconColor: Color(0xFFD97706),
    bgColor: Color(0xFFFFFBEB),
  ),
];

/// Compact, consistent specialty shortcuts on the Home screen.
///
/// Features the four primary shortcuts: General Medicine, Cardiology,
/// Pediatrics, and Dermatology, navigating to filtered doctor discovery.
class HomeSpecialtiesSection extends StatelessWidget {
  final VoidCallback onViewAll;

  const HomeSpecialtiesSection({super.key, required this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Specialties',
                style: AppTypography.titleLarge.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: onViewAll,
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                foregroundColor: AppColors.primary,
              ),
              child: const Text('View all'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),

        // 4 Specialty Shortcut Items Row
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int i = 0; i < _kHomeSpecialties.length; i++) ...[
              if (i > 0) const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _SpecialtyTile(
                  item: _kHomeSpecialties[i],
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DoctorListingScreen(
                          initialSpecialty: _kHomeSpecialties[i].name,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _SpecialtyTile extends StatelessWidget {
  final _SpecialtyShortcut item;
  final VoidCallback onTap;

  const _SpecialtyTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);

    return Semantics(
      label: '${item.name} specialty filter',
      button: true,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1E293B).withValues(alpha: 0.05),
              blurRadius: 16,
              offset: const Offset(0, 4),
              spreadRadius: -2,
            ),
            BoxShadow(
              color: item.iconColor.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.92),
                    Colors.white.withValues(alpha: 0.76),
                    Color.lerp(Colors.white, item.iconColor, 0.06)!
                        .withValues(alpha: 0.70),
                  ],
                  stops: const [0.0, 0.6, 1.0],
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.95),
                  width: 1.5,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: Key('specialty_${item.name}'),
                  onTap: onTap,
                  borderRadius: radius,
                  splashColor: item.iconColor.withValues(alpha: 0.12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: AppSpacing.sm,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: item.bgColor,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: item.iconColor.withValues(alpha: 0.20),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: item.iconColor.withValues(alpha: 0.15),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Icon(item.icon, size: 22, color: item.iconColor),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          item.name,
                          style: AppTypography.labelSmall.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                            fontSize: 11,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

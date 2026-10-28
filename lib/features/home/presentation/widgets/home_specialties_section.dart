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
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final tileHeight = (92.0 * textScale).clamp(92.0, 124.0);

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

        // 4 Specialty Shortcut Items Grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _kHomeSpecialties.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            mainAxisExtent: tileHeight,
          ),
          itemBuilder: (context, index) {
            final item = _kHomeSpecialties[index];
            return _SpecialtyTile(
              item: item,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        DoctorListingScreen(initialSpecialty: item.name),
                  ),
                );
              },
            );
          },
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
    return Semantics(
      label: '${item.name} specialty filter',
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: Key('specialty_${item.name}'),
          onTap: onTap,
          borderRadius: AppSpacing.roundedMd,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: 6.0,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppSpacing.roundedMd,
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: item.bgColor,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(item.icon, size: 20, color: item.iconColor),
                ),
                const SizedBox(height: 4),
                Flexible(
                  child: Text(
                    item.name,
                    style: AppTypography.labelSmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                      fontSize: 11,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

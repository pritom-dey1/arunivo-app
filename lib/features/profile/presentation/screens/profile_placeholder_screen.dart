import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_card.dart';

/// Screen displaying patient profile, settings, and account information with clear demo labels.
class ProfilePlaceholderScreen extends StatelessWidget {
  const ProfilePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Patient Profile')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User header card
              AppCard(
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        size: 32,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Patient Guest Account',
                            style: AppTypography.titleLarge,
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            'Chattogram, Bangladesh',
                            style: AppTypography.bodySmall,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xxs,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: AppSpacing.roundedSm,
                            ),
                            child: Text(
                              'Local Prototype Session',
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Menu sections
              const Text('Medical & Care', style: AppTypography.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              _ProfileMenuSection(
                items: [
                  _MenuItem(
                    icon: Icons.description_outlined,
                    title: 'Digital Prescriptions',
                    subtitle: 'View prescriptions from verified appointments',
                    onTap: () => _showNotice(
                      context,
                      'Prescription history will be accessible in Phase 5.',
                    ),
                  ),
                  _MenuItem(
                    icon: Icons.water_drop_outlined,
                    title: 'Blood Donor Status',
                    subtitle: 'Manage voluntary donor registration & privacy',
                    onTap: () => _showNotice(
                      context,
                      'Donor registry controls will be accessible in Phase 4.',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.xl),

              const Text('Account & Privacy', style: AppTypography.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              _ProfileMenuSection(
                items: [
                  _MenuItem(
                    icon: Icons.lock_outline_rounded,
                    title: 'Security & Consent',
                    subtitle: 'Manage data sharing and account permissions',
                    onTap: () => _showNotice(
                      context,
                      'Security preferences will be integrated with Supabase in Phase 6.',
                    ),
                  ),
                  _MenuItem(
                    icon: Icons.info_outline_rounded,
                    title: 'About Arunivo',
                    subtitle:
                        'Version 1.0.0 (Prototype) • Chattogram, Bangladesh',
                    onTap: () => _showNotice(
                      context,
                      'Arunivo connects patients, verified doctors, and voluntary blood donors. The platform is not an emergency response service or replacement for professional medical judgment.',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.xxxl),
            ],
          ),
        ),
      ),
    );
  }

  void _showNotice(BuildContext context, String message) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXl),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 36,
                color: AppColors.primary,
              ),
              const SizedBox(height: AppSpacing.md),
              const Text('Information', style: AppTypography.headlineSmall),
              const SizedBox(height: AppSpacing.sm),
              Text(
                message,
                style: AppTypography.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileMenuSection extends StatelessWidget {
  final List<_MenuItem> items;

  const _ProfileMenuSection({required this.items});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: items.map((item) {
          final isLast = items.indexOf(item) == items.length - 1;
          return Column(
            children: [
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: AppSpacing.roundedSm,
                  ),
                  child: Icon(item.icon, size: 20, color: AppColors.primary),
                ),
                title: Text(item.title, style: AppTypography.titleMedium),
                subtitle: Text(item.subtitle, style: AppTypography.bodySmall),
                trailing: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: AppColors.textMuted,
                ),
                onTap: item.onTap,
              ),
              if (!isLast) const Divider(indent: 56),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  _MenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
}

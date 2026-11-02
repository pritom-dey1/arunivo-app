import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// 3-step progress indicator for the Doctor Verification onboarding sheet.
///
/// Steps:
/// 1. Professional
/// 2. Documents
/// 3. Practice
class VerificationStepIndicator extends StatelessWidget {
  final int currentStep;
  final ValueChanged<int>? onStepTapped;

  const VerificationStepIndicator({
    super.key,
    required this.currentStep,
    this.onStepTapped,
  });

  static const List<String> stepLabels = [
    'Professional',
    'Documents',
    'Practice',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // "Step X of 3" Header Badge
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Step ${currentStep + 1} of 3',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              stepLabels[currentStep],
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.sm),

        // Stepper Nodes Row
        Row(
          children: List.generate(stepLabels.length * 2 - 1, (index) {
            if (index.isOdd) {
              final stepBefore = index ~/ 2;
              final isCompleted = currentStep > stepBefore;
              return Expanded(
                child: Container(
                  height: 3,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? AppColors.primary
                        : AppColors.borderLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }

            final stepIndex = index ~/ 2;
            final isCompleted = currentStep > stepIndex;
            final isActive = currentStep == stepIndex;

            return GestureDetector(
              onTap: onStepTapped != null && stepIndex < currentStep
                  ? () => onStepTapped!(stepIndex)
                  : null,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? AppColors.primary
                          : (isActive ? Colors.white : const Color(0xFFF1F5F9)),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isCompleted || isActive
                            ? AppColors.primary
                            : AppColors.borderLight,
                        width: isActive ? 2.5 : 1.5,
                      ),
                      boxShadow: isActive
                          ? [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.25),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Center(
                      child: isCompleted
                          ? const Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: Colors.white,
                            )
                          : Text(
                              '${stepIndex + 1}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: isActive
                                    ? AppColors.primary
                                    : AppColors.textMuted,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    stepLabels[stepIndex],
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight:
                          isActive ? FontWeight.w800 : FontWeight.w500,
                      color: isActive
                          ? AppColors.navy
                          : (isCompleted
                              ? AppColors.textPrimary
                              : AppColors.textMuted),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }
}


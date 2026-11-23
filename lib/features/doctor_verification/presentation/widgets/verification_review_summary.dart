import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Compact cards displaying information from all steps with interactive Edit actions.
class VerificationReviewSummary extends StatelessWidget {
  final String legalName;
  final String? photoLabel;
  final String? photoPath;
  final Uint8List? photoBytes;
  final String qualification;
  final String bmdcNumber;
  final String institution;
  final int experienceYears;
  final String? specialty;

  final String? bmdcCertDoc;
  final String? primaryDegreeDoc;
  final String? specialtyDoc;

  final String workplace;
  final String consultationMode;

  final ValueChanged<int> onEditStep;

  const VerificationReviewSummary({
    super.key,
    required this.legalName,
    required this.photoLabel,
    required this.photoPath,
    this.photoBytes,
    required this.qualification,
    required this.bmdcNumber,
    required this.institution,
    this.experienceYears = 0,
    required this.specialty,
    required this.bmdcCertDoc,
    required this.primaryDegreeDoc,
    required this.specialtyDoc,
    required this.workplace,
    required this.consultationMode,
    required this.onEditStep,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Application Summary',
              style: AppTypography.titleSmall.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'Review Prior to Submit',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Please verify all details carefully before submitting for review.',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // 1. Professional Credentials Card
        _buildSectionCard(
          title: 'Professional Details',
          stepIndex: 0,
          icon: Icons.person_outline_rounded,
          children: [
            Row(
              children: [
                if (photoBytes != null && photoBytes!.isNotEmpty) ...[
                  CircleAvatar(
                    radius: 18,
                    backgroundImage: MemoryImage(photoBytes!),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ] else if (photoPath != null && photoPath!.startsWith('http')) ...[
                  CircleAvatar(
                    radius: 18,
                    backgroundImage: NetworkImage(photoPath!),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ] else if (photoPath != null && photoPath!.isNotEmpty) ...[
                  CircleAvatar(
                    radius: 18,
                    backgroundImage: AssetImage(photoPath!),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        legalName,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                      Text(
                        '$qualification • BMDC Reg: $bmdcNumber',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 16),
            _buildDetailRow('Institution', institution),
            _buildDetailRow(
              'Clinical Experience',
              experienceYears > 0
                  ? '$experienceYears ${experienceYears == 1 ? 'Year' : 'Years'}'
                  : 'Newly Registered (< 1 Year)',
            ),
            if (specialty != null && specialty!.isNotEmpty)
              _buildDetailRow('Claimed Specialty', specialty!),
          ],
        ),

        const SizedBox(height: AppSpacing.sm),

        // 2. Verification Documents Card
        _buildSectionCard(
          title: 'Submitted Documents',
          stepIndex: 1,
          icon: Icons.folder_copy_outlined,
          children: [
            _buildDocRow('BMDC Certificate', bmdcCertDoc),
            const SizedBox(height: 6),
            _buildDocRow('Primary Degree Cert', primaryDegreeDoc),
            if (specialtyDoc != null && specialtyDoc!.isNotEmpty) ...[
              const SizedBox(height: 6),
              _buildDocRow('Specialty Proof', specialtyDoc),
            ],
          ],
        ),

        const SizedBox(height: AppSpacing.sm),

        // 3. Practice & Consultation Mode Card
        _buildSectionCard(
          title: 'Practice & Consultation',
          stepIndex: 2,
          icon: Icons.videocam_rounded,
          children: [
            _buildDetailRow('Mode', consultationMode),
            _buildDetailRow('Delivery', 'Direct In-App HD Video'),
            if (workplace.isNotEmpty)
              _buildDetailRow('Affiliated Hospital', workplace),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionCard({
    required String title,
    required int stepIndex,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, size: 16, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: () => onEditStep(stepIndex),
                borderRadius: BorderRadius.circular(6),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.edit_outlined, size: 13, color: AppColors.primary),
                      SizedBox(width: 3),
                      Text(
                        'Edit',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.navy,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocRow(String label, String? filename) {
    final hasFile = filename != null && filename.isNotEmpty;
    return Row(
      children: [
        Icon(
          hasFile ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          size: 14,
          color: hasFile ? const Color(0xFF16A34A) : AppColors.textMuted,
        ),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        Expanded(
          child: Text(
            filename ?? 'Not selected',
            style: TextStyle(
              fontSize: 11,
              fontWeight: hasFile ? FontWeight.w600 : FontWeight.w400,
              color: hasFile ? AppColors.navy : AppColors.textMuted,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}


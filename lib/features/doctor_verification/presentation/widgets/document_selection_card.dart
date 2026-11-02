import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Reusable document-selection card for Doctor Verification onboarding.
///
/// Fully UI-only & in-memory:
/// - Provides sample demo filenames
/// - Displays "Selected for preview" state with Replace & Remove actions
/// - Strictly avoids claims of actual cloud upload
class DocumentSelectionCard extends StatelessWidget {
  final String title;
  final bool isRequired;
  final String helperText;
  final IconData icon;
  final String? selectedFileName;
  final String? errorText;
  final ValueChanged<String> onDocumentSelected;
  final VoidCallback onDocumentRemoved;

  const DocumentSelectionCard({
    super.key,
    required this.title,
    required this.isRequired,
    required this.helperText,
    required this.icon,
    required this.selectedFileName,
    required this.onDocumentSelected,
    required this.onDocumentRemoved,
    this.errorText,
  });

  static const List<Map<String, String>> sampleDocuments = [
    {
      'name': 'bmdc_registration_certificate_official.pdf',
      'type': 'PDF Document (1.8 MB)',
      'icon': 'pdf',
    },
    {
      'name': 'primary_degree_convocation_cert.pdf',
      'type': 'PDF Document (2.4 MB)',
      'icon': 'pdf',
    },
    {
      'name': 'fcps_specialty_qualification_proof.pdf',
      'type': 'PDF Document (3.1 MB)',
      'icon': 'pdf',
    },
    {
      'name': 'bmdc_smart_license_front_back.jpg',
      'type': 'JPEG Image (980 KB)',
      'icon': 'image',
    },
    {
      'name': 'medical_college_provisional_degree.pdf',
      'type': 'PDF Document (1.2 MB)',
      'icon': 'pdf',
    },
  ];

  void _showSampleDocumentDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.description_outlined,
                color: AppColors.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Expanded(
              child: Text(
                'Select Demo Document',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'UI Preview Only: Select a sample document file to preview the verification review state.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Sample Demo Files:',
              style: AppTypography.labelMedium.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.maxFinite,
              height: 220,
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: sampleDocuments.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final doc = sampleDocuments[index];
                  final isChosen = selectedFileName == doc['name'];

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: doc['icon'] == 'pdf'
                            ? const Color(0xFFFEE2E2)
                            : const Color(0xFFE0E7FF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        doc['icon'] == 'pdf'
                            ? Icons.picture_as_pdf_rounded
                            : Icons.image_rounded,
                        color: doc['icon'] == 'pdf'
                            ? const Color(0xFFDC2626)
                            : const Color(0xFF4F46E5),
                        size: 20,
                      ),
                    ),
                    title: Text(
                      doc['name']!,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      doc['type']!,
                      style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                    ),
                    trailing: isChosen
                        ? const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 20)
                        : const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textMuted),
                    onTap: () {
                      Navigator.pop(dialogCtx);
                      onDocumentSelected(doc['name']!);
                    },
                  );
                },
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasFile = selectedFileName != null;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: hasFile ? const Color(0xFFF0FDF4) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: errorText != null
              ? AppColors.error
              : (hasFile ? const Color(0xFF86EFAC) : AppColors.borderLight),
          width: errorText != null ? 1.5 : (hasFile ? 1.2 : 1.0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Title & Badge
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: hasFile
                      ? const Color(0xFFDCFCE7)
                      : AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: hasFile ? const Color(0xFF15803D) : AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: AppTypography.titleSmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                              fontSize: 13,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isRequired
                                ? (hasFile
                                    ? const Color(0xFFDCFCE7)
                                    : const Color(0xFFFEF3C7))
                                : const Color(0xFFE2E8F0),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isRequired ? 'Required' : 'Optional',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: isRequired
                                  ? (hasFile
                                      ? const Color(0xFF15803D)
                                      : const Color(0xFFB45309))
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      helperText,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          // File Area
          if (!hasFile) ...[
            // Soft dashed/outlined placeholder
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFCBD5E1),
                  style: BorderStyle.solid,
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.cloud_upload_outlined,
                    color: AppColors.primary,
                    size: 26,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'PDF, JPEG or PNG (Demo max 5MB)',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 32,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      onPressed: () => _showSampleDocumentDialog(context),
                      icon: const Icon(Icons.file_open_outlined, size: 14),
                      label: const Text(
                        'Choose Document',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            // Selected File State
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.description_rounded,
                      color: Color(0xFF15803D),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selectedFileName!,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        const Row(
                          children: [
                            Icon(Icons.check_circle_rounded, size: 12, color: Color(0xFF15803D)),
                            SizedBox(width: 4),
                            Text(
                              'Selected for preview',
                              style: TextStyle(
                                fontSize: 10,
                                color: Color(0xFF15803D),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                    ),
                    onPressed: () => _showSampleDocumentDialog(context),
                    child: const Text('Replace', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.error),
                    onPressed: onDocumentRemoved,
                  ),
                ],
              ),
            ),
          ],

          if (errorText != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.error_outline_rounded, size: 14, color: AppColors.error),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    errorText!,
                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}


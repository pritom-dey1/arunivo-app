import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/community_state_controller.dart';
import '../../data/models/community_article_model.dart';

/// Modal bottom sheet for creating and publishing a community post as a verified doctor.
class CreateCommunityPostSheet extends StatefulWidget {
  const CreateCommunityPostSheet({super.key});

  static Future<bool?> show(BuildContext context) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const CreateCommunityPostSheet(),
    );
  }

  @override
  State<CreateCommunityPostSheet> createState() =>
      _CreateCommunityPostSheetState();
}

class _CreateCommunityPostSheetState extends State<CreateCommunityPostSheet> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _takeawayController = TextEditingController();

  CommunityTopic _selectedTopic = CommunityTopic.everydayWellness;
  String? _selectedImage = 'assets/images/post_hydration.jpg';
  String? _attachedFileName;
  String? _attachedFileSize;
  bool _isSubmitting = false;

  final List<Map<String, String>> _availableImages = [
    {'label': 'Hydration & Water', 'asset': 'assets/images/post_hydration.jpg'},
    {'label': 'Nutrition & Diet', 'asset': 'assets/images/post_nutrition.jpg'},
    {'label': 'Blood Pressure', 'asset': 'assets/images/post_bp_habits.jpg'},
    {'label': 'Sleep & Rest', 'asset': 'assets/images/post_sleep.jpg'},
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _takeawayController.dispose();
    super.dispose();
  }

  void _handlePublish() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    final takeaway = _takeawayController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a post title or topic.'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please write your post content or medical advice.'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final currentUser = AuthController.instance.currentUser;
    final doctorName = currentUser?.fullName.isNotEmpty == true
        ? (currentUser!.fullName.startsWith('Dr.')
            ? currentUser.fullName
            : 'Dr. ${currentUser.fullName}')
        : 'Dr. Practitioner';

    final newArticle = CommunityArticleModel(
      id: 'article_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      excerpt: content.length > 130 ? '${content.substring(0, 130)}...' : content,
      topic: _selectedTopic,
      topicBadge: _selectedTopic.label,
      author: ArticleAuthorModel(
        id: currentUser?.id ?? 'dr_${DateTime.now().millisecondsSinceEpoch}',
        name: doctorName,
        role: 'Verified Medical Practitioner',
        isDoctor: true,
        avatarAsset: 'assets/images/doctor_tanvir.jpg',
      ),
      publishedDate: 'Just now',
      readingTimeMinutes: (content.split(' ').length / 100).ceil().clamp(1, 10),
      coverImageAsset: _selectedImage ?? 'assets/images/post_hydration.jpg',
      intro: content,
      sections: [
        ArticleSectionModel(
          heading: "Doctor's Clinical Insight",
          body: content,
        ),
        if (_attachedFileName != null)
          ArticleSectionModel(
            heading: "Attached Clinical Document",
            body: "📄 $_attachedFileName (${_attachedFileSize ?? 'Document'})",
          ),
      ],
      takeaway: takeaway.isNotEmpty
          ? takeaway
          : 'Consult with a verified doctor if you experience persistent symptoms.',
      likeCount: 0,
      isLikedByMe: false,
      comments: const [],
    );

    CommunityStateController().addArticle(newArticle);

    Navigator.of(context).pop(true);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            const SizedBox(width: AppSpacing.sm),
            const Expanded(
              child: Text(
                'Post published to Arunivo Community!',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.navy,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _selectDocumentFile() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXl),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Attach Medical Document',
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Select a medical case summary, guideline, or test reference:',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _buildFileOption(
                name: 'Clinical_Case_Study_2026.pdf',
                details: '1.4 MB • Medical Case File',
                icon: Icons.picture_as_pdf_rounded,
                color: Colors.redAccent,
                onTap: () {
                  setState(() {
                    _attachedFileName = 'Clinical_Case_Study_2026.pdf';
                    _attachedFileSize = '1.4 MB';
                  });
                  Navigator.pop(sheetContext);
                },
              ),
              const SizedBox(height: AppSpacing.xs),
              _buildFileOption(
                name: 'Patient_Health_Guideline.pdf',
                details: '850 KB • Clinical Advisory',
                icon: Icons.picture_as_pdf_rounded,
                color: Colors.redAccent,
                onTap: () {
                  setState(() {
                    _attachedFileName = 'Patient_Health_Guideline.pdf';
                    _attachedFileSize = '850 KB';
                  });
                  Navigator.pop(sheetContext);
                },
              ),
              const SizedBox(height: AppSpacing.xs),
              _buildFileOption(
                name: 'Prescription_Template_General.docx',
                details: '320 KB • Word Document',
                icon: Icons.description_rounded,
                color: Colors.blueAccent,
                onTap: () {
                  setState(() {
                    _attachedFileName = 'Prescription_Template_General.docx';
                    _attachedFileSize = '320 KB';
                  });
                  Navigator.pop(sheetContext);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFileOption({
    required String name,
    required String details,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: AppTypography.titleSmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    details,
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final currentUser = AuthController.instance.currentUser;
    final doctorName = currentUser?.fullName.isNotEmpty == true
        ? (currentUser!.fullName.startsWith('Dr.')
            ? currentUser.fullName
            : 'Dr. ${currentUser.fullName}')
        : 'Dr. Practitioner';

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.90,
      ),
      margin: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Modal Handle Bar
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 10, bottom: 8),
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Modal Header
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Create Community Post',
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 22),
                    splashRadius: 20,
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Scrollable Composer Form
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Author Identity Row (Facebook style)
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: AppColors.primaryContainer,
                          child: Text(
                            doctorName.split(' ').map((p) => p.isNotEmpty ? p[0] : '').take(2).join(),
                            style: AppTypography.labelMedium.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      doctorName,
                                      style: AppTypography.titleSmall.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.navy,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.verified_rounded,
                                    color: AppColors.primary,
                                    size: 15,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'Public • Arunivo Health Community',
                                  style: AppTypography.labelSmall.copyWith(
                                    color: AppColors.primary,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Post Title Input
                    TextField(
                      key: const Key('create_post_title_input'),
                      controller: _titleController,
                      style: AppTypography.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Post Title / Health Topic...',
                        hintStyle: AppTypography.titleMedium.copyWith(
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),

                    const SizedBox(height: AppSpacing.sm),

                    // Topic / Category Selector Chips
                    Text(
                      'Select Category:',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          CommunityTopic.everydayWellness,
                          CommunityTopic.nutrition,
                          CommunityTopic.mentalWellbeing,
                          CommunityTopic.familyHealth,
                        ].map((topic) {
                          final isSelected = _selectedTopic == topic;
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(topic.label),
                              selected: isSelected,
                              onSelected: (_) =>
                                  setState(() => _selectedTopic = topic),
                              selectedColor: AppColors.primaryContainer,
                              labelStyle: TextStyle(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                fontSize: 12,
                              ),
                              side: BorderSide(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.borderLight,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.md),

                    // Main Body Content
                    TextField(
                      key: const Key('create_post_content_input'),
                      controller: _contentController,
                      maxLines: 6,
                      minLines: 4,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.navy,
                        height: 1.45,
                      ),
                      decoration: InputDecoration(
                        hintText:
                            'Share medical guidance, symptoms to watch out for, preventative health advice, or clinical updates...',
                        hintStyle: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textMuted,
                        ),
                        filled: true,
                        fillColor: AppColors.background.withValues(alpha: 0.6),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                          borderSide: const BorderSide(color: AppColors.borderLight),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                          borderSide: const BorderSide(color: AppColors.borderLight),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.md),

                    // Optional Takeaway
                    TextField(
                      controller: _takeawayController,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.navy,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Key Takeaway for Readers (Optional)',
                        hintText: 'e.g. Always consult your doctor before altering medication.',
                        prefixIcon: const Icon(Icons.lightbulb_outline_rounded, size: 20),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                          borderSide: const BorderSide(color: AppColors.borderLight),
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Cover Photo / Media Attachment Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.image_outlined, color: Color(0xFF10B981), size: 20),
                            const SizedBox(width: 6),
                            Text(
                              'Attach Cover Photo:',
                              style: AppTypography.labelMedium.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.navy,
                              ),
                            ),
                          ],
                        ),
                        if (_selectedImage != null)
                          TextButton(
                            onPressed: () => setState(() => _selectedImage = null),
                            child: const Text('Remove Photo', style: TextStyle(color: AppColors.error, fontSize: 12)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _availableImages.map((img) {
                          final isSelected = _selectedImage == img['asset'];
                          return GestureDetector(
                            onTap: () => setState(() => _selectedImage = img['asset']),
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected ? AppColors.primary : AppColors.borderLight,
                                  width: isSelected ? 2.5 : 1.0,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Stack(
                                  children: [
                                    Image.asset(
                                      img['asset']!,
                                      width: 80,
                                      height: 60,
                                      fit: BoxFit.cover,
                                    ),
                                    if (isSelected)
                                      Positioned(
                                        right: 4,
                                        top: 4,
                                        child: Container(
                                          padding: const EdgeInsets.all(2),
                                          decoration: const BoxDecoration(
                                            color: AppColors.primary,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(Icons.check, color: Colors.white, size: 12),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Document / File Attachment Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.attach_file_rounded, color: Color(0xFF6366F1), size: 20),
                            const SizedBox(width: 6),
                            Text(
                              'Attach Document / File:',
                              style: AppTypography.labelMedium.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.navy,
                              ),
                            ),
                          ],
                        ),
                        if (_attachedFileName != null)
                          TextButton(
                            onPressed: () => setState(() {
                              _attachedFileName = null;
                              _attachedFileSize = null;
                            }),
                            child: const Text('Remove File', style: TextStyle(color: AppColors.error, fontSize: 12)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (_attachedFileName == null)
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          key: const Key('create_post_select_file_button'),
                          onPressed: _selectDocumentFile,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            side: const BorderSide(color: AppColors.borderLight),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.upload_file_rounded, color: Color(0xFF6366F1), size: 20),
                          label: const Text(
                            'Browse File (PDF, DOCX, Medical Report)',
                            style: TextStyle(color: AppColors.navy, fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEF2FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFC7D2FE)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.picture_as_pdf_rounded, color: Colors.redAccent, size: 22),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _attachedFileName!,
                                    style: AppTypography.bodySmall.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.navy,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    _attachedFileSize ?? 'Attached file',
                                    style: AppTypography.labelSmall.copyWith(
                                      color: AppColors.textSecondary,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.textMuted),
                              onPressed: () => setState(() {
                                _attachedFileName = null;
                                _attachedFileSize = null;
                              }),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const Divider(height: 1),

            // Bottom Publish Action
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  key: const Key('create_post_publish_button'),
                  onPressed: _isSubmitting ? null : _handlePublish,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                  ),
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: Text(
                    _isSubmitting ? 'Publishing...' : 'Publish Post',
                    style: AppTypography.labelLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


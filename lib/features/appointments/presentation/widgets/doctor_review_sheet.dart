import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../data/appointments_state_controller.dart';
import '../../data/models/appointment_model.dart';

/// Interactive modal sheet enabling patients to submit ratings and reviews
/// for completed doctor consultations.
class DoctorReviewSheet extends StatefulWidget {
  final AppointmentModel appointment;

  const DoctorReviewSheet({super.key, required this.appointment});

  static Future<void> show(
    BuildContext context, {
    required AppointmentModel appointment,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => DoctorReviewSheet(appointment: appointment),
    );
  }

  @override
  State<DoctorReviewSheet> createState() => _DoctorReviewSheetState();
}

class _DoctorReviewSheetState extends State<DoctorReviewSheet> {
  int _selectedRating = 5;
  final TextEditingController _commentController = TextEditingController();
  final Set<String> _selectedTags = {};

  static const List<String> _quickTags = [
    'Listened attentively',
    'Accurate diagnosis',
    'Clear medication advice',
    'Empathetic & polite',
    'On-time consultation',
    'Reassuring follow-up',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.appointment.rating != null && widget.appointment.rating! > 0) {
      _selectedRating = widget.appointment.rating!.round();
    }
    if (widget.appointment.reviewComment != null) {
      _commentController.text = widget.appointment.reviewComment!;
    }
    if (widget.appointment.reviewTags != null) {
      _selectedTags.addAll(widget.appointment.reviewTags!);
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  String get _ratingLabel {
    switch (_selectedRating) {
      case 1:
        return 'Needs Improvement';
      case 2:
        return 'Fair Experience';
      case 3:
        return 'Good & Helpful';
      case 4:
        return 'Very Good Consultation';
      case 5:
      default:
        return 'Excellent & Highly Recommended';
    }
  }

  void _submitReview() {
    final comment = _commentController.text.trim();
    AppointmentsStateController().addAppointmentReview(
      appointmentId: widget.appointment.id,
      rating: _selectedRating.toDouble(),
      comment: comment.isNotEmpty ? comment : null,
      tags: _selectedTags.isNotEmpty ? _selectedTags.toList() : null,
    );

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Thank you! Review for ${widget.appointment.doctorName} recorded.',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        AppSpacing.xl + bottomInset,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Drag Handle
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.borderSubtle,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Title and Close
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Rate & Review Doctor', style: AppTypography.titleLarge),
                        const SizedBox(height: 2),
                        Text(
                          'Help other patients across Bangladesh find verified care',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.md),
              const Divider(height: 1, color: AppColors.borderSubtle),
              const SizedBox(height: AppSpacing.md),

              // Doctor Profile Card
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant.withValues(alpha: 0.5),
                  borderRadius: AppSpacing.roundedMd,
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.primaryContainer,
                      backgroundImage: AssetImage(widget.appointment.doctorAvatar),
                      onBackgroundImageError: (exception, stackTrace) {},
                      child: widget.appointment.doctorAvatar.isEmpty
                          ? Text(
                              widget.appointment.doctorName.isNotEmpty
                                  ? widget.appointment.doctorName[0]
                                  : 'D',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            )
                          : null,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.appointment.doctorName,
                            style: AppTypography.titleSmall.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            widget.appointment.specialty,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Consultation completed on ${widget.appointment.timeSlot}',
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.textMuted,
                              fontSize: 10.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Rating Stars
              Center(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        final starNumber = index + 1;
                        final isFilled = starNumber <= _selectedRating;
                        return IconButton(
                          iconSize: 36,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          icon: Icon(
                            isFilled ? Icons.star_rounded : Icons.star_border_rounded,
                            color: isFilled
                                ? const Color(0xFFF59E0B)
                                : AppColors.borderSubtle,
                          ),
                          onPressed: () => setState(() => _selectedRating = starNumber),
                        );
                      }),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _ratingLabel,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFD97706),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Quick Tag Selection
              Text(
                'What went well during your visit?',
                style: AppTypography.labelMedium.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: _quickTags.map((tag) {
                  final isSelected = _selectedTags.contains(tag);
                  return FilterChip(
                    label: Text(tag),
                    selected: isSelected,
                    labelStyle: TextStyle(
                      fontSize: 11.5,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? AppColors.primary : AppColors.textPrimary,
                    ),
                    selectedColor: AppColors.primaryContainer.withValues(alpha: 0.6),
                    backgroundColor: AppColors.surface,
                    side: BorderSide(
                      color: isSelected ? AppColors.primary : AppColors.borderSubtle,
                      width: isSelected ? 1.3 : 1.0,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedTags.add(tag);
                        } else {
                          _selectedTags.remove(tag);
                        }
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Detailed Comment Input
              Text(
                'Written Feedback (Optional)',
                style: AppTypography.labelMedium.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              TextField(
                controller: _commentController,
                maxLines: 3,
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Share more about your diagnosis, medicines advice, and overall care...',
                  hintStyle: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                  filled: true,
                  fillColor: AppColors.surfaceVariant.withValues(alpha: 0.4),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.borderSubtle),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.borderSubtle),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Submit Action
              AppButton(
                label: widget.appointment.isReviewed ? 'Update Review' : 'Submit Review',
                icon: Icons.star_rounded,
                onPressed: _submitReview,
              ),

              const SizedBox(height: AppSpacing.xs),
              Center(
                child: Text(
                  'Your review is verified and helps maintain high quality medical care.',
                  textAlign: TextAlign.center,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textMuted,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

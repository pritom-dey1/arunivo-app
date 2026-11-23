import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../appointments/data/models/appointment_model.dart';

/// Interactive Health Stats & Smooth Trend Graph Card driven by real user records.
class HealthActivityGraphCard extends StatefulWidget {
  final int totalAppointments;
  final int totalPrescriptions;
  final List<AppointmentModel> appointments;

  const HealthActivityGraphCard({
    super.key,
    required this.totalAppointments,
    required this.totalPrescriptions,
    this.appointments = const [],
  });

  @override
  State<HealthActivityGraphCard> createState() =>
      _HealthActivityGraphCardState();
}

class _HealthActivityGraphCardState extends State<HealthActivityGraphCard> {
  int _selectedFilter = 0; // 0: Weekly Activity, 1: Completion

  List<double> _buildWeekdayPoints({required bool completedOnly}) {
    final counts = List<int>.filled(7, 0);
    for (final apt in widget.appointments) {
      if (completedOnly && apt.status != AppointmentStatus.completed) {
        continue;
      }
      final idx = (apt.dateTime.weekday - 1).clamp(0, 6);
      counts[idx] += 1;
    }
    final maxCount = counts.reduce((a, b) => a > b ? a : b);
    if (maxCount == 0) {
      return List<double>.filled(7, 0.0);
    }
    return counts.map((c) => (c / maxCount) * 85.0).toList();
  }

  @override
  Widget build(BuildContext context) {
    final completedCount = widget.appointments
        .where((a) => a.status == AppointmentStatus.completed)
        .length;
    final hasAnyData = widget.appointments.isNotEmpty;
    final points = _buildWeekdayPoints(completedOnly: _selectedFilter == 1);

    return GlassCard(
      accentColor: AppColors.secondary,
      borderRadius: 24,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header with Title + Toggle Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.show_chart_rounded,
                            size: 16,
                            color: AppColors.secondary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Health Activity & Stats',
                            style: AppTypography.titleSmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _selectedFilter == 0
                          ? 'Consultation activity by day of week'
                          : 'Completed visits by day of week',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildFilterChip('Booked', 0),
                    _buildFilterChip('Completed', 1),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          // 2. Micro Stats Highlights (100% real user metrics)
          Row(
            children: [
              _buildMicroStat(
                label: 'Consultations',
                value: '${widget.totalAppointments} Logged',
                accentColor: AppColors.primary,
              ),
              const SizedBox(width: 8),
              _buildMicroStat(
                label: 'Completed',
                value: '$completedCount Visits',
                accentColor: AppColors.secondary,
              ),
              const SizedBox(width: 8),
              _buildMicroStat(
                label: 'Prescriptions',
                value: '${widget.totalPrescriptions} Issued',
                accentColor: const Color(0xFF6366F1),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          // 3. Real Activity Graph or Clean Empty Baseline
          if (!hasAnyData)
            Container(
              height: 110,
              width: double.infinity,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.borderSubtle.withValues(alpha: 0.7),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.insights_rounded,
                    size: 24,
                    color: AppColors.textMuted.withValues(alpha: 0.75),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'No consultation activity recorded yet',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
          else ...[
            SizedBox(
              height: 140,
              width: double.infinity,
              child: CustomPaint(
                painter: _TrendGraphPainter(
                  points: points,
                  primaryColor: _selectedFilter == 0
                      ? AppColors.primary
                      : AppColors.secondary,
                  gradientColor: _selectedFilter == 0
                      ? const Color(0xFF5389F5)
                      : const Color(0xFF38C5B6),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            // 4. Days of week labels (Mon -> Sun)
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _AxisLabel('Mon'),
                _AxisLabel('Tue'),
                _AxisLabel('Wed'),
                _AxisLabel('Thu'),
                _AxisLabel('Fri'),
                _AxisLabel('Sat'),
                _AxisLabel('Sun'),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, int index) {
    final isSelected = _selectedFilter == index;
    return GestureDetector(
      onTap: () {
        if (!isSelected) {
          setState(() => _selectedFilter = index);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildMicroStat({
    required String label,
    required String value,
    required Color accentColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.90),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: accentColor.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AxisLabel extends StatelessWidget {
  final String text;
  const _AxisLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w600,
        color: AppColors.textMuted,
      ),
    );
  }
}

/// Custom painter that renders a curved Bezier line and soft gradient fill.
class _TrendGraphPainter extends CustomPainter {
  final List<double> points;
  final Color primaryColor;
  final Color gradientColor;

  _TrendGraphPainter({
    required this.points,
    required this.primaryColor,
    required this.gradientColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final width = size.width;
    final height = size.height;

    // Draw subtle horizontal grid lines
    final gridPaint = Paint()
      ..color = AppColors.borderSubtle.withValues(alpha: 0.5)
      ..strokeWidth = 1.0;

    for (int i = 1; i <= 3; i++) {
      final y = (height / 4) * i;
      canvas.drawLine(Offset(0, y), Offset(width, y), gridPaint);
    }

    final double stepX = width / (points.length - 1);
    final minVal = 0.0;
    final maxVal = 100.0;

    final List<Offset> coordinates = [];
    for (int i = 0; i < points.length; i++) {
      final normalizedY = (points[i] - minVal) / (maxVal - minVal);
      // Invert Y coordinate for canvas (0 at top, height at bottom)
      final y = height - (normalizedY * (height * 0.82)) - (height * 0.08);
      final x = i * stepX;
      coordinates.add(Offset(x, y));
    }

    // Build smooth cubic Bezier path
    final path = Path();
    path.moveTo(coordinates[0].dx, coordinates[0].dy);

    for (int i = 0; i < coordinates.length - 1; i++) {
      final p0 = coordinates[i];
      final p1 = coordinates[i + 1];

      final controlX = (p0.dx + p1.dx) / 2;
      path.cubicTo(controlX, p0.dy, controlX, p1.dy, p1.dx, p1.dy);
    }

    // 1. Draw Gradient Fill Under Path
    final fillPath = Path.from(path)
      ..lineTo(coordinates.last.dx, height)
      ..lineTo(coordinates.first.dx, height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          primaryColor.withValues(alpha: 0.28),
          primaryColor.withValues(alpha: 0.08),
          primaryColor.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, width, height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);

    // 2. Draw Stroke Line
    final strokePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [gradientColor, primaryColor],
      ).createShader(Rect.fromLTWH(0, 0, width, height))
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path, strokePaint);

    // 3. Highlight the peak & latest data points with glowing halo
    int peakIndex = 0;
    double maxPoint = -1;
    for (int i = 0; i < points.length; i++) {
      if (points[i] > maxPoint) {
        maxPoint = points[i];
        peakIndex = i;
      }
    }

    // Draw glowing circles at peak and latest point
    final highlightIndices = {peakIndex, points.length - 1};

    for (final index in highlightIndices) {
      final pt = coordinates[index];

      // Glow shadow
      canvas.drawCircle(
        pt,
        8,
        Paint()
          ..color = primaryColor.withValues(alpha: 0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );

      // Outer ring
      canvas.drawCircle(pt, 4.5, Paint()..color = Colors.white);

      // Inner dot
      canvas.drawCircle(pt, 2.5, Paint()..color = primaryColor);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendGraphPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.primaryColor != primaryColor;
  }
}

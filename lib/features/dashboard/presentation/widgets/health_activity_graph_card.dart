import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Interactive Health Stats & Smooth Trend Graph Card.
///
/// Implements:
/// - Key health adherence stats (Consultations, Prescriptions, Health Index, Vitals).
/// - Custom Bezier smooth curved trend line with atmospheric gradient fill.
/// - Glowing peak data indicators.
/// - Responsive layout and subtle grid guides.
class HealthActivityGraphCard extends StatefulWidget {
  final int totalAppointments;
  final int totalPrescriptions;

  const HealthActivityGraphCard({
    super.key,
    required this.totalAppointments,
    required this.totalPrescriptions,
  });

  @override
  State<HealthActivityGraphCard> createState() =>
      _HealthActivityGraphCardState();
}

class _HealthActivityGraphCardState extends State<HealthActivityGraphCard> {
  int _selectedFilter = 0; // 0: Weekly Activity, 1: Health Index

  // Normalized trend data points (Mon to Sun)
  static const List<double> _weeklyActivityPoints = [
    35.0,
    55.0,
    45.0,
    85.0,
    65.0,
    90.0,
    75.0,
  ];

  static const List<double> _healthIndexPoints = [
    78.0,
    82.0,
    80.0,
    88.0,
    86.0,
    92.0,
    94.0,
  ];

  @override
  Widget build(BuildContext context) {
    final points = _selectedFilter == 0
        ? _weeklyActivityPoints
        : _healthIndexPoints;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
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
                          ? 'Weekly consultation & care cadence'
                          : 'Overall wellness regularity score',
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
                    _buildFilterChip('Activity', 0),
                    _buildFilterChip('Index', 1),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          // 2. Micro Stats Highlights
          Row(
            children: [
              _buildMicroStat(
                label: 'Consultations',
                value: '${widget.totalAppointments} Logged',
                accentColor: AppColors.primary,
              ),
              const SizedBox(width: 8),
              _buildMicroStat(
                label: 'Care Regularity',
                value: '94%',
                accentColor: AppColors.secondary,
              ),
              const SizedBox(width: 8),
              _buildMicroStat(
                label: 'Health Score',
                value: '92 / 100',
                accentColor: const Color(0xFF6366F1),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          // 3. Smooth Bezier Graph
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
          color: accentColor.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: accentColor.withValues(alpha: 0.15)),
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

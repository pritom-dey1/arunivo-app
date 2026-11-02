import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/glass_card.dart';

/// Premium clinical analytics, weekly patient volume trend graph, and practice summary stats.
class DoctorPracticeAnalyticsCard extends StatefulWidget {
  const DoctorPracticeAnalyticsCard({super.key});

  @override
  State<DoctorPracticeAnalyticsCard> createState() =>
      _DoctorPracticeAnalyticsCardState();
}

class _DoctorPracticeAnalyticsCardState
    extends State<DoctorPracticeAnalyticsCard> {
  // 0: Patients Volume, 1: Chamber Hours, 2: Revenue
  int _selectedMetric = 0;

  static const List<double> _patientVolumePoints = [
    12.0,
    18.0,
    15.0,
    24.0,
    20.0,
    30.0,
    22.0,
  ];

  static const List<double> _chamberHoursPoints = [
    4.5,
    6.0,
    5.0,
    7.5,
    6.5,
    8.5,
    6.0,
  ];

  static const List<double> _revenuePoints = [
    14.0,
    21.0,
    18.0,
    29.0,
    24.0,
    36.0,
    26.0,
  ];

  @override
  Widget build(BuildContext context) {
    final points = _selectedMetric == 0
        ? _patientVolumePoints
        : _selectedMetric == 1
            ? _chamberHoursPoints
            : _revenuePoints;

    final primaryColor = _selectedMetric == 0
        ? AppColors.primary
        : _selectedMetric == 1
            ? const Color(0xFF0D9488)
            : const Color(0xFF10B981);

    final gradientColor = _selectedMetric == 0
        ? const Color(0xFF60A5FA)
        : _selectedMetric == 1
            ? const Color(0xFF2DD4BF)
            : const Color(0xFF34D399);

    final metricTitle = _selectedMetric == 0
        ? 'Weekly Patient Flow'
        : _selectedMetric == 1
            ? 'Clinical Practice Hours'
            : 'Estimated Revenue';

    final metricSubtitle = _selectedMetric == 0
        ? '141 patients consulted this week (+16% vs last week)'
        : _selectedMetric == 1
            ? '44.0 active consultation hours logged'
            : '৳ 168,000 gross consultations revenue';

    return GlassCard(
      accentColor: primaryColor,
      borderRadius: 24,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header with Title + Metric Switcher Chips
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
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
                            color: primaryColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            _selectedMetric == 0
                                ? Icons.people_alt_rounded
                                : _selectedMetric == 1
                                    ? Icons.timer_outlined
                                    : Icons.trending_up_rounded,
                            size: 16,
                            color: primaryColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            metricTitle,
                            style: AppTypography.titleSmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      metricSubtitle,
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
                    _buildFilterChip('Patients', 0),
                    _buildFilterChip('Hours', 1),
                    _buildFilterChip('Rev', 2),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          // 2. Summary KPI Metric Tiles
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  label: 'Total Patients',
                  value: '1,482',
                  trend: '+14% MoM',
                  trendUp: true,
                  accentColor: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  label: 'Care Satisfaction',
                  value: '4.9 ★',
                  trend: '320 reviews',
                  trendUp: true,
                  accentColor: const Color(0xFFD97706),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  label: 'Avg Chamber',
                  value: '18 min',
                  trend: 'Optimal flow',
                  trendUp: true,
                  accentColor: const Color(0xFF10B981),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          // 3. Smooth Bezier Graph
          SizedBox(
            height: 145,
            width: double.infinity,
            child: CustomPaint(
              painter: _DoctorTrendGraphPainter(
                points: points,
                primaryColor: primaryColor,
                gradientColor: gradientColor,
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.xs),

          // 4. Days of week labels (Mon -> Sun) with Peak indicator
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _DayLabel('Mon', isPeak: false),
              _DayLabel('Tue', isPeak: false),
              _DayLabel('Wed', isPeak: false),
              _DayLabel('Thu', isPeak: false),
              _DayLabel('Fri', isPeak: false),
              _DayLabel('Sat', isPeak: true),
              _DayLabel('Sun', isPeak: false),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          // 5. Consultation Channels Ratio Breakdown
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Consultation Modes',
                        style: AppTypography.labelMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'This Month',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Stacked Visual Progress Bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SizedBox(
                    height: 8,
                    child: Row(
                      children: [
                        Expanded(
                          flex: 65,
                          child: Container(color: AppColors.primary),
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          flex: 35,
                          child: Container(color: const Color(0xFF10B981)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'In-Person: 65%',
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF10B981),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Online: 35%',
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, int index) {
    final isSelected = _selectedMetric == index;
    return GestureDetector(
      onTap: () {
        if (!isSelected) {
          setState(() => _selectedMetric = index);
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
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: isSelected ? AppColors.navy : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  Widget _buildMetricTile({
    required String label,
    required String value,
    required String trend,
    required bool trendUp,
    required Color accentColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accentColor.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTypography.titleSmall.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (trendUp)
                Icon(
                  Icons.arrow_upward_rounded,
                  size: 10,
                  color: accentColor,
                ),
              const SizedBox(width: 2),
              Flexible(
                child: Text(
                  trend,
                  style: AppTypography.labelSmall.copyWith(
                    color: accentColor,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayLabel extends StatelessWidget {
  final String label;
  final bool isPeak;

  const _DayLabel(this.label, {required this.isPeak});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: AppTypography.labelSmall.copyWith(
        color: isPeak ? AppColors.primary : AppColors.textMuted,
        fontWeight: isPeak ? FontWeight.w700 : FontWeight.w500,
        fontSize: 10.5,
      ),
    );
  }
}

class _DoctorTrendGraphPainter extends CustomPainter {
  final List<double> points;
  final Color primaryColor;
  final Color gradientColor;

  _DoctorTrendGraphPainter({
    required this.points,
    required this.primaryColor,
    required this.gradientColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final minVal = points.reduce(math.min);
    final maxVal = points.reduce(math.max);
    final range = (maxVal - minVal) == 0 ? 1.0 : (maxVal - minVal);

    // Padding for aesthetic curve rendering
    const double padTop = 18.0;
    const double padBottom = 16.0;
    final usableHeight = size.height - padTop - padBottom;
    final stepX = size.width / (points.length - 1);

    // Subtle horizontal grid guides
    final gridPaint = Paint()
      ..color = AppColors.borderLight.withValues(alpha: 0.6)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 3; i++) {
      final y = padTop + (usableHeight / 2) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final path = Path();
    final fillPath = Path();

    final List<Offset> computedOffsets = [];
    for (int i = 0; i < points.length; i++) {
      final normalized = (points[i] - minVal) / range;
      final x = i * stepX;
      final y = padTop + (1.0 - normalized) * usableHeight;
      computedOffsets.add(Offset(x, y));
    }

    path.moveTo(computedOffsets[0].dx, computedOffsets[0].dy);
    fillPath.moveTo(computedOffsets[0].dx, computedOffsets[0].dy);

    for (int i = 0; i < computedOffsets.length - 1; i++) {
      final p0 = computedOffsets[i];
      final p1 = computedOffsets[i + 1];

      final controlX = (p0.dx + p1.dx) / 2;
      path.cubicTo(controlX, p0.dy, controlX, p1.dy, p1.dx, p1.dy);
      fillPath.cubicTo(controlX, p0.dy, controlX, p1.dy, p1.dx, p1.dy);
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.lineTo(0, size.height);
    fillPath.close();

    // Atmosphere Gradient Fill
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          gradientColor.withValues(alpha: 0.28),
          primaryColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);

    // Smooth Bezier Curve Stroke
    final strokePaint = Paint()
      ..color = primaryColor
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path, strokePaint);

    // Find and draw glowing peak point indicator
    int peakIndex = 0;
    double maxP = points[0];
    for (int i = 1; i < points.length; i++) {
      if (points[i] > maxP) {
        maxP = points[i];
        peakIndex = i;
      }
    }

    final peakOffset = computedOffsets[peakIndex];

    // Outer Glow
    final glowPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(peakOffset, 9, glowPaint);

    // Inner Solid Dot
    final dotPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(peakOffset, 4.5, dotPaint);

    // White Core
    final corePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(peakOffset, 2.0, corePaint);
  }

  @override
  bool shouldRepaint(covariant _DoctorTrendGraphPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.gradientColor != gradientColor;
  }
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Lightweight, custom Flutter vector composition representing doctor care
/// and voluntary blood support connected by a harmonious visual path.
///
/// Features subtle ambient floating movement when animations are active.
class HeroVectorIllustration extends StatelessWidget {
  final double animationProgress;

  const HeroVectorIllustration({super.key, required this.animationProgress});

  @override
  Widget build(BuildContext context) {
    // Purely decorative artwork is excluded from screen reader announcements
    return ExcludeSemantics(
      child: SizedBox(
        width: 140,
        height: 110,
        child: CustomPaint(
          painter: _HeroVectorPainter(progress: animationProgress),
        ),
      ),
    );
  }
}

class _HeroVectorPainter extends CustomPainter {
  final double progress;

  _HeroVectorPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Small, restrained floating offset (max 3 pixels)
    final floatOffset = math.sin(progress * 2 * math.pi) * 3.0;

    // 1. Soft ambient glow background discs
    final glowPaintBlue = Paint()
      ..color = AppColors.primaryLight.withValues(alpha: 0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);
    canvas.drawCircle(
      Offset(w * 0.35, h * 0.45 + floatOffset),
      32,
      glowPaintBlue,
    );

    final glowPaintTeal = Paint()
      ..color = AppColors.secondary.withValues(alpha: 0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    canvas.drawCircle(
      Offset(w * 0.72, h * 0.55 - floatOffset),
      26,
      glowPaintTeal,
    );

    // 2. Harmonious connecting ribbon path (Curved line linking doctor motif to blood-drop motif)
    final pathPaint = Paint()
      ..color = AppColors.secondaryLight.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final ribbonPath = Path();
    ribbonPath.moveTo(w * 0.35, h * 0.65 + floatOffset);
    ribbonPath.cubicTo(
      w * 0.48,
      h * 0.85 + floatOffset,
      w * 0.58,
      h * 0.35 - floatOffset,
      w * 0.76,
      h * 0.55 - floatOffset,
    );
    canvas.drawPath(ribbonPath, pathPaint);

    // 3. Stethoscope / Medical Cross Motif (Doctor care)
    final doctorBadgeCenter = Offset(w * 0.32, h * 0.45 + floatOffset);
    final discPaint = Paint()
      ..color = AppColors.navyLight
      ..style = PaintingStyle.fill;
    canvas.drawCircle(doctorBadgeCenter, 24, discPaint);

    final discBorder = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(doctorBadgeCenter, 24, discBorder);

    // Medical cross icon inside the disc
    final crossPaint = Paint()
      ..color = AppColors.secondaryLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    // Vertical bar
    canvas.drawLine(
      Offset(doctorBadgeCenter.dx, doctorBadgeCenter.dy - 10),
      Offset(doctorBadgeCenter.dx, doctorBadgeCenter.dy + 10),
      crossPaint,
    );
    // Horizontal bar
    canvas.drawLine(
      Offset(doctorBadgeCenter.dx - 10, doctorBadgeCenter.dy),
      Offset(doctorBadgeCenter.dx + 10, doctorBadgeCenter.dy),
      crossPaint,
    );

    // Stethoscope loop swoosh
    final stethoPaint = Paint()
      ..color = AppColors.primaryLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final stethoPath = Path();
    stethoPath.addArc(
      Rect.fromCircle(center: doctorBadgeCenter, radius: 17),
      math.pi * 0.4,
      math.pi * 1.1,
    );
    canvas.drawPath(stethoPath, stethoPaint);

    // 4. Restrained Blood-Drop Motif (Voluntary Blood Support)
    final bloodCenter = Offset(w * 0.74, h * 0.52 - floatOffset);

    // Small dark disc backing for high contrast
    final bloodBacking = Paint()
      ..color = AppColors.navyLight
      ..style = PaintingStyle.fill;
    canvas.drawCircle(bloodCenter, 20, bloodBacking);

    final bloodBorder = Paint()
      ..color = AppColors.bloodRed.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(bloodCenter, 20, bloodBorder);

    // Stylized teardrop / blood-drop path
    final dropPaint = Paint()
      ..color = AppColors.bloodRed
      ..style = PaintingStyle.fill;

    final dropPath = Path();
    dropPath.moveTo(bloodCenter.dx, bloodCenter.dy - 10);
    dropPath.cubicTo(
      bloodCenter.dx + 8,
      bloodCenter.dy - 1,
      bloodCenter.dx + 8,
      bloodCenter.dy + 8,
      bloodCenter.dx,
      bloodCenter.dy + 8,
    );
    dropPath.cubicTo(
      bloodCenter.dx - 8,
      bloodCenter.dy + 8,
      bloodCenter.dx - 8,
      bloodCenter.dy - 1,
      bloodCenter.dx,
      bloodCenter.dy - 10,
    );
    canvas.drawPath(dropPath, dropPaint);

    // Tiny highlight reflection on blood drop
    final dropHighlight = Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(bloodCenter.dx - 2.5, bloodCenter.dy + 2),
      1.8,
      dropHighlight,
    );

    // 5. Connecting node dots along the subtle path
    final nodeDot = Paint()
      ..color = AppColors.secondary
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(w * 0.52, h * 0.58 + (floatOffset * 0.5)),
      3.0,
      nodeDot,
    );
  }

  @override
  bool shouldRepaint(covariant _HeroVectorPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

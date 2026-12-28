import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Paints diagonal hatched stripes used for unproven/missed days and empty chart bars.
class HatchedPainter extends CustomPainter {
  const HatchedPainter({
    this.stripeColor = AppColors.hatch,
    this.backgroundColor = Colors.transparent,
    this.strokeWidth = 2.0,
    this.gap = 7.0,
  });

  final Color stripeColor;
  final Color backgroundColor;
  final double strokeWidth;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    if (backgroundColor != Colors.transparent) {
      final bgPaint = Paint()..color = backgroundColor;
      canvas.drawRect(Offset.zero & size, bgPaint);
    }

    final paint = Paint()
      ..color = stripeColor
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.save();
    canvas.clipRect(Offset.zero & size);

    final total = size.width + size.height;
    for (double x = -size.height; x < total; x += gap) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant HatchedPainter oldDelegate) =>
      oldDelegate.stripeColor != stripeColor ||
      oldDelegate.backgroundColor != backgroundColor ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.gap != gap;
}

class HatchedBox extends StatelessWidget {
  const HatchedBox({
    super.key,
    required this.child,
    this.borderRadius = 12,
    this.stripeColor = AppColors.hatch,
    this.backgroundColor = const Color(0xFFF6F6F6),
    this.gap = 7.0,
    this.strokeWidth = 2.0,
  });

  final Widget child;
  final double borderRadius;
  final Color stripeColor;
  final Color backgroundColor;
  final double gap;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: CustomPaint(
        painter: HatchedPainter(
          stripeColor: stripeColor,
          backgroundColor: backgroundColor,
          gap: gap,
          strokeWidth: strokeWidth,
        ),
        child: child,
      ),
    );
  }
}

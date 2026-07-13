import 'package:flutter/material.dart';
import '../theme/fortune_trail_theme.dart';

class TrailPainter extends CustomPainter {
  final List<Offset> points;

  TrailPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final paint = Paint()
      ..color = FortuneTrailTheme.savannaGold.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    if (points.length == 2) {
      path.lineTo(points.last.dx, points.last.dy);
    } else {
      for (var i = 0; i < points.length - 1; i++) {
        final prev = i == 0 ? points[i] : points[i - 1];
        final current = points[i];
        final next = points[i + 1];
        final afterNext = i + 2 < points.length ? points[i + 2] : next;

        final controlPoint1 = Offset(
          current.dx + (next.dx - prev.dx) / 6,
          current.dy + (next.dy - prev.dy) / 6,
        );
        final controlPoint2 = Offset(
          next.dx - (afterNext.dx - current.dx) / 6,
          next.dy - (afterNext.dy - current.dy) / 6,
        );
        path.cubicTo(
          controlPoint1.dx,
          controlPoint1.dy,
          controlPoint2.dx,
          controlPoint2.dy,
          next.dx,
          next.dy,
        );
      }
    }

    const dashWidth = 12.0;
    const dashSpace = 10.0;

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        final segment = metric.extractPath(distance, next);
        canvas.drawPath(segment, paint);
        distance = next + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant TrailPainter oldDelegate) =>
      oldDelegate.points != points;
}

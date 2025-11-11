import 'dart:math';
import 'package:flutter/material.dart';

class SpeedometerPainter extends CustomPainter {
  final double speed;
  final double maxSpeed = 200.0;

  SpeedometerPainter(this.speed);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 20;

    // Draw outer ring
    _drawOuterRing(canvas, center, radius);

    // Draw speed marks
    _drawSpeedMarks(canvas, center, radius);

    // Draw speed arc
    _drawSpeedArc(canvas, center, radius);

    // Draw center circle
    _drawCenterCircle(canvas, center);
  }

  void _drawOuterRing(Canvas canvas, Offset center, double radius) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha:0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(center, radius, paint);
  }

  void _drawSpeedMarks(Canvas canvas, Offset center, double radius) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha:0.5)
      ..strokeWidth = 2;

    for (int i = 0; i <= 20; i++) {
      final angle = (i * 18.0 - 90) * pi / 180; // -90 to start from top
      final isMainMark = i % 5 == 0;

      final startRadius = radius - (isMainMark ? 15 : 8);
      final endRadius = radius - 2;

      final start = Offset(
        center.dx + cos(angle) * startRadius,
        center.dy + sin(angle) * startRadius,
      );

      final end = Offset(
        center.dx + cos(angle) * endRadius,
        center.dy + sin(angle) * endRadius,
      );

      paint.strokeWidth = isMainMark ? 3 : 1;
      paint.color = isMainMark ? Colors.white : Colors.white.withValues(alpha:0.3);

      canvas.drawLine(start, end, paint);
    }
  }

  void _drawSpeedArc(Canvas canvas, Offset center, double radius) {
    final rect = Rect.fromCircle(center: center, radius: radius - 10);
    final sweepAngle = (speed / maxSpeed) * 2 * pi;

    // Background arc
    final backgroundPaint = Paint()
      ..color = Colors.grey.withValues(alpha:0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -pi / 2, 2 * pi, false, backgroundPaint);

    // Speed arc with gradient effect
    final speedPaint = Paint()
      ..shader = _createSpeedGradient(center, radius)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -pi / 2, sweepAngle, false, speedPaint);
  }

  Shader _createSpeedGradient(Offset center, double radius) {
    return SweepGradient(
      center: Alignment.center,
      startAngle: -pi / 2,
      endAngle: 3 * pi / 2,
      colors: [
        Colors.green,
        Colors.yellow,
        Colors.orange,
        Colors.red,
      ],
      stops: const [0.0, 0.25, 0.5, 1.0],
    ).createShader(Rect.fromCircle(center: center, radius: radius));
  }

  void _drawCenterCircle(Canvas canvas, Offset center) {
    final paint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, 50, paint);

    final borderPaint = Paint()
      ..color = Colors.white.withValues(alpha:0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(center, 50, borderPaint);
  }

  @override
  bool shouldRepaint(SpeedometerPainter oldDelegate) {
    return oldDelegate.speed != speed;
  }
}
import 'dart:math';

import 'package:chronos/shared/model/SpeedData.dart';
import 'package:chronos/shared/state/Lane.dart';
import 'package:flutter/material.dart';

/// A compact speed gauge widget that displays current, max, and average speeds for a lane
class SpeedGauge extends StatefulWidget {
  final Lane lane;
  final double currentSpeed;
  final double maxSpeed;
  final double avgSpeed;

  const SpeedGauge({
    super.key,
    required this.lane,
    required this.currentSpeed,
    required this.maxSpeed,
    required this.avgSpeed,
  });

  @override
  State<SpeedGauge> createState() => _SpeedGaugeState();
}

class _SpeedGaugeState extends State<SpeedGauge>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.0, end: widget.currentSpeed).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    _animationController.forward();
  }

  @override
  void didUpdateWidget(SpeedGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentSpeed != widget.currentSpeed) {
      _animation =
          Tween<double>(
            begin: _animation.value,
            end: widget.currentSpeed,
          ).animate(
            CurvedAnimation(
              parent: _animationController,
              curve: Curves.easeOutCubic,
            ),
          );
      _animationController.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenSize = MediaQuery.of(context).size;
    final isTablet = screenSize.width > 600;
    final isDesktop = screenSize.width > 1200;

    // Responsive sizing
    double maxWidth;
    double maxHeight;
    double borderRadius;

    if (isDesktop) {
      maxWidth = 280;
      maxHeight = 160;
      borderRadius = 20;
    } else if (isTablet) {
      maxWidth = 240;
      maxHeight = 140;
      borderRadius = 18;
    } else {
      maxWidth = 200;
      maxHeight = 120;
      borderRadius = 16;
    }

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: maxWidth,
        maxHeight: maxHeight,
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.surface,
              theme.colorScheme.surfaceContainer.withValues(alpha: 0.8),
            ],
          ),
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(isDesktop ? 12 : (isTablet ? 11 : 10)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(theme, isDesktop, isTablet),
              SizedBox(height: isDesktop ? 8 : (isTablet ? 7 : 6)),
              Expanded(
                child: _buildGauge(theme, isDesktop, isTablet),
              ),
              SizedBox(height: isDesktop ? 8 : (isTablet ? 7 : 6)),
              _buildStats(theme, isDesktop, isTablet),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, bool isDesktop, bool isTablet) {
    final Color currentSpeedColor = SpeedData.getSpeedColor(
      widget.currentSpeed,
    );

    final double fontSize = isDesktop ? 12 : (isTablet ? 11 : 10);
    final double iconSize = isDesktop ? 11 : (isTablet ? 10 : 9);
    final double borderRadius = isDesktop ? 12 : (isTablet ? 11 : 10);
    final double badgeRadius = isDesktop ? 8 : (isTablet ? 7 : 6);

    return Row(
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 8 : (isTablet ? 7 : 6),
            vertical: isDesktop ? 4 : (isTablet ? 3.5 : 3),
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: Text(
            widget.lane.displayName,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w600,
              fontSize: fontSize,
              height: 1.0,
            ),
          ),
        ),
        const Spacer(),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 6 : (isTablet ? 5 : 4),
            vertical: isDesktop ? 3 : (isTablet ? 2.5 : 2),
          ),
          decoration: BoxDecoration(
            color: currentSpeedColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(badgeRadius),
            border: Border.all(
              color: currentSpeedColor.withValues(alpha: 0.3),
              width: 0.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                SpeedData.getSpeedIcon(widget.currentSpeed),
                size: iconSize,
                color: currentSpeedColor,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGauge(ThemeData theme, bool isDesktop, bool isTablet) {
    final Color speedColor = SpeedData.getSpeedColor(widget.currentSpeed);
    final double speedFontSize = isDesktop ? 32 : (isTablet ? 28 : 24);
    final double unitFontSize = isDesktop ? 12 : (isTablet ? 11 : 9);
    final double topSpacing = isDesktop ? 12 : (isTablet ? 10 : 8);

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Stack(
          children: [
            CustomPaint(
              painter: CompactGaugePainter(
                value: _animation.value,
                maxValue: 400,
                avgValue: widget.avgSpeed,
                theme: theme,
                isDesktop: isDesktop,
                isTablet: isTablet,
              ),
              child: const SizedBox(width: double.infinity, height: double.infinity),
            ),
            Positioned.fill(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: topSpacing),
                  ShaderMask(
                    shaderCallback: (bounds) => LinearGradient(
                      colors: [speedColor, speedColor.withValues(alpha: 0.8)],
                    ).createShader(bounds),
                    child: Text(
                      _animation.value.toStringAsFixed(0),
                      style: TextStyle(
                        fontSize: speedFontSize,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    'km/h',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                      fontSize: unitFontSize,
                      height: 1.0,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStats(ThemeData theme, bool isDesktop, bool isTablet) {
    final double padding = isDesktop ? 8 : (isTablet ? 7 : 6);
    final double verticalPadding = isDesktop ? 6 : (isTablet ? 5 : 4);
    final double borderRadius = isDesktop ? 10 : (isTablet ? 9 : 8);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: padding,
        vertical: verticalPadding,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatItem(
            'MAX',
            widget.maxSpeed.toStringAsFixed(0),
            Icons.keyboard_double_arrow_up_rounded,
            const Color(0xFFFF3B30),
            theme,
            isDesktop,
            isTablet,
          ),
          Container(
            width: 1,
            height: isDesktop ? 20 : (isTablet ? 18 : 16),
            color: theme.colorScheme.outline.withValues(alpha: 0.3),
          ),
          _buildStatItem(
            'AVG',
            widget.avgSpeed.toStringAsFixed(0),
            Icons.trending_up_rounded,
            const Color(0xFF007AFF),
            theme,
            isDesktop,
            isTablet,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
      String label,
      String value,
      IconData icon,
      Color color,
      ThemeData theme,
      bool isDesktop,
      bool isTablet,
      ) {
    final double iconSize = isDesktop ? 12 : (isTablet ? 11 : 9);
    final double labelFontSize = isDesktop ? 10 : (isTablet ? 9 : 8);
    final double valueFontSize = isDesktop ? 13 : (isTablet ? 12 : 10);
    final double spacing = isDesktop ? 2 : (isTablet ? 1.5 : 1);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: iconSize,
              color: color,
            ),
            const SizedBox(width: 2),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
                fontSize: labelFontSize,
                height: 1.0,
              ),
            ),
          ],
        ),
        SizedBox(height: spacing),
        Text(
          value,
          style: theme.textTheme.labelMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
            fontSize: valueFontSize,
            height: 1.0,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
}

class CompactGaugePainter extends CustomPainter {
  final double value;
  final double maxValue;
  final double avgValue;
  final ThemeData theme;
  final bool isDesktop;
  final bool isTablet;

  CompactGaugePainter({
    required this.value,
    required this.maxValue,
    required this.avgValue,
    required this.theme,
    this.isDesktop = false,
    this.isTablet = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerOffset = isDesktop ? 12 : (isTablet ? 10 : 8);
    final center = Offset(
      size.width / 2,
      size.height / 2 + centerOffset,
    );
    final radiusReduction = isDesktop ? 16 : (isTablet ? 14 : 12);
    final radius = min(size.width, size.height) / 2 - radiusReduction;

    _drawBackground(canvas, center, radius);
    _drawSpeedArc(canvas, center, radius);
    _drawAverageIndicator(canvas, center, radius);
  }

  void _drawBackground(Canvas canvas, Offset center, double radius) {
    final strokeWidth = isDesktop ? 7.0 : (isTablet ? 6.0 : 5.0);

    // Background arc
    final backgroundPaint = Paint()
      ..color = theme.colorScheme.outline.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi * 0.75,
      pi * 1.5,
      false,
      backgroundPaint,
    );

    // Speed marks
    for (int i = 0; i <= 8; i++) {
      final angle = -pi * 0.75 + (i / 8) * pi * 1.5;
      final isMainMark = i % 2 == 0;

      final markStrokeWidth = isMainMark
          ? (isDesktop ? 3.0 : (isTablet ? 2.5 : 2.0))
          : (isDesktop ? 1.5 : (isTablet ? 1.2 : 1.0));

      final markPaint = Paint()
        ..color = theme.colorScheme.outline.withValues(
          alpha: isMainMark ? 0.4 : 0.2,
        )
        ..strokeWidth = markStrokeWidth
        ..strokeCap = StrokeCap.round;

      final markLength = isMainMark
          ? (isDesktop ? 8.0 : (isTablet ? 7.0 : 6.0))
          : (isDesktop ? 4.5 : (isTablet ? 3.5 : 3.0));

      final startPoint = Offset(
        center.dx + cos(angle) * (radius - markLength),
        center.dy + sin(angle) * (radius - markLength),
      );
      final endPoint = Offset(
        center.dx + cos(angle) * radius,
        center.dy + sin(angle) * radius,
      );

      canvas.drawLine(startPoint, endPoint, markPaint);
    }
  }

  void _drawSpeedArc(Canvas canvas, Offset center, double radius) {
    final sweepAngle = (value / maxValue) * pi * 1.5;
    final strokeWidth = isDesktop ? 7.0 : (isTablet ? 6.0 : 5.0);

    // Gradient paint for speed arc
    final rect = Rect.fromCircle(center: center, radius: radius);
    final gradient = SweepGradient(
      startAngle: -pi * 0.75,
      endAngle: -pi * 0.75 + sweepAngle,
      colors: [
        const Color(0xFF30D158),
        const Color(0xFFFFD60A),
        const Color(0xFFFF9F0A),
        const Color(0xFFFF3B30),
      ],
      stops: const [0.0, 0.4, 0.7, 1.0],
    );

    final speedPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -pi * 0.75, sweepAngle, false, speedPaint);
  }

  void _drawAverageIndicator(Canvas canvas, Offset center, double radius) {
    final avgAngle = -pi * 0.75 + (avgValue / maxValue) * pi * 1.5;
    final strokeWidth = isDesktop ? 3.0 : (isTablet ? 2.5 : 2.0);
    final lineLength = isDesktop ? 14 : (isTablet ? 12 : 10);
    final dotRadius = isDesktop ? 2.5 : (isTablet ? 2.0 : 1.5);
    final lineExtension = isDesktop ? 5 : (isTablet ? 4 : 3);

    // Average indicator line
    final avgPaint = Paint()
      ..color = const Color(0xFF007AFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final avgStart = Offset(
      center.dx + cos(avgAngle) * (radius - lineLength),
      center.dy + sin(avgAngle) * (radius - lineLength),
    );
    final avgEnd = Offset(
      center.dx + cos(avgAngle) * (radius + lineExtension),
      center.dy + sin(avgAngle) * (radius + lineExtension),
    );

    canvas.drawLine(avgStart, avgEnd, avgPaint);

    // Average indicator dot
    final dotPaint = Paint()
      ..color = const Color(0xFF007AFF)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(avgEnd, dotRadius, dotPaint);
  }

  @override
  bool shouldRepaint(CompactGaugePainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.maxValue != maxValue ||
        oldDelegate.avgValue != avgValue ||
        oldDelegate.isDesktop != isDesktop ||
        oldDelegate.isTablet != isTablet;
  }
}
import 'dart:math';

import 'package:chronos/shared/model/SpeedData.dart';
import 'package:chronos/shared/state/Lane.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// A modern, racing-inspired speed chart widget with enhanced visuals for high-speed racing (up to 450 km/h)
class SpeedChart extends StatefulWidget {
  final String title;
  final List<SpeedData> data;
  final DateTime? timeRange;
  final bool showLegend;
  final bool enableInteraction;
  final double maxSpeed;

  const SpeedChart({
    super.key,
    required this.title,
    required this.data,
    this.timeRange,
    this.showLegend = true,
    this.enableInteraction = true,
    this.maxSpeed = 450.0, // Default to 450 km/h for racing
  });

  @override
  State<SpeedChart> createState() => _SpeedChartState();
}

class _SpeedChartState extends State<SpeedChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  int? _selectedLaneIndex;
  int _touchedIndex = -1;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    _animationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.surface,
            theme.colorScheme.surfaceContainer.withValues(alpha: 0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(theme),
            const SizedBox(height: 20),
            if (widget.showLegend) ...[
              _buildLegend(theme),
              const SizedBox(height: 16),
            ],
            Expanded(child: _buildChart(theme)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                theme.colorScheme.primary.withValues(alpha: 0.1),
                theme.colorScheme.secondary.withValues(alpha: 0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.primary.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Icon(
            Icons.trending_up_rounded,
            color: theme.colorScheme.primary,
            size: 24,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    widget.title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLegend(ThemeData theme) {
    final laneData = _getProcessedData();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Text(
            'Lanes:',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 12),
          ...laneData.entries.map((entry) {
            final isSelected = _selectedLaneIndex == entry.key.index;
            final color = entry.key.color;
            final maxLaneSpeed = entry.value.isNotEmpty
                ? entry.value.map((spot) => spot.y).reduce(max)
                : 0.0;

            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedLaneIndex = isSelected ? null : entry.key.index;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? color.withValues(alpha: 0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected ? color : color.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        entry.key.displayName,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isSelected
                              ? color
                              : theme.colorScheme.onSurfaceVariant,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '(${maxLaneSpeed.toStringAsFixed(0)})',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: SpeedData.getSpeedColor(maxLaneSpeed),
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildChart(ThemeData theme) {
    // Calculate optimal grid intervals based on max speed
    final horizontalInterval = _calculateOptimalInterval(widget.maxSpeed);

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return LineChart(
          LineChartData(
            gridData: FlGridData(
              show: true,
              drawVerticalLine: true,
              drawHorizontalLine: true,
              horizontalInterval: horizontalInterval,
              verticalInterval: 10,
              getDrawingHorizontalLine: (value) {
                // Highlight major speed thresholds
                final isThreshold = _isSpeedThreshold(value);
                return FlLine(
                  color: isThreshold
                      ? theme.colorScheme.outline.withValues(alpha: 0.3)
                      : theme.colorScheme.outline.withValues(alpha: 0.1),
                  strokeWidth: isThreshold ? 1.5 : 1,
                  dashArray: isThreshold ? [6, 6] : [4, 4],
                );
              },
              getDrawingVerticalLine: (value) {
                return FlLine(
                  color: theme.colorScheme.outline.withValues(alpha: 0.1),
                  strokeWidth: 1,
                  dashArray: [4, 4],
                );
              },
            ),
            titlesData: FlTitlesData(
              show: true,
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 32,
                  interval: 10,
                  getTitlesWidget: (value, meta) {
                    if (value.toInt() % 10 == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          '${value.toInt()}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontSize: 10,
                          ),
                        ),
                      );
                    }
                    return const SizedBox();
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: horizontalInterval,
                  reservedSize: 50, // Increased for larger numbers
                  getTitlesWidget: (value, meta) {
                    final color = SpeedData.getSpeedColor(value);
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Text(
                        '${value.toInt()}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: _isSpeedThreshold(value)
                              ? color
                              : theme.colorScheme.onSurfaceVariant,
                          fontSize: 10,
                          fontWeight: _isSpeedThreshold(value)
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    );
                  },
                ),
              ),
            ),
            borderData: FlBorderData(
              show: true,
              border: Border(
                left: BorderSide(
                  color: theme.colorScheme.outline.withValues(alpha: 0.2),
                  width: 1,
                ),
                bottom: BorderSide(
                  color: theme.colorScheme.outline.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
            ),
            minX: 0,
            maxX: 50,
            minY: 0,
            maxY: widget.maxSpeed,
            // Dynamic max Y based on widget.maxSpeed
            lineBarsData: _getAnimatedLineBarsData(),
            lineTouchData: widget.enableInteraction
                ? LineTouchData(
                    enabled: true,
                    touchTooltipData: LineTouchTooltipData(
                      tooltipRoundedRadius: 8,
                      tooltipPadding: const EdgeInsets.all(8),
                      tooltipBorder: BorderSide(
                        color: theme.colorScheme.outline.withValues(alpha: 0.2),
                        width: 1,
                      ),
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((spot) {
                          final lane = _getLaneFromBarIndex(spot.barIndex);
                          final speedCategory = SpeedData.getSpeedLabel(spot.y);
                          return LineTooltipItem(
                            '${lane?.displayName ?? "Unknown"}\n${spot.y.toStringAsFixed(1)} km/h\n($speedCategory)',
                            TextStyle(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          );
                        }).toList();
                      },
                    ),
                    touchCallback: (event, response) {
                      setState(() {
                        _touchedIndex =
                            response?.lineBarSpots?.first.barIndex ?? -1;
                      });
                    },
                  )
                : LineTouchData(enabled: false),
          ),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      },
    );
  }

  Map<Lane, List<FlSpot>> _getProcessedData() {
    final Map<Lane, List<FlSpot>> laneData = {};

    final filteredData = widget.timeRange != null
        ? widget.data
              .where((d) => d.createdAt.isAfter(widget.timeRange!))
              .toList()
        : widget.data;

    filteredData.sort((a, b) => a.createdAt.compareTo(b.createdAt));

    for (var lane in Lane.values) {
      final laneSpeedData = filteredData.where((d) => d.lane == lane).toList();

      final trimmedData = laneSpeedData.length <= 50
          ? laneSpeedData
          : laneSpeedData.sublist(laneSpeedData.length - 50);

      final spots = <FlSpot>[];
      for (int i = 0; i < trimmedData.length; i++) {
        spots.add(FlSpot(i.toDouble(), trimmedData[i].speed));
      }

      if (spots.isNotEmpty) {
        laneData[lane] = spots;
      }
    }

    return laneData;
  }

  List<LineChartBarData> _getAnimatedLineBarsData() {
    final laneData = _getProcessedData();

    return laneData.entries.map((entry) {
      final isSelected =
          _selectedLaneIndex == null || _selectedLaneIndex == entry.key.index;
      final isTouched = _touchedIndex == entry.key.index;
      final color = entry.key.color;

      // Animate the spots
      final animatedSpots = entry.value.map((spot) {
        return FlSpot(spot.x, spot.y * _animation.value);
      }).toList();

      return LineChartBarData(
        isCurved: true,
        curveSmoothness: 0.3,
        color: isSelected ? color : color.withValues(alpha: 0.3),
        barWidth: isTouched ? 4 : (isSelected ? 3 : 2),
        isStrokeCapRound: true,
        dotData: FlDotData(
          show: isTouched,
          getDotPainter: (spot, percent, barData, index) {
            return FlDotCirclePainter(radius: 4, color: color, strokeWidth: 2);
          },
        ),
        belowBarData: BarAreaData(
          show: isSelected && _selectedLaneIndex != null,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: 0.3),
              color.withValues(alpha: 0.05),
            ],
          ),
        ),
        spots: animatedSpots,
      );
    }).toList();
  }

  // Helper methods for enhanced speed categorization
  double _calculateOptimalInterval(double maxSpeed) {
    if (maxSpeed <= 150) return 25;
    if (maxSpeed <= 300) return 50;
    return 75; // For speeds up to 450
  }

  /// Check if the speed value is a threshold for racing speeds
  bool _isSpeedThreshold(double value) {
    const thresholds = [100, 200, 300, 400]; // Racing speed thresholds
    return thresholds.contains(value.toInt());
  }

  Lane? _getLaneFromBarIndex(int barIndex) {
    final lanes = Lane.values;
    return barIndex < lanes.length ? lanes[barIndex] : null;
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
}

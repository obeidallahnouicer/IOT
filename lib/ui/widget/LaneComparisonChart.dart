import 'dart:math';

import 'package:chronos/shared/model/LaneStats.dart';
import 'package:chronos/shared/state/Lane.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// A modern, racing-inspired lane comparison chart widget with enhanced visuals and increased height
class LaneComparisonChart extends StatefulWidget {
  final List<LaneStats> laneStats;
  final String title;
  final bool showLegend;
  final bool enableAnimation;
  final double maxSpeed;
  final double? height; // New parameter for custom height

  const LaneComparisonChart({
    super.key,
    required this.laneStats,
    this.title = 'Lane',
    this.showLegend = true,
    this.enableAnimation = true,
    this.maxSpeed = 450.0,
    this.height, // Optional custom height
  });

  @override
  State<LaneComparisonChart> createState() => _LaneComparisonChartState();
}

class _LaneComparisonChartState extends State<LaneComparisonChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  int _touchedIndex = -1;

  @override
  void initState() {
    super.initState();
    if (widget.enableAnimation) {
      _animationController = AnimationController(
        duration: const Duration(milliseconds: 1200),
        vsync: this,
      );
      _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Curves.easeOutCubic,
        ),
      );
      _animationController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (widget.laneStats.isEmpty) {
      return _buildEmptyState(theme);
    }

    return Container(
      // Significantly increased height for better chart visibility
      height: widget.height ?? _calculateOptimalHeight(),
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
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(theme),
            const SizedBox(height: 20),
            if (widget.showLegend) ...[
              _buildLegend(theme),
              const SizedBox(height: 20),
            ],
            Expanded(child: _buildChart(theme)),
          ],
        ),
      ),
    );
  }

  // Calculate optimal height with significantly more space for better visibility
  double _calculateOptimalHeight() {
    // Increased base height from 400 to 600 for much better chart visibility
    final baseHeight = 600.0;
    final extraHeightPerLane = widget.laneStats.length > 2 ? 50.0 : 0.0;
    final legendHeight = widget.showLegend ? 80.0 : 0.0;

    return baseHeight + extraHeightPerLane + legendHeight;
  }

  Widget _buildHeader(ThemeData theme) {
    final stats = _calculateOverallStats();

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                theme.colorScheme.primary.withValues(alpha: 0.1),
                theme.colorScheme.secondary.withValues(alpha: 0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: theme.colorScheme.primary.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Icon(
            Icons.bar_chart_rounded,
            color: theme.colorScheme.primary,
            size: 28,
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
        _buildQuickStats(stats, theme),
      ],
    );
  }

  Widget _buildQuickStats(Map<String, dynamic> stats, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.emoji_events_rounded,
                size: 18,
                color: const Color(0xFFFFD700),
              ),
              const SizedBox(width: 6),
              Text(
                'BEST LANE',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            stats['bestLane'],
            style: theme.textTheme.titleMedium?.copyWith(
              color: const Color(0xFFFFD700),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegend(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 20,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 12),
          Text(
            'Metrics:',
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 20),
          _buildLegendItem('Max', const Color(0xFFFF3B30), theme),
          const SizedBox(width: 20),
          _buildLegendItem('Avg', const Color(0xFF007AFF), theme),
          const SizedBox(width: 20),
          _buildLegendItem('Min', const Color(0xFF30D158), theme),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color, ThemeData theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildChart(ThemeData theme) {
    return widget.enableAnimation
        ? AnimatedBuilder(
      animation: _animation,
      builder: (context, child) => _buildBarChart(theme),
    )
        : _buildBarChart(theme);
  }

  Widget _buildBarChart(ThemeData theme) {
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: _getMaxSpeed(),
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            tooltipRoundedRadius: 12,
            tooltipPadding: const EdgeInsets.all(16),
            tooltipBorder: BorderSide(
              color: theme.colorScheme.outline.withValues(alpha: 0.2),
              width: 1,
            ),
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              if (groupIndex >= widget.laneStats.length) return null;

              final stats = widget.laneStats[groupIndex];
              final metrics = ['Max', 'Avg', 'Min'];
              final values = [stats.maxSpeed, stats.avgSpeed, stats.minSpeed];
              final colors = [
                const Color(0xFFFF3B30),
                const Color(0xFF007AFF),
                const Color(0xFF30D158),
              ];

              return BarTooltipItem(
                '${stats.lane.displayName}\n',
                TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
                children: [
                  TextSpan(
                    text:
                    '${metrics[rodIndex]}: ${values[rodIndex].toStringAsFixed(1)} km/h\n',
                    style: TextStyle(
                      color: colors[rodIndex],
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  TextSpan(
                    text: '${stats.recordCount} records',
                    style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w400,
                      fontSize: 13,
                    ),
                  ),
                ],
              );
            },
          ),
          touchCallback: (event, response) {
            setState(() {
              _touchedIndex = response?.spot?.touchedBarGroupIndex ?? -1;
            });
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
              reservedSize: 50, // Increased space for better visibility
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= widget.laneStats.length) {
                  return const SizedBox();
                }

                final stats = widget.laneStats[value.toInt()];
                final isHighlighted = _touchedIndex == value.toInt();

                return Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isHighlighted
                              ? theme.colorScheme.primary.withValues(alpha: 0.1)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isHighlighted
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outline.withValues(
                              alpha: 0.3,
                            ),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          stats.lane.displayName,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: isHighlighted
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                            fontWeight: isHighlighted
                                ? FontWeight.w600
                                : FontWeight.w500,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 70, // Increased space for speed labels
              interval: _calculateInterval(),
              getTitlesWidget: (value, meta) {
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Text(
                    '${value.toInt()}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.right,
                  ),
                );
              },
            ),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: _calculateInterval(),
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: theme.colorScheme.outline.withValues(alpha: 0.15),
              strokeWidth: 1.5,
              dashArray: [6, 6],
            );
          },
        ),
        borderData: FlBorderData(
          show: true,
          border: Border(
            left: BorderSide(
              color: theme.colorScheme.outline.withValues(alpha: 0.3),
              width: 1.5,
            ),
            bottom: BorderSide(
              color: theme.colorScheme.outline.withValues(alpha: 0.3),
              width: 1.5,
            ),
          ),
        ),
        barGroups: _getAnimatedBarGroups(),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Container(
      height: widget.height ?? _calculateOptimalHeight(),
      padding: const EdgeInsets.all(40),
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
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainer,
              shape: BoxShape.circle,
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.2),
                width: 2,
              ),
            ),
            child: Icon(
              Icons.bar_chart_rounded,
              size: 48,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'No Lane Performance Data',
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Lane comparison data and performance metrics will appear here once speed readings are available from your racing sessions.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  double _getMaxSpeed() {
    if (widget.laneStats.isEmpty) return widget.maxSpeed;
    final maxInData = widget.laneStats.map((e) => e.maxSpeed).reduce(max);
    return min(
      maxInData * 1.15,
      widget.maxSpeed,
    );
  }

  double _calculateInterval() {
    final maxSpeed = _getMaxSpeed();
    if (maxSpeed <= 150) return 25;
    if (maxSpeed <= 300) return 50;
    return 75;
  }

  List<BarChartGroupData> _getAnimatedBarGroups() {
    return widget.laneStats.asMap().entries.map((entry) {
      final index = entry.key;
      final stats = entry.value;
      final isHighlighted = _touchedIndex == index;
      final animationValue = widget.enableAnimation ? _animation.value : 1.0;

      return BarChartGroupData(
        x: index,
        barRods: [
          // Max Speed
          BarChartRodData(
            toY: stats.maxSpeed * animationValue,
            color: const Color(0xFFFF3B30),
            width: isHighlighted ? 16 : 14, // Increased bar width
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(6),
              topRight: Radius.circular(6),
            ),
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                const Color(0xFFFF3B30).withValues(alpha: 0.8),
                const Color(0xFFFF3B30),
              ],
            ),
          ),
          // Average Speed
          BarChartRodData(
            toY: stats.avgSpeed * animationValue,
            color: const Color(0xFF007AFF),
            width: isHighlighted ? 16 : 14, // Increased bar width
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(6),
              topRight: Radius.circular(6),
            ),
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                const Color(0xFF007AFF).withValues(alpha: 0.8),
                const Color(0xFF007AFF),
              ],
            ),
          ),
          // Minimum Speed
          BarChartRodData(
            toY: stats.minSpeed * animationValue,
            color: const Color(0xFF30D158),
            width: isHighlighted ? 16 : 14, // Increased bar width
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(6),
              topRight: Radius.circular(6),
            ),
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                const Color(0xFF30D158).withValues(alpha: 0.8),
                const Color(0xFF30D158),
              ],
            ),
          ),
        ],
        barsSpace: 6, // Increased space between bars for better visibility
      );
    }).toList();
  }

  Map<String, dynamic> _calculateOverallStats() {
    if (widget.laneStats.isEmpty) {
      return {'totalRecords': 0, 'bestLane': 'None'};
    }

    final totalRecords = widget.laneStats
        .map((e) => e.recordCount)
        .reduce((a, b) => a + b);

    final bestLane = widget.laneStats
        .reduce((a, b) => a.maxSpeed > b.maxSpeed ? a : b)
        .lane
        .displayName;

    return {'totalRecords': totalRecords, 'bestLane': bestLane};
  }

  @override
  void dispose() {
    if (widget.enableAnimation) {
      _animationController.dispose();
    }
    super.dispose();
  }
}
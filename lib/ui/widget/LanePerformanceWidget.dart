import 'package:chronos/shared/model/LaneStats.dart';
import 'package:chronos/shared/model/SpeedData.dart';
import 'package:chronos/ui/widget/SpeedGauge.dart';
import 'package:flutter/material.dart';

/// A responsive widget that displays lane performance gauges
/// Adapts layout based on screen size and number of lanes
class LanePerformanceWidget extends StatelessWidget {
  final List<LaneStats> laneStats;
  final String title;
  final EdgeInsets? padding;
  final double breakpoint;
  final VoidCallback? onLaneTap;
  final bool showHeader;
  final CrossAxisAlignment headerAlignment;

  const LanePerformanceWidget({
    super.key,
    required this.laneStats,
    this.title = 'Lane Performance',
    this.padding,
    this.breakpoint = 300,
    this.onLaneTap,
    this.showHeader = true,
    this.headerAlignment = CrossAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    if (laneStats.isEmpty) return const SizedBox();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isLargeScreen = constraints.maxWidth >= breakpoint;
        final isTablet =
            constraints.maxWidth >= 150 && constraints.maxWidth < breakpoint;

        return Container(
          padding: padding ?? const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: headerAlignment,
            children: [
              if (showHeader) _buildHeader(context),
              _buildGaugeLayout(context, isLargeScreen, isTablet),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                theme.colorScheme.primary.withValues(alpha: 0.1),
                theme.colorScheme.primary.withValues(alpha: 0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: theme.colorScheme.primary.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.analytics_outlined,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGaugeLayout(
    BuildContext context,
    bool isLargeScreen,
    bool isTablet,
  ) {
    if (isLargeScreen) {
      return _buildGridLayout(context);
    } else if (isTablet) {
      return _buildWrapLayout(context);
    } else {
      return _buildHorizontalScrollLayout(context);
    }
  }

  Widget _buildGridLayout(BuildContext context) {
    final crossAxisCount = laneStats.length <= 2
        ? laneStats.length
        : laneStats.length <= 4
        ? 2
        : 3;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 0.85,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: laneStats.length,
      itemBuilder: (context, index) {
        return _buildGaugeCard(context, laneStats[index], index);
      },
    );
  }

  Widget _buildWrapLayout(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: laneStats.asMap().entries.map((entry) {
        return SizedBox(
          width: 280,
          height: 320,
          child: _buildGaugeCard(context, entry.value, entry.key),
        );
      }).toList(),
    );
  }

  Widget _buildHorizontalScrollLayout(BuildContext context) {
    return SizedBox(
      height: 320,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        itemCount: laneStats.length,
        itemBuilder: (context, index) {
          return Container(
            width: 280,
            margin: EdgeInsets.only(
              right: index < laneStats.length - 1 ? 16 : 0,
            ),
            child: _buildGaugeCard(context, laneStats[index], index),
          );
        },
      ),
    );
  }

  Widget _buildGaugeCard(BuildContext context, LaneStats laneData, int index) {
    final theme = Theme.of(context);
    final currentSpeed = laneData.recentData.isNotEmpty
        ? laneData.recentData.first.speed
        : 0.0;
    final currentColor = SpeedData.getSpeedColor(currentSpeed);

    final isActive = currentSpeed > 0;
    final cardColor = isActive
        ? theme.colorScheme.surface
        : theme.colorScheme.surface.withValues(alpha: 0.5);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive
              ? theme.colorScheme.primary.withValues(alpha: 0.2)
              : theme.colorScheme.outline.withValues(alpha: 0.1),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
          if (isActive && currentSpeed > 150)
            BoxShadow(
              color: currentColor.withValues(alpha: 0.2),
              blurRadius: 20,
              offset: const Offset(0, 0),
            ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onLaneTap,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: SpeedGauge(
              lane: laneData.lane,
              currentSpeed: currentSpeed,
              maxSpeed: laneData.maxSpeed,
              avgSpeed: laneData.avgSpeed,
            ),
          ),
        ),
      ),
    );
  }

}

// Extension to provide usage examples and helper methods
extension LanePerformanceHelper on LanePerformanceWidget {
  /// Factory constructor for common use cases
  static LanePerformanceWidget dashboard({
    required List<LaneStats> laneStats,
    VoidCallback? onLaneTap,
  }) {
    return LanePerformanceWidget(
      laneStats: laneStats,
      title: 'Lane Performance Dashboard',
      showHeader: true,
      headerAlignment: CrossAxisAlignment.center,
      onLaneTap: onLaneTap,
    );
  }

  /// Factory constructor for compact view
  static LanePerformanceWidget compact({
    required List<LaneStats> laneStats,
    VoidCallback? onLaneTap,
  }) {
    return LanePerformanceWidget(
      laneStats: laneStats,
      title: 'Lanes',
      showHeader: true,
      padding: const EdgeInsets.all(12),
      breakpoint: 600,
      onLaneTap: onLaneTap,
    );
  }
}

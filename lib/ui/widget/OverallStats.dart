import 'package:chronos/shared/model/StatData.dart';
import 'package:flutter/material.dart';

/// A responsive statistics widget that displays multiple stat cards
/// Adapts layout based on screen size - horizontal on large screens, vertical/mixed on small screens
class OverallstatsWidget extends StatelessWidget {
  final List<StatData> stats;
  final EdgeInsets? padding;
  final double breakpoint;
  final VoidCallback? onStatTap;

  const OverallstatsWidget({
    super.key,
    required this.stats,
    this.padding,
    this.breakpoint = 600.0,
    this.onStatTap,
  });

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) return const SizedBox();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmallScreen = constraints.maxWidth < breakpoint;

        return Container(
          padding: padding ?? const EdgeInsets.all(16),
          child: isSmallScreen
              ? _buildVerticalLayout()
              : _buildHorizontalLayout(),
        );
      },
    );
  }

  Widget _buildHorizontalLayout() {
    return Row(
      children: stats.asMap().entries.map((entry) {
        final index = entry.key;
        final stat = entry.value;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              left: index > 0 ? 6 : 0,
              right: index < stats.length - 1 ? 6 : 0,
            ),
            child: _buildStatsCard(stat),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildVerticalLayout() {
    if (stats.length == 1) {
      return _buildStatsCard(stats.first, isVertical: true);
    }

    if (stats.length == 2) {
      return Row(
        children: [
          Expanded(child: _buildStatsCard(stats[0])),
          const SizedBox(width: 12),
          Expanded(child: _buildStatsCard(stats[1])),
        ],
      );
    }

    return Column(
      children: [
        _buildStatsCard(stats.first, isVertical: true),
        const SizedBox(height: 12),
        ...List.generate((stats.length - 1) ~/ 2, (index) {
          final firstIndex = 1 + (index * 2);
          final secondIndex = firstIndex + 1;

          return Padding(
            padding: EdgeInsets.only(top: index > 0 ? 12 : 0),
            child: Row(
              children: [
                Expanded(child: _buildStatsCard(stats[firstIndex])),
                const SizedBox(width: 12),
                if (secondIndex < stats.length)
                  Expanded(child: _buildStatsCard(stats[secondIndex]))
                else
                  const Expanded(child: SizedBox()),
              ],
            ),
          );
        }),
        if ((stats.length - 1) % 2 != 0) ...[
          const SizedBox(height: 12),
          _buildStatsCard(stats.last, isVertical: true),
        ],
      ],
    );
  }

  Widget _buildStatsCard(StatData stat, {bool isVertical = false}) {
    return Container(
      constraints: BoxConstraints(
        minHeight: isVertical ? 150 : 170,
      ),
      decoration: BoxDecoration(
        gradient: stat.gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onStatTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              // Important: let content determine size
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        stat.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(stat.icon, color: Colors.white, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        stat.value,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          height: 1.0,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    if (stat.unit.isNotEmpty) ...[
                      const SizedBox(width: 4),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 1),
                        child: Text(
                          stat.unit,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                            height: 1.0,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (stat.subtitle.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    stat.subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      height: 1.1,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

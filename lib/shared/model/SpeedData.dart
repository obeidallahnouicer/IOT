import 'package:chronos/shared/state/Lane.dart';
import 'package:flutter/material.dart';

/// SpeedData class represents a single speed record.
/// It includes the speed value, the lane it was recorded in,
/// and the timestamp of when it was recorded.
class SpeedData {
  final int id;
  final String sensorName;
  final double speed;
  final Lane lane;
  final DateTime createdAt;

  SpeedData({
    required this.id,
    required this.sensorName,
    required this.speed,
    required this.lane,
    required this.createdAt,
  });

  /// Returns a color based on the speed value.
  static Color getSpeedColor(double speed) {
    if (speed < 25) return const Color(0xFF006400); // Dark Green
    if (speed < 50) return const Color(0xFF228B22); // Forest Green
    if (speed < 75) return const Color(0xFF2E8B57); // Sea Green
    if (speed < 100) return const Color(0xFF008080); // Teal
    if (speed < 125) return const Color(0xFF4169E1); // Royal Blue
    if (speed < 150) return const Color(0xFFFFFF00); // Yellow
    if (speed < 175) return const Color(0xFFFFA500); // Orange
    if (speed < 200) return const Color(0xFFFF4500); // OrangeRed
    if (speed < 225) return const Color(0xFFFF0000); // Red
    if (speed < 250) return const Color(0xFF8B0000); // Dark Red
    if (speed < 275) return const Color(0xFF800080); // Purple
    if (speed < 300) return const Color(0xFF4B0082); // Indigo
    if (speed < 325) return const Color(0xFF8A2BE2); // Blue Violet
    if (speed < 350) return const Color(0xFF9400D3); // Dark Violet
    return const Color(0xFF2E0854); // Deep Purple (Very fast)
  }

  /// Converts the SpeedData instance to a JSON map.
  static SpeedData fromJson(Map<String, dynamic> json) {
    return SpeedData(
      id: json['id'] as int,
      sensorName: json['sensor_name'] as String,
      speed: (json['speed'] as num).toDouble(),
      lane: LaneExtension.fromInt(json['lane']),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Returns an icon based on the speed value.
  static IconData getSpeedIcon(double speed) {
    if (speed < 50) return Icons.speed_rounded;
    if (speed < 100) return Icons.trending_up_rounded;
    if (speed < 150) return Icons.local_fire_department_rounded;
    if (speed < 200) return Icons.flash_on_rounded;
    return Icons.warning_rounded;
  }

  /// Returns a label based on the speed value.
  static String getSpeedLabel(double speed) {
    if (speed >= 350) return 'EXTREME';
    if (speed >= 300) return 'VERY HIGH';
    if (speed >= 250) return 'HIGH';
    if (speed >= 150) return 'FAST';
    if (speed >= 100) return 'MODERATE';
    return 'LOW';
  }

  @override
  String toString() {
    return 'SpeedData(id: $id, sensorName: $sensorName, speed: $speed, lane: ${lane.displayName}, createdAt: $createdAt)';
  }
}

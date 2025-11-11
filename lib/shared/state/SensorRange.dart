import 'package:flutter/material.dart';

/// Enum for different sensor selection modes
enum SensorRange {
  all,
  specific
}

/// Extension on [SensorRange] to provide functionality and labels
extension SensorRangeExtension on SensorRange {
  /// Human-readable label for each sensor range
  String get label {
    switch (this) {
      case SensorRange.all:
        return 'All Sensors';
      case SensorRange.specific:
        return 'Specific Sensor';
    }
  }

  /// Icon for each sensor range mode
  IconData get icon {
    switch (this) {
      case SensorRange.all:
        return Icons.sensors;
      case SensorRange.specific:
        return Icons.sensor_occupied;
    }
  }

  /// Convert string value back to SensorRange enum
  static SensorRange fromString(String value) {
    switch (value.trim()) {
      case 'All Sensors':
        return SensorRange.all;
      case 'Specific Sensor':
        return SensorRange.specific;
      default:
      // Try to match against sensor names for specific sensors
        return SensorRange.specific;
    }
  }
}
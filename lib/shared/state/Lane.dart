import 'package:flutter/material.dart';

/// Lane enum represents the two lanes in the speed data system.
enum Lane { Left, Right }

extension LaneExtension on Lane {
  String get displayName {
    switch (this) {
      case Lane.Left:
        return 'Left';
      case Lane.Right:
        return 'Right';
    }
  }

  int get index {
    switch (this) {
      case Lane.Left:
        return 0;
      case Lane.Right:
        return 1;
    }
  }

  Color get color {
    switch (this) {
      case Lane.Left:
        return Colors.blue;
      case Lane.Right:
        return Colors.green;
    }
  }

  static Lane fromInt(int index) {
    switch (index) {
      case 0:
        return Lane.Left;
      case 1:
        return Lane.Right;
      default:
        throw ArgumentError('Invalid lane index: $index');
    }
  }
}

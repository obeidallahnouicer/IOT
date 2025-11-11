import 'package:flutter/material.dart';

/// Predefined gradient styles for common use cases
class StatsGradients {
  static const Gradient red = LinearGradient(
    colors: [Color(0xFFFF6B6B), Color(0xFFFF8E8E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient blue = LinearGradient(
    colors: [Color(0xFF4ECDC4), Color(0xFF44A08D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient purple = LinearGradient(
    colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient orange = LinearGradient(
    colors: [Color(0xFFFF9A56), Color(0xFFFFAD56)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient green = LinearGradient(
    colors: [Color(0xFF00C9FF), Color(0xFF92FE9D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient pink = LinearGradient(
    colors: [Color(0xFFFC466B), Color(0xFF3F5EFB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

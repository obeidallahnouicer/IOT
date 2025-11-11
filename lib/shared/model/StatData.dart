import 'package:flutter/material.dart';

/// Represents a single statistic with title, value, icon, gradient, and optional unit and subtitle
/// Used in the dashboard to display overall stats and lane performance
class StatData {
  final String title;
  final String value;
  final String unit;
  final IconData icon;
  final Gradient gradient;
  final String subtitle;

  const StatData({
    required this.title,
    required this.value,
    required this.icon,
    required this.gradient,
    this.unit = '',
    this.subtitle = '',
  });
}

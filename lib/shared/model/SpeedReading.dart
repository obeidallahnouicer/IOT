import 'package:geolocator/geolocator.dart';

enum SpeedSource { gps, sensor }

class SpeedReading {
  final DateTime timestamp;
  final double speedMps;
  final double speedKph;
  final double? latitude;
  final double? longitude;
  final SpeedSource source;
  final double? accMagnitude;

  SpeedReading({
    required this.timestamp,
    required this.speedMps,
    required this.speedKph,
    this.latitude,
    this.longitude,
    required this.source,
    this.accMagnitude,
  });
}

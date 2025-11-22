class Incident {
  final String id;
  final DateTime timestamp;
  final double speedMps;
  final double? latitude;
  final double? longitude;
  final double accMagnitude;
  final double accDelta;

  Incident({
    required this.id,
    required this.timestamp,
    required this.speedMps,
    this.latitude,
    this.longitude,
    required this.accMagnitude,
    required this.accDelta,
  });
}

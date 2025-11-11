import 'package:chronos/shared/state/Lane.dart';

class SpeedStats {
  final double maxSpeed;
  final double avgSpeed;
  final double minSpeed;
  final int totalRecords;
  final Lane? fastestLane;
  final int numberOfSensors;

  SpeedStats({
    required this.maxSpeed,
    required this.avgSpeed,
    required this.minSpeed,
    required this.totalRecords,
    this.fastestLane,
    required this.numberOfSensors,
  });
}

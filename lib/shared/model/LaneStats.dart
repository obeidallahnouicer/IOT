import 'package:chronos/shared/model/SpeedData.dart';
import 'package:chronos/shared/state/Lane.dart';

/// Represents statistics for a specific lane
class LaneStats {
  final Lane lane;
  final double maxSpeed;
  final double avgSpeed;
  final double minSpeed;
  final int recordCount;
  final List<SpeedData> recentData;

  LaneStats({
    required this.lane,
    required this.maxSpeed,
    required this.avgSpeed,
    required this.minSpeed,
    required this.recordCount,
    required this.recentData,
  });
}

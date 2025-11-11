import 'package:chronos/core/service/SpeedDataService.dart';
import 'package:chronos/shared/model/SpeedData.dart';
import 'package:chronos/shared/state/Lane.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late SpeedDataService service;

  setUp(() {
    service = SpeedDataService();
    service.pause();
    service.dispose();
  });

  tearDown(() {
    service.dispose();
  });

  test('getOverallStats returns zero stats when no data', () {
    final stats = service.getOverallStats();
    expect(stats.maxSpeed, 0);
    expect(stats.minSpeed, 0);
    expect(stats.avgSpeed, 0);
    expect(stats.totalRecords, 0);
    expect(stats.fastestLane, isNull);
  });

  test('getOverallStats calculates stats correctly', () {
    final now = DateTime.now();
    service.allSpeedData.clear();
    service.allSpeedData.add(
      SpeedData(
        id: 1,
        sensorName: "Test Sensor",
        speed: 100,
        lane: Lane.Left,
        createdAt: now,
      ),
    );

    final stats = service.getOverallStats();
    expect(stats.maxSpeed, 100);
    expect(stats.minSpeed, 100);
    expect(stats.avgSpeed, 100);
    expect(stats.totalRecords, 1);
    expect(stats.fastestLane, Lane.Left);

    service.allSpeedData.add(
      SpeedData(
        id: 2,
        sensorName: "Test Sensor",
        speed: 350,
        lane: Lane.Right,
        createdAt: now,
      ),
    );

    final updatedStats = service.getOverallStats();
    expect(updatedStats.maxSpeed, 350);
    expect(updatedStats.minSpeed, 100);
    expect(updatedStats.avgSpeed, 225);
    expect(updatedStats.totalRecords, 2);
    expect(updatedStats.fastestLane, Lane.Right);
  });

  test('getLaneStats returns correct stats per lane', () {
    final now = DateTime.now();
    service
      ..allSpeedData.clear()
      ..allSpeedData.addAll([
        SpeedData(
          id: 1,
          sensorName: "Test Sensor",
          speed: 100,
          lane: Lane.Left,
          createdAt: now,
        ),
        SpeedData(
          id: 2,
          sensorName: "Test Sensor",
          speed: 200,
          lane: Lane.Left,
          createdAt: now,
        ),
      ]);

    final laneStats = service.getLaneStats();
    final leftStats = laneStats.firstWhere((s) => s.lane == Lane.Left);
    expect(leftStats.maxSpeed, 200);
    expect(leftStats.minSpeed, 100);
    expect(leftStats.avgSpeed, 150);
    expect(leftStats.recordCount, 2);

    final rightStats = laneStats.firstWhere((s) => s.lane == Lane.Right);
    expect(rightStats.recordCount, 0);
  });

  test('getRecentDataByLane returns sorted limited data', () {
    final now = DateTime.now();
    service
      ..allSpeedData.clear()
      ..allSpeedData.addAll([
        SpeedData(
          id: 1,
          sensorName: "Test Sensor",
          speed: 100,
          lane: Lane.Right,
          createdAt: now.subtract(const Duration(seconds: 3)),
        ),
        SpeedData(
          id: 2,
          sensorName: "Test Sensor",
          speed: 200,
          lane: Lane.Right,
          createdAt: now.subtract(const Duration(seconds: 2)),
        ),
        SpeedData(
          id: 3,
          sensorName: "Test Sensor",
          speed: 150,
          lane: Lane.Right,
          createdAt: now,
        ),
      ]);

    final recent = service.getRecentDataByLane(Lane.Right, limit: 2);
    expect(recent.length, 2);
    expect(recent[0].speed, 150); // most recent
    expect(recent[1].speed, 200);
  });
}

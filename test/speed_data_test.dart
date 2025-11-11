import 'package:chronos/shared/model/SpeedData.dart';
import 'package:chronos/shared/state/Lane.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SpeedData', () {
    late DateTime testDateTime;
    late SpeedData testSpeedData;

    setUp(() {
      testDateTime = DateTime(2025, 7, 9, 14, 17, 23);
      testSpeedData = SpeedData(
        id: 1,
        sensorName: 'Test Sensor',
        speed: 100.5,
        lane: Lane.Left,
        createdAt: testDateTime,
      );
    });

    group('Constructor', () {
      test('should create SpeedData with all required parameters', () {
        expect(testSpeedData.id, equals(1));
        expect(testSpeedData.sensorName, equals('Test Sensor'));
        expect(testSpeedData.speed, equals(100.5));
        expect(testSpeedData.lane, equals(Lane.Left));
        expect(testSpeedData.createdAt, equals(testDateTime));
      });

      test('should handle different lane values', () {
        final rightLaneData = SpeedData(
          id: 2,
          sensorName: 'Another Sensor',
          speed: 75.0,
          lane: Lane.Right,
          createdAt: testDateTime,
        );
        expect(rightLaneData.lane, equals(Lane.Right));
      });

      test('should handle edge case speeds', () {
        final zeroSpeedData = SpeedData(
          id: 3,
          sensorName: 'Sensor Zero',
          speed: 0.0,
          lane: Lane.Left,
          createdAt: testDateTime,
        );
        expect(zeroSpeedData.speed, equals(0.0));

        final highSpeedData = SpeedData(
          id: 4,
          sensorName: 'Sensor A',
          speed: 999.9,
          lane: Lane.Right,
          createdAt: testDateTime,
        );
        expect(highSpeedData.speed, equals(999.9));
      });
    });

    group('getSpeedIcon', () {
      test('should return speed_rounded icon for speeds under 50 km/h', () {
        expect(SpeedData.getSpeedIcon(0), equals(Icons.speed_rounded));
        expect(SpeedData.getSpeedIcon(25), equals(Icons.speed_rounded));
        expect(SpeedData.getSpeedIcon(49.9), equals(Icons.speed_rounded));
      });

      test('should return trending_up_rounded icon for speeds 50-99 km/h', () {
        expect(SpeedData.getSpeedIcon(50), equals(Icons.trending_up_rounded));
        expect(SpeedData.getSpeedIcon(75), equals(Icons.trending_up_rounded));
        expect(SpeedData.getSpeedIcon(99.9), equals(Icons.trending_up_rounded));
      });

      test(
        'should return local_fire_department_rounded icon for speeds 100-149 km/h',
        () {
          expect(
            SpeedData.getSpeedIcon(100),
            equals(Icons.local_fire_department_rounded),
          );
          expect(
            SpeedData.getSpeedIcon(125),
            equals(Icons.local_fire_department_rounded),
          );
          expect(
            SpeedData.getSpeedIcon(149.9),
            equals(Icons.local_fire_department_rounded),
          );
        },
      );

      test('should return flash_on_rounded icon for speeds 150-199 km/h', () {
        expect(SpeedData.getSpeedIcon(150), equals(Icons.flash_on_rounded));
        expect(SpeedData.getSpeedIcon(175), equals(Icons.flash_on_rounded));
        expect(SpeedData.getSpeedIcon(199.9), equals(Icons.flash_on_rounded));
      });

      test('should return warning_rounded icon for speeds 200+ km/h', () {
        expect(SpeedData.getSpeedIcon(200), equals(Icons.warning_rounded));
        expect(SpeedData.getSpeedIcon(300), equals(Icons.warning_rounded));
        expect(SpeedData.getSpeedIcon(500), equals(Icons.warning_rounded));
      });

      test('should handle negative speeds gracefully', () {
        expect(SpeedData.getSpeedIcon(-10), equals(Icons.speed_rounded));
      });
    });

    group('getSpeedLabel', () {
      test('should return LOW for speeds under 100 km/h', () {
        expect(SpeedData.getSpeedLabel(0), equals('LOW'));
        expect(SpeedData.getSpeedLabel(50), equals('LOW'));
        expect(SpeedData.getSpeedLabel(99.9), equals('LOW'));
      });

      test('should return MODERATE for speeds 100-149 km/h', () {
        expect(SpeedData.getSpeedLabel(100), equals('MODERATE'));
        expect(SpeedData.getSpeedLabel(125), equals('MODERATE'));
        expect(SpeedData.getSpeedLabel(149.9), equals('MODERATE'));
      });

      test('should return FAST for speeds 150-249 km/h', () {
        expect(SpeedData.getSpeedLabel(150), equals('FAST'));
        expect(SpeedData.getSpeedLabel(200), equals('FAST'));
        expect(SpeedData.getSpeedLabel(249.9), equals('FAST'));
      });

      test('should return HIGH for speeds 250-299 km/h', () {
        expect(SpeedData.getSpeedLabel(250), equals('HIGH'));
        expect(SpeedData.getSpeedLabel(275), equals('HIGH'));
        expect(SpeedData.getSpeedLabel(299.9), equals('HIGH'));
      });

      test('should return VERY HIGH for speeds 300-349 km/h', () {
        expect(SpeedData.getSpeedLabel(300), equals('VERY HIGH'));
        expect(SpeedData.getSpeedLabel(325), equals('VERY HIGH'));
        expect(SpeedData.getSpeedLabel(349.9), equals('VERY HIGH'));
      });

      test('should return EXTREME for speeds 350+ km/h', () {
        expect(SpeedData.getSpeedLabel(350), equals('EXTREME'));
        expect(SpeedData.getSpeedLabel(400), equals('EXTREME'));
        expect(SpeedData.getSpeedLabel(1000), equals('EXTREME'));
      });

      test('should handle negative speeds gracefully', () {
        expect(SpeedData.getSpeedLabel(-10), equals('LOW'));
      });

      test('should handle boundary values correctly', () {
        expect(SpeedData.getSpeedLabel(99.9), equals('LOW'));
        expect(SpeedData.getSpeedLabel(100.0), equals('MODERATE'));
        expect(SpeedData.getSpeedLabel(149.9), equals('MODERATE'));
        expect(SpeedData.getSpeedLabel(150.0), equals('FAST'));
        expect(SpeedData.getSpeedLabel(249.9), equals('FAST'));
        expect(SpeedData.getSpeedLabel(250.0), equals('HIGH'));
        expect(SpeedData.getSpeedLabel(299.9), equals('HIGH'));
        expect(SpeedData.getSpeedLabel(300.0), equals('VERY HIGH'));
        expect(SpeedData.getSpeedLabel(349.9), equals('VERY HIGH'));
        expect(SpeedData.getSpeedLabel(350.0), equals('EXTREME'));
      });
    });

    group('toString', () {
      test('should return formatted string representation', () {
        final expected =
            'SpeedData(id: 1, speed: 100.5, lane: Lane.Left, createdAt: ${testDateTime.toString()})';
        expect(testSpeedData.toString(), equals(expected));
      });

      test('should handle different values correctly', () {
        final speedData = SpeedData(
          id: 42,
          sensorName: 'Another Sensor',
          speed: 250.75,
          lane: Lane.Right,
          createdAt: DateTime(2025, 12, 31, 23, 59, 59),
        );

        final expected =
            'SpeedData(id: 42,sensor_name: Another Sensor, speed: 250.75, lane: Lane.Right, createdAt: 2025-12-31 23:59:59.000)';
        expect(speedData.toString(), equals(expected));
      });
    });

    group('Edge Cases and Integration', () {
      test('should handle extreme values consistently', () {
        expect(
          SpeedData.getSpeedColor(999.99),
          equals(const Color(0xFFFFFFFF)),
        );
        expect(SpeedData.getSpeedIcon(999.99), equals(Icons.warning_rounded));
        expect(SpeedData.getSpeedLabel(999.99), equals('EXTREME'));
      });

      test('should handle zero speed consistently', () {
        expect(SpeedData.getSpeedColor(0.0), equals(const Color(0xFF00FF00)));
        expect(SpeedData.getSpeedIcon(0.0), equals(Icons.speed_rounded));
        expect(SpeedData.getSpeedLabel(0.0), equals('LOW'));
      });

      test('should handle decimal precision correctly', () {
        expect(
          SpeedData.getSpeedColor(49.999),
          equals(const Color(0xFF7FFF00)),
        );
        expect(
          SpeedData.getSpeedColor(50.001),
          equals(const Color(0xFFFFFF00)),
        );
      });
    });

    group('from JSON', () {
      test('should create SpeedData from JSON', () {
        final json = {
          'id': 1,
          'sensor_name': 'Test Sensor',
          'speed': 100.5,
          'lane': 0, // Left lane
          'created_at': '2025-07-09T14:17:23Z',
        };

        final speedData = SpeedData.fromJson(json);
        expect(speedData.id, equals(1));
        expect(speedData.sensorName, equals('Test Sensor'));
        expect(speedData.speed, equals(100.5));
        expect(speedData.lane, equals(Lane.Left));
        expect(
          speedData.createdAt,
          equals(DateTime.parse('2025-07-09T14:17:23Z')),
        );
      });
    });
  });
}

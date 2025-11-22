import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../shared/model/SpeedReading.dart';
import '../../shared/model/Incident.dart';
import '../../shared/model/SpeedData.dart';
import '../../shared/model/SpeedStats.dart';
import '../../shared/model/LaneStats.dart';
import '../../shared/state/Lane.dart';

/// LocalSensorService
/// - Reads GPS (geolocator) and device sensors (accelerometer, gyroscope)
/// - Computes current speed (prefers GPS speed when available)
/// - Detects incidents (sudden acceleration/impact)
/// - Exposes streams for UI consumption
class SpeedDataService {
  static final SpeedDataService _instance = SpeedDataService._internal();
  factory SpeedDataService() => _instance;
  SpeedDataService._internal();

  // Streams
  final StreamController<SpeedReading> _speedController = StreamController.broadcast();
  final StreamController<Position> _positionController = StreamController.broadcast();
  final StreamController<Incident> _incidentController = StreamController.broadcast();
  final StreamController<bool> _gpsStatusController = StreamController.broadcast();
  final StreamController<bool> _sensorsStatusController = StreamController.broadcast();

  Stream<SpeedReading> get speedStream => _speedController.stream;
  Stream<Position> get positionStream => _positionController.stream;
  Stream<Incident> get incidentStream => _incidentController.stream;
  Stream<bool> get gpsStatusStream => _gpsStatusController.stream;
  Stream<bool> get sensorsStatusStream => _sensorsStatusController.stream;

  // Legacy compatibility: keep a list of SpeedData for UI and tests
  final List<SpeedData> _speedData = [];
  final StreamController<List<SpeedData>> _dataController = StreamController<List<SpeedData>>.broadcast();

  Stream<List<SpeedData>> get dataStream => _dataController.stream;

  /// Add a SpeedData record from other services (compatibility with older UI)
  void addLocalSpeedData(SpeedData s) {
    if (_speedData.isNotEmpty && _speedData.last.id == s.id) return;
    _speedData.add(s);
    if (_speedData.length > 1000) _speedData.removeAt(0);
    _dataController.add(List.unmodifiable(_speedData));
  }

  /// Basic stats computation (compat layer)
  SpeedStats getOverallStats({DateTime? since}) {
    final data = since == null ? _speedData : _speedData.where((d) => d.createdAt.isAfter(since)).toList();
    if (data.isEmpty) return SpeedStats(maxSpeed: 0, avgSpeed: 0, minSpeed: 0, totalRecords: 0, numberOfSensors: 0);
    final speeds = data.map((e) => e.speed).toList();
    final maxSpeed = speeds.reduce((a,b) => a>b?a:b);
    final minSpeed = speeds.reduce((a,b) => a<b?a:b);
    final avg = speeds.reduce((a,b) => a+b)/speeds.length;
    final fastest = data.reduce((a,b) => a.speed>b.speed?a:b);
    final sensors = data.map((e) => e.sensorName).toSet().length;
    return SpeedStats(maxSpeed: maxSpeed, avgSpeed: avg, minSpeed: minSpeed, totalRecords: data.length, fastestLane: fastest.lane, numberOfSensors: sensors);
  }

  List<LaneStats> getLaneStats({DateTime? since}) {
    final data = since == null ? _speedData : _speedData.where((d) => d.createdAt.isAfter(since)).toList();
    return Lane.values.map((lane) {
      final laneData = data.where((d) => d.lane == lane).toList();
      if (laneData.isEmpty) return LaneStats(lane: lane, maxSpeed: 0, avgSpeed: 0, minSpeed: 0, recordCount: 0, recentData: []);
      final speeds = laneData.map((e) => e.speed).toList();
      final maxS = speeds.reduce((a,b) => a>b?a:b);
      final minS = speeds.reduce((a,b) => a<b?a:b);
      final avgS = speeds.reduce((a,b) => a+b)/speeds.length;
      laneData.sort((a,b) => b.createdAt.compareTo(a.createdAt));
      return LaneStats(lane: lane, maxSpeed: maxS, avgSpeed: avgS, minSpeed: minS, recordCount: laneData.length, recentData: laneData.take(10).toList());
    }).toList();
  }

  List<String> getAllSensorNames() => _speedData.map((e)=>e.sensorName).toSet().toList();

  /// Pause/resume compatibility
  void pause() {
    // no-op for local-only service
  }

  void resume() {
    // no-op for local-only service
  }

  // Last known values
  SpeedReading? lastReading;
  Position? lastPosition;

  // Internal subscriptions
  StreamSubscription<Position>? _positionSub;
  StreamSubscription<AccelerometerEvent>? _accSub;
  StreamSubscription<GyroscopeEvent>? _gyroSub;

  // Incident log (in-memory; UI/storage layer can persist if needed)
  final List<Incident> _incidents = [];

  // Configuration
  final double impactThreshold = 18.0; // m/s^2 magnitude threshold for impact
  final int maxIncidentLog = 500;

  /// Start sensors and GPS streams
  Future<void> initialize() async {
    // Request location permission
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    final gpsAvailable = permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
    _gpsStatusController.add(gpsAvailable);

    if (gpsAvailable) {
      _positionSub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.bestForNavigation,
          distanceFilter: 0,
          timeLimit: Duration(seconds: 5),
        ),
      ).listen(_onPosition);
    }

    // Sensors
    _sensorsStatusController.add(true);

    _accSub = accelerometerEvents.listen(_onAccelerometer);
    _gyroSub = gyroscopeEvents.listen((_) {});
  }

  void _onPosition(Position p) {
    lastPosition = p;
    _positionController.add(p);

    final gpsSpeed = p.speed; // in m/s
    final speedKph = gpsSpeed * 3.6;

    final reading = SpeedReading(
      timestamp: DateTime.now(),
      speedMps: gpsSpeed,
      speedKph: speedKph,
      latitude: p.latitude,
      longitude: p.longitude,
      source: SpeedSource.gps,
    );

    lastReading = reading;
    _speedController.add(reading);
    // Also add compatibility SpeedData (speed in km/h)
    try {
      final sd = SpeedData(
        id: DateTime.now().millisecondsSinceEpoch,
        sensorName: 'Device GPS',
        lane: Lane.Left,
        speed: speedKph,
        createdAt: DateTime.now(),
      );
      addLocalSpeedData(sd);
    } catch (_) {}
  }

  double _lastAccMagnitude = 0.0;
  DateTime? _lastAccTimestamp;

  void _onAccelerometer(AccelerometerEvent e) {
    final mag = sqrt(e.x * e.x + e.y * e.y + e.z * e.z);
    final now = DateTime.now();

    // Compute delta magnitude to detect impact
    if (_lastAccTimestamp != null) {
      final dt = now.difference(_lastAccTimestamp!).inMilliseconds / 1000.0;
      if (dt > 0) {
        final delta = (mag - _lastAccMagnitude).abs() / dt; // approximate jerk

        if (mag > impactThreshold || delta > impactThreshold) {
          _registerIncident(mag, delta, now);
        }
      }
    }

    _lastAccMagnitude = mag;
    _lastAccTimestamp = now;

    // If no GPS speed available, compute an approximate speed using accelerometer integration is noisy.
    // We'll not integrate here; instead, if GPS missing, emit a reading with source=sensor and speed 0.
    if (lastReading == null || lastReading!.source == SpeedSource.sensor) {
      final reading = SpeedReading(
        timestamp: now,
        speedMps: lastReading?.speedMps ?? 0.0,
        speedKph: (lastReading?.speedMps ?? 0.0) * 3.6,
        latitude: lastPosition?.latitude,
        longitude: lastPosition?.longitude,
        source: SpeedSource.sensor,
        accMagnitude: mag,
      );

      lastReading = reading;
      _speedController.add(reading);
      // compatibility
      try {
        final sd = SpeedData(
          id: DateTime.now().millisecondsSinceEpoch,
          sensorName: 'Device Sensor',
          lane: Lane.Left,
          speed: reading.speedKph,
          createdAt: DateTime.now(),
        );
        addLocalSpeedData(sd);
      } catch (_) {}
    }
  }

  void _registerIncident(double mag, double delta, DateTime when) {
    final incident = Incident(
      id: when.millisecondsSinceEpoch.toString(),
      timestamp: when,
      speedMps: lastReading?.speedMps ?? 0.0,
      latitude: lastPosition?.latitude,
      longitude: lastPosition?.longitude,
      accMagnitude: mag,
      accDelta: delta,
    );

    _incidents.insert(0, incident);
    if (_incidents.length > maxIncidentLog) {
      _incidents.removeLast();
    }

    _incidentController.add(incident);
  }

  List<Incident> get incidents => List.unmodifiable(_incidents);

  // Compatibility getters used by tests
  List<SpeedData> get allSpeedData => _speedData;

  List<SpeedData> getRecentDataByLane(Lane lane, {int limit = 50}) {
    final laneData = _speedData.where((d) => d.lane == lane).toList();
    laneData.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return laneData.take(limit).toList();
  }

  Future<void> dispose() async {
    await _positionSub?.cancel();
    await _accSub?.cancel();
    await _gyroSub?.cancel();

    await _speedController.close();
    await _positionController.close();
    await _incidentController.close();
    await _gpsStatusController.close();
    await _sensorsStatusController.close();
  }
}

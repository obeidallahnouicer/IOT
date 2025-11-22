import 'dart:async';

import 'package:chronos/shared/model/SpeedData.dart';
import 'package:chronos/shared/state/Lane.dart';
import 'package:geolocator/geolocator.dart';

/// LocalGpsSpeedService
///
/// Listens to the device location stream and publishes smoothed speed readings
/// as `SpeedData` objects. Uses device-reported speed when available (Position.speed
/// in m/s), otherwise computes speed from successive positions.
///
/// Important: caller must call `start()` and `stop()` and handle errors/permissions.
class LocalGpsSpeedService {
  final StreamController<SpeedData> _controller = StreamController.broadcast();
  Stream<SpeedData> get speedDataStream => _controller.stream;

  StreamSubscription<Position>? _positionSub;
  Position? _lastPos;

  // Simple moving average window
  final List<double> _window = [];
  final int windowSize;

  // Sensor metadata
  final String sensorName;
  final Lane lane;

  // Minimum sensible speed (km/h) to treat as movement
  final double minSpeedKmh;

  LocalGpsSpeedService({
    this.windowSize = 5,
    this.sensorName = 'Device GPS',
  this.lane = Lane.Left,
    this.minSpeedKmh = 0.2, // small threshold to ignore jitter
  });

  /// Start listening to the location stream and publishing `SpeedData`.
  Future<void> start() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw StateError('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw StateError('Location permission denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw StateError('Location permissions are permanently denied');
    }

    // Tune LocationSettings for desired update rate and accuracy.
    final locationSettings = const LocationSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 0,
      timeLimit: null,
    );

    _positionSub = Geolocator.getPositionStream(locationSettings: locationSettings)
        .listen(_onPosition, onError: (e) {
      // Forward errors to stream as debug prints for now
      // Consumers may want to handle differently
      // ignore: avoid_print
      print('LocalGpsSpeedService position stream error: $e');
    });
  }

  void _onPosition(Position p) {
    double speedMs;

    if (p.speed != null && p.speed.isFinite && p.speed > 0) {
      // Use device-reported speed (m/s)
      speedMs = p.speed;
    } else if (_lastPos != null) {
      final dist = Geolocator.distanceBetween(
        _lastPos!.latitude,
        _lastPos!.longitude,
        p.latitude,
        p.longitude,
      );

      final dt = p.timestamp != null && _lastPos!.timestamp != null
          ? p.timestamp!.difference(_lastPos!.timestamp!).inMilliseconds / 1000.0
          : 0.0;

      if (dt <= 0) {
        // cannot compute speed
        return;
      }

      speedMs = dist / dt;
    } else {
      speedMs = 0.0;
    }

    _lastPos = p;

    // Convert m/s to km/h
    final speedKmh = (speedMs * 3.6).clamp(0.0, double.infinity);

    // Ignore very small values (GPS noise)
    final effectiveSpeed = speedKmh < minSpeedKmh ? 0.0 : speedKmh;

    // Moving average smoothing
    _window.add(effectiveSpeed);
    if (_window.length > windowSize) _window.removeAt(0);
    final smoothed = _window.reduce((a, b) => a + b) / _window.length;

    // Create SpeedData object
    final speedData = SpeedData(
      id: DateTime.now().millisecondsSinceEpoch,
      sensorName: sensorName,
      lane: lane,
      speed: smoothed,
      createdAt: DateTime.now(),
    );

    if (!_controller.isClosed) _controller.add(speedData);
  }

  Future<void> stop() async {
    await _positionSub?.cancel();
    _positionSub = null;
    _lastPos = null;
    _window.clear();
    await _controller.close();
  }
}

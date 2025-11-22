import 'dart:async';
import 'package:flutter/services.dart';

class AmbientTemperatureService {
  static const MethodChannel _channel = MethodChannel('chronos/ambient_temperature');

  /// Polls the platform for the current ambient temperature (Celsius).
  /// Returns null if not available on the platform.
  Future<double?> getCurrentTemperature() async {
    try {
      final result = await _channel.invokeMethod<dynamic>('getAmbientTemperature');
      if (result == null) return null;
      if (result is num) return result.toDouble();
      return double.tryParse(result.toString());
    } on PlatformException catch (_) {
      return null;
    }
  }

  /// Convenience stream that polls every [interval].
  Stream<double?> temperatureStream({Duration interval = const Duration(seconds: 1)}) async* {
    while (true) {
      yield await getCurrentTemperature();
      await Future.delayed(interval);
    }
  }
}

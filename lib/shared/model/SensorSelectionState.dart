import 'package:chronos/shared/state/SensorRange.dart';

class SensorSelectionState {
  SensorRange _selectedSensorRange = SensorRange.all;
  String? _selectedSpecificSensor;
  List<String> _sensorNames = [];

  // Getters
  SensorRange get selectedSensorRange => _selectedSensorRange;
  String? get selectedSpecificSensor => _selectedSpecificSensor;
  List<String> get sensorNames => _sensorNames;

  // Current selection for display
  String get currentSelection {
    if (_selectedSensorRange == SensorRange.all) {
      return SensorRange.all.label;
    } else {
      return _selectedSpecificSensor ?? SensorRange.specific.label;
    }
  }

  // Update methods
  void updateSensorRange(SensorRange range) {
    _selectedSensorRange = range;
    if (range == SensorRange.all) {
      _selectedSpecificSensor = null;
    }
  }

  void updateSpecificSensor(String sensorName) {
    _selectedSensorRange = SensorRange.specific;
    _selectedSpecificSensor = sensorName;
  }

  void updateSensorNames(List<String> names) {
    _sensorNames = names;
    // Reset specific sensor if it's no longer available
    if (_selectedSpecificSensor != null &&
        !_sensorNames.contains(_selectedSpecificSensor)) {
      _selectedSpecificSensor = null;
    }
  }
}
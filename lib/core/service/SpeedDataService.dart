import 'dart:async';
import 'dart:math';

import 'package:chronos/core/service/ApiManager.dart';
import 'package:chronos/shared/model/LaneStats.dart';
import 'package:chronos/shared/model/SpeedData.dart';
import 'package:chronos/shared/model/SpeedStats.dart';
import 'package:chronos/shared/state/ApiConnectionState.dart';
import 'package:chronos/shared/state/ApiEndpoint.dart';
import 'package:chronos/shared/state/Lane.dart';
import 'package:chronos/shared/state/ServiceState.dart';
import 'package:flutter/foundation.dart';

class SpeedDataService {
  static final SpeedDataService _instance = SpeedDataService._internal();

  factory SpeedDataService() => _instance;

  SpeedDataService._internal();

  // Core data storage
  final List<SpeedData> _speedData = [];
  final StreamController<List<SpeedData>> _dataController =
      StreamController<List<SpeedData>>.broadcast();

  // Service state management
  ServiceState _serviceState = ServiceState.uninitialized;
  ApiConnectionState _connectionState = ApiConnectionState.unknown;

  // Timers and managers
  Timer? _fetchTimer;
  Timer? _healthCheckTimer;
  Timer? _reconnectTimer;
  final ApiManager _apiManager = ApiManager();

  // Configuration constants
  static const int _maxRecords = 1000;
  static const Duration _fetchInterval = Duration(seconds: 1);
  static const Duration _healthCheckInterval = Duration(seconds: 30);
  static const Duration _reconnectInterval = Duration(seconds: 5);
  static const int _maxRetryAttempts = 3;

  // Error handling
  int _consecutiveErrors = 0;
  DateTime? _lastSuccessfulFetch;
  String? _lastError;

  // Public getters
  Stream<List<SpeedData>> get dataStream => _dataController.stream;

  List<SpeedData> get allSpeedData => List.unmodifiable(_speedData);

  ServiceState get serviceState => _serviceState;

  ApiConnectionState get connectionState => _connectionState;

  bool get isHealthy => _connectionState == ApiConnectionState.connected;

  bool get isInitialized => _serviceState != ServiceState.uninitialized;

  String? get lastError => _lastError;

  DateTime? get lastSuccessfulFetch => _lastSuccessfulFetch;

  /// Initialize the service with proper error handling and state management
  Future<void> initialize() async {
    if (_serviceState == ServiceState.disposed) {
      throw StateError('Cannot initialize a disposed service');
    }

    if (_serviceState != ServiceState.uninitialized) {
      debugPrint('SpeedDataService is already initialized');
      return;
    }

    _updateServiceState(ServiceState.initializing);
    _clearError();

    try {
      debugPrint('Initializing SpeedDataService...');

      // In debug mode, use test data
      if (kDebugMode) {
        await _initializeDebugMode();
        return;
      }

      // Production mode - check API health first
      await _checkApiHealthWithRetry();

      if (_connectionState != ApiConnectionState.connected) {
        throw Exception('Failed to establish API connection');
      }

      // Fetch initial data
      await _fetchInitialData();

      // Start services
      _startPeriodicFetching();
      _startHealthCheck();

      _updateServiceState(ServiceState.running);
      _lastSuccessfulFetch = DateTime.now();

      debugPrint(
        'SpeedDataService initialized successfully with ${_speedData.length} records',
      );
    } catch (e) {
      _handleError('Initialization failed', e);
      _updateServiceState(ServiceState.error);
      rethrow;
    }
  }

  /// Initialize debug mode with simulated data
  Future<void> _initializeDebugMode() async {
    debugPrint('Debug mode: Using simulated data');
    _updateConnectionState(ApiConnectionState.connected);

    // Generate some initial test data
    for (int i = 0; i < 10; i++) {
      _speedData.add(_generateTestSpeedData());
    }

    _dataController.add(List.from(_speedData));
    _startDebugPeriodicFetching();
    _updateServiceState(ServiceState.running);
    _lastSuccessfulFetch = DateTime.now();
  }

  /// Check API health with retry mechanism
  Future<void> _checkApiHealthWithRetry() async {
    _updateConnectionState(ApiConnectionState.reconnecting);

    for (int attempt = 1; attempt <= _maxRetryAttempts; attempt++) {
      try {
        debugPrint('Checking API health (attempt $attempt/$_maxRetryAttempts)');

        final isHealthy = await _apiManager.checkApiHealth();

        if (isHealthy) {
          _updateConnectionState(ApiConnectionState.connected);
          _consecutiveErrors = 0;
          return;
        } else {
          throw Exception('API health check failed');
        }
      } catch (e) {
        debugPrint('API health check attempt $attempt failed: $e');

        if (attempt == _maxRetryAttempts) {
          _updateConnectionState(ApiConnectionState.disconnected);
          throw Exception(
            'API is unreachable after $_maxRetryAttempts attempts',
          );
        }

        // Wait before retry
        await Future.delayed(Duration(seconds: attempt * 2));
      }
    }
  }

  /// Fetch initial data from API
  Future<void> _fetchInitialData() async {
    try {
      final initialData = await _apiManager.fetchSpeedDataList(
        ApiEndpoint.record,
      );

      _speedData.clear();
      _speedData.addAll(initialData);
      _maintainDataLimit();

      _dataController.add(List.from(_speedData));
    } catch (e) {
      throw Exception('Failed to fetch initial data: $e');
    }
  }

  /// Start periodic data fetching for production
  void _startPeriodicFetching() {
    _fetchTimer?.cancel();
    _fetchTimer = Timer.periodic(
      _fetchInterval,
      (_) => _fetchSpeedDataWithRetry(),
    );
    debugPrint(
      'Started periodic fetching every ${_fetchInterval.inSeconds} seconds',
    );
  }

  /// Start periodic data fetching for debug mode
  void _startDebugPeriodicFetching() {
    if (!kDebugMode) {
      throw StateError('Debug fetching is only available in debug mode');
    }

    _fetchTimer?.cancel();
    _fetchTimer = Timer.periodic(_fetchInterval, (_) {
      final newData = _generateTestSpeedData();
      _speedData.add(newData);
      _maintainDataLimit();
      _dataController.add(List.from(_speedData));
    });
    debugPrint('Started debug periodic fetching');
  }

  /// Start periodic health checks
  void _startHealthCheck() {
    if (kDebugMode) return; // Skip health checks in debug mode

    _healthCheckTimer?.cancel();
    _healthCheckTimer = Timer.periodic(
      _healthCheckInterval,
      (_) => _performHealthCheck(),
    );
    debugPrint(
      'Started periodic health checks every ${_healthCheckInterval.inSeconds} seconds',
    );
  }

  /// Perform health check
  Future<void> _performHealthCheck() async {
    if (_serviceState == ServiceState.disposed) return;

    try {
      final isHealthy = await _apiManager.checkApiHealth();

      if (isHealthy && _connectionState != ApiConnectionState.connected) {
        _updateConnectionState(ApiConnectionState.connected);
        _consecutiveErrors = 0;

        // Resume fetching if it was paused
        if (_serviceState == ServiceState.paused) {
          _updateServiceState(ServiceState.running);
          _startPeriodicFetching();
        }
      } else if (!isHealthy &&
          _connectionState == ApiConnectionState.connected) {
        _updateConnectionState(ApiConnectionState.disconnected);
        _handleConnectionLoss();
      }
    } catch (e) {
      debugPrint('Health check failed: $e');
      if (_connectionState == ApiConnectionState.connected) {
        _updateConnectionState(ApiConnectionState.disconnected);
        _handleConnectionLoss();
      }
    }
  }

  /// Handle connection loss
  void _handleConnectionLoss() {
    debugPrint(
      'Connection lost, pausing service and starting reconnection attempts',
    );
    _updateServiceState(ServiceState.paused);
    _stopPeriodicFetching();
    _startReconnectionAttempts();
  }

  /// Start reconnection attempts
  void _startReconnectionAttempts() {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer.periodic(_reconnectInterval, (_) async {
      if (_serviceState == ServiceState.disposed) {
        _reconnectTimer?.cancel();
        return;
      }

      try {
        await _checkApiHealthWithRetry();

        if (_connectionState == ApiConnectionState.connected) {
          _reconnectTimer?.cancel();
          _updateServiceState(ServiceState.running);
          _startPeriodicFetching();
          debugPrint('Reconnection successful, resuming service');
        }
      } catch (e) {
        debugPrint('Reconnection attempt failed: $e');
      }
    });
  }

  /// Fetch speed data with retry logic
  Future<void> _fetchSpeedDataWithRetry() async {
    if (_serviceState != ServiceState.running) return;
    if (_connectionState != ApiConnectionState.connected) return;

    try {
      final speedData = await _apiManager.fetchLastSpeedData();

      // Check for duplicate data
      if (_speedData.isNotEmpty && _speedData.last.id == speedData.id) {
        return;
      }

      _speedData.add(speedData);
      _maintainDataLimit();
      _dataController.add(List.from(_speedData));

      _consecutiveErrors = 0;
      _lastSuccessfulFetch = DateTime.now();
      _clearError();
    } catch (e) {
      _consecutiveErrors++;
      _handleError('Fetch failed', e);

      // If too many consecutive errors, mark as disconnected
      if (_consecutiveErrors >= _maxRetryAttempts) {
        _updateConnectionState(ApiConnectionState.disconnected);
        _handleConnectionLoss();
      }
    }
  }

  /// Maintain data limit by removing old records
  void _maintainDataLimit() {
    if (_speedData.length > _maxRecords) {
      _speedData.removeRange(0, _speedData.length - _maxRecords);
    }
  }

  /// Generate test speed data (only available in debug mode)
  SpeedData _generateTestSpeedData() {
    if (!kDebugMode) {
      throw StateError('Test data generation is only available in debug mode');
    }

    final random = Random();
    final lane = Lane.values[random.nextInt(Lane.values.length)];
    final speed = 20 + random.nextDouble() * 100; // Speed between 20 and 120

    return SpeedData(
      id: DateTime.now().millisecondsSinceEpoch + random.nextInt(1000),
      sensorName: 'Test Sensor ${random.nextInt(3) + 1}',
      lane: lane,
      speed: speed,
      createdAt: DateTime.now(),
    );
  }

  /// Stop periodic fetching
  void _stopPeriodicFetching() {
    _fetchTimer?.cancel();
    _fetchTimer = null;
    debugPrint('Stopped periodic fetching');
  }

  /// Pause the service
  void pause() {
    if (_serviceState == ServiceState.running) {
      _updateServiceState(ServiceState.paused);
      _stopPeriodicFetching();
      debugPrint('SpeedDataService paused');
    }
  }

  /// Resume the service
  void resume() {
    // In debug mode, always resume
    if (kDebugMode) {
      if (_serviceState != ServiceState.running) {
        _updateServiceState(ServiceState.running);
        _startDebugPeriodicFetching();
        debugPrint('SpeedDataService resumed in debug mode');
      }
      return;
    } else {
      // In production, only resume if connected
      if (_serviceState == ServiceState.paused &&
          _connectionState == ApiConnectionState.connected) {
        _updateServiceState(ServiceState.running);
        _startPeriodicFetching();
        debugPrint('SpeedDataService resumed');
      } else if (_connectionState != ApiConnectionState.connected) {
        debugPrint('Cannot resume: API is not connected');
        _handleConnectionLoss();
      }
    }
  }

  /// Update service state and notify if needed
  void _updateServiceState(ServiceState newState) {
    if (_serviceState != newState) {
      final oldState = _serviceState;
      _serviceState = newState;
      debugPrint('Service state changed: $oldState → $newState');
    }
  }

  /// Update connection state
  void _updateConnectionState(ApiConnectionState newState) {
    if (_connectionState != newState) {
      final oldState = _connectionState;
      _connectionState = newState;
      debugPrint('Connection state changed: $oldState → $newState');
    }
  }

  /// Handle errors with proper logging
  void _handleError(String context, dynamic error) {
    _lastError = '$context: $error';
    debugPrint('❌ $_lastError');
  }

  /// Clear error state
  void _clearError() {
    _lastError = null;
  }

  /// Get overall speed statistics
  SpeedStats getOverallStats({DateTime? since}) {
    final data = _getFilteredData(since: since);

    if (data.isEmpty) {
      return SpeedStats(
        maxSpeed: 0,
        avgSpeed: 0,
        minSpeed: 0,
        totalRecords: 0,
        numberOfSensors: 0,
      );
    }

    final speeds = data.map((e) => e.speed).toList();
    final maxSpeed = speeds.reduce((a, b) => a > b ? a : b);
    final minSpeed = speeds.reduce((a, b) => a < b ? a : b);
    final avgSpeed = speeds.reduce((a, b) => a + b) / speeds.length;

    final fastestRecord = data.reduce((a, b) => a.speed > b.speed ? a : b);

    final int numberOfSensors = data.map((e) => e.sensorName).toSet().length;

    return SpeedStats(
      maxSpeed: maxSpeed,
      avgSpeed: avgSpeed,
      minSpeed: minSpeed,
      totalRecords: data.length,
      fastestLane: fastestRecord.lane,
      numberOfSensors: numberOfSensors,
    );
  }

  List<String> getAllSensorNames() {
    return _speedData.map((e) => e.sensorName).toSet().toList();
  }

  /// Get statistics for each lane
  List<LaneStats> getLaneStats({DateTime? since}) {
    final data = _getFilteredData(since: since);

    return Lane.values.map((lane) {
      final laneData = data.where((d) => d.lane == lane).toList();

      if (laneData.isEmpty) {
        return LaneStats(
          lane: lane,
          maxSpeed: 0,
          avgSpeed: 0,
          minSpeed: 0,
          recordCount: 0,
          recentData: [],
        );
      }

      final speeds = laneData.map((e) => e.speed).toList();
      final maxSpeed = speeds.reduce((a, b) => a > b ? a : b);
      final minSpeed = speeds.reduce((a, b) => a < b ? a : b);
      final avgSpeed = speeds.reduce((a, b) => a + b) / speeds.length;

      laneData.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return LaneStats(
        lane: lane,
        maxSpeed: maxSpeed,
        avgSpeed: avgSpeed,
        minSpeed: minSpeed,
        recordCount: laneData.length,
        recentData: laneData.take(10).toList(),
      );
    }).toList();
  }

  /// Filter speed data based on date
  List<SpeedData> _getFilteredData({DateTime? since}) {
    if (since == null) return _speedData;
    return _speedData.where((d) => d.createdAt.isAfter(since)).toList();
  }

  /// Get recent data by lane
  List<SpeedData> getRecentDataByLane(Lane lane, {int limit = 50}) {
    final laneData = _speedData.where((d) => d.lane == lane).toList();
    laneData.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return laneData.take(limit).toList();
  }

  /// Dispose the service and clean up resources
  void dispose() {
    if (_serviceState == ServiceState.disposed) return;

    debugPrint('Disposing SpeedDataService...');

    _updateServiceState(ServiceState.disposed);

    // Cancel all timers
    _fetchTimer?.cancel();
    _healthCheckTimer?.cancel();
    _reconnectTimer?.cancel();

    // Close streams
    _dataController.close();

    // Clear data
    _speedData.clear();

    // Reset state
    _consecutiveErrors = 0;
    _lastSuccessfulFetch = null;
    _lastError = null;
    _updateConnectionState(ApiConnectionState.unknown);

    debugPrint('SpeedDataService disposed successfully');
  }
}

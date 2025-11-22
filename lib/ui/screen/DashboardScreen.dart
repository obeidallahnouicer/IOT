import 'dart:async';

import 'package:chronos/core/service/SpeedDataService.dart';
import 'package:chronos/core/service/LocalGpsSpeedService.dart';
import 'package:chronos/core/service/AmbientTemperatureService.dart';
import 'package:chronos/core/theme/StatsGradients.dart';
import 'package:chronos/shared/model/LaneStats.dart';
import 'package:chronos/shared/model/RecentDataTable.dart';
import 'package:chronos/shared/model/SensorSelectionState.dart';
import 'package:chronos/shared/model/SpeedData.dart';
import 'package:chronos/shared/model/SpeedStats.dart';
import 'package:chronos/shared/model/StatData.dart';
import 'package:chronos/shared/state/Lane.dart';
import 'package:chronos/shared/state/SensorRange.dart';
import 'package:chronos/shared/state/TimeRange.dart';
import 'package:chronos/ui/widget/AnalyticsChartsWidget.dart';
import 'package:chronos/ui/widget/LanePerformanceWidget.dart';
import 'package:chronos/ui/widget/OverallStats.dart';
import 'package:flutter/material.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  final SpeedDataService _speedService = SpeedDataService();
  late StreamSubscription<List<SpeedData>> _dataSubscription;

  List<SpeedData> _speedData = []; // All speed data records
  SpeedStats? _overallStats; // Overall statistics
  List<LaneStats> _laneStats = []; // Statistics per lane
  TimeRange _selectedTimeFilter = TimeRange.lastHour; // Default time filter
  bool _isSimulationRunning = false; // Simulation state
  late SensorSelectionState _sensorSelectionState;

  // Device sensor services
  LocalGpsSpeedService? _gpsService;
  StreamSubscription? _gpsServiceSub;
  AmbientTemperatureService? _tempService;
  StreamSubscription<double?>? _tempSub;
  double? _currentAmbientTemp;
  bool _useDeviceSensors = false; // default off

  late AnimationController _refreshController;

  @override
  void initState() {
    super.initState();
    _refreshController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _sensorSelectionState = SensorSelectionState();

    _initializeData();
  }

  void _initializeData() {
    _dataSubscription = _speedService.dataStream.listen((data) {
      setState(() {
        _speedData = data;
        _updateStats();
      });
    });

    _startSimulation();
  }

  Future<void> _enableDeviceSensors(bool enable) async {
    if (enable) {
      // Pause API fetching
      _speedService.pause();

      // Start GPS service
  _gpsService = LocalGpsSpeedService(windowSize: 5, sensorName: 'Device GPS', lane: Lane.Left);
      try {
        await _gpsService!.start();
        _gpsServiceSub = _gpsService!.speedDataStream.listen((sd) {
          // Forward local speed data to central service
          _speedService.addLocalSpeedData(sd);
        });
      } catch (e) {
        // ignore errors for now
      }

      // Start ambient temperature polling
      _tempService = AmbientTemperatureService();
      _tempSub = _tempService!.temperatureStream(interval: const Duration(seconds: 2)).listen((t) {
        setState(() {
          _currentAmbientTemp = t;
        });
      });

      setState(() {
        _useDeviceSensors = true;
      });
    } else {
      // Stop gps and temp services
      await _gpsServiceSub?.cancel();
      _gpsServiceSub = null;
      await _gpsService?.stop();
      _gpsService = null;

      await _tempSub?.cancel();
      _tempSub = null;
      _tempService = null;
      _currentAmbientTemp = null;

      // Resume API fetching (if desired)
      _speedService.resume();

      setState(() {
        _useDeviceSensors = false;
      });
    }
  }

  void _updateStats() {
    final since = TimeRangeExtension.getFilterDate(_selectedTimeFilter);
    _overallStats = _speedService.getOverallStats(since: since);
    _laneStats = _speedService.getLaneStats(since: since);
    _sensorSelectionState.updateSensorNames(_speedService.getAllSensorNames());
  }

  Future<void> _startSimulation() async {
    if (!_isSimulationRunning) {
      await _speedService.initialize();
      setState(() {
        _isSimulationRunning = true;
      });
    }
  }

  void handlePause() {
    if (_isSimulationRunning) {
      _speedService.pause();
    } else {
      _speedService.resume();
    }
    setState(() {
      _isSimulationRunning = !_isSimulationRunning;
    });
  }

  void _refreshData() {
    _refreshController.forward().then((_) {
      _refreshController.reverse();
    });
    _updateStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverPadding(
            padding: const EdgeInsets.all(16.0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildControlPanel(),
                const SizedBox(height: 16),
                _buildOverallStats(),
                const SizedBox(height: 16),
                _buildLaneGauges(),
                const SizedBox(height: 16),
                _buildChartsSection(),
                const SizedBox(height: 16),
                _buildRecentDataTable(),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      backgroundColor: Theme.of(context).cardColor,
      flexibleSpace: FlexibleSpaceBar(
        title: const Text(
          'Race Track Speed Analytics',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Theme.of(context).primaryColor.withValues(alpha: 0.3),
                Theme.of(context).cardColor,
              ],
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: AnimatedBuilder(
            animation: _refreshController,
            builder: (context, child) {
              return Transform.rotate(
                angle: _refreshController.value * 2 * 3.14159,
                child: const Icon(Icons.refresh),
              );
            },
          ),
          onPressed: _refreshData,
        ),
        IconButton(
          icon: Icon(_isSimulationRunning ? Icons.pause : Icons.play_arrow),
          onPressed: handlePause,
        ),
      ],
    );
  }

  Widget _buildControlPanel() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.access_time, color: Colors.blue),
                const SizedBox(width: 8),
                const Text(
                  'Time Range:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButton<String>(
                    value: _selectedTimeFilter.label,
                    isExpanded: true,
                    dropdownColor: Theme.of(context).cardColor,
                    items: TimeRange.values
                        .map((TimeRange range) => range.label)
                        .toList()
                        .map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        })
                        .toList(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _selectedTimeFilter = TimeRangeExtension.fromString(
                            newValue,
                          );
                          _updateStats();
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _isSimulationRunning ? Colors.green : Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _isSimulationRunning ? 'LIVE' : 'OFFLINE',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Device sensors toggle
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        const Text('Device Sensors', style: TextStyle(fontSize: 12)),
                        const SizedBox(width: 6),
                        Switch(
                          value: _useDeviceSensors,
                          onChanged: (v) async {
                            await _enableDeviceSensors(v);
                          },
                        ),
                      ],
                    ),
                    if (_currentAmbientTemp != null)
                      Text('${_currentAmbientTemp!.toStringAsFixed(1)} °C', style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSensorSelectionRow(),
          ],
        ),
      ),
    );
  }

  Widget _buildSensorSelectionRow() {
    return Row(children: [Expanded(child: _buildSensorDropdown())]);
  }

  Widget _buildSensorDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButton<String>(
        value: _sensorSelectionState.currentSelection,
        isExpanded: true,
        underline: const SizedBox(),
        // Remove default underline
        dropdownColor: Theme.of(context).cardColor,
        items: _buildDropdownItems(),
        onChanged: _handleSensorSelectionChange,
        hint: const Text('Select sensor mode'),
      ),
    );
  }

  List<DropdownMenuItem<String>> _buildDropdownItems() {
    List<DropdownMenuItem<String>> items = [];

    // Add "All Sensors" option
    items.add(
      DropdownMenuItem<String>(
        value: SensorRange.all.label,
        child: Row(
          children: [
            Icon(SensorRange.all.icon, size: 16, color: Colors.orange),
            const SizedBox(width: 8),
            Text(SensorRange.all.label),
            const Spacer(),
            if (_sensorSelectionState.sensorNames.isNotEmpty)
              Chip(
                label: Text('${_sensorSelectionState.sensorNames.length}'),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                backgroundColor: Colors.orange.withOpacity(0.2),
              ),
          ],
        ),
      ),
    );

    // Add divider if there are specific sensors
    if (_sensorSelectionState.sensorNames.isNotEmpty) {
      items.add(
        const DropdownMenuItem<String>(
          enabled: false,
          value: null,
          child: Divider(),
        ),
      );
    }

    // Add specific sensor options
    for (String sensorName in _sensorSelectionState.sensorNames) {
      items.add(
        DropdownMenuItem<String>(
          value: sensorName,
          child: Row(
            children: [
              Icon(SensorRange.specific.icon, size: 16, color: Colors.blue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(sensorName, overflow: TextOverflow.ellipsis),
              ),
              // Optional: Add sensor status indicator
              _buildSensorStatusIndicator(sensorName),
            ],
          ),
        ),
      );
    }

    return items;
  }

  Widget _buildSensorStatusIndicator(String sensorName) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: Colors.green, shape: BoxShape.circle),
    );
  }

  void _handleSensorSelectionChange(String? newValue) {
    if (newValue == null) return;

    setState(() {
      if (newValue == SensorRange.all.label) {
        _sensorSelectionState.updateSensorRange(SensorRange.all);
      } else if (_sensorSelectionState.sensorNames.contains(newValue)) {
        _sensorSelectionState.updateSpecificSensor(newValue);
      }
      _updateStats();
    });
  }

  Widget _buildOverallStats() {
    if (_overallStats == null) return const SizedBox();

    final List<StatData> statsData = [
      StatData(
        title: 'Max Speed',
        value: _overallStats!.maxSpeed.toStringAsFixed(1),
        unit: 'km/h',
        icon: Icons.speed_rounded,
        gradient: StatsGradients.red,
        subtitle: _overallStats!.fastestLane?.displayName ?? '',
      ),
      StatData(
        title: 'Active Sensors',
        value: _overallStats!.numberOfSensors.toString(),
        unit: 'intances',
        icon: Icons.analytics_rounded,
        gradient: StatsGradients.pink,
      ),
      StatData(
        title: 'Avg Speed',
        value: _overallStats!.avgSpeed.toStringAsFixed(1),
        unit: 'km/h',
        icon: Icons.trending_up_rounded,
        gradient: StatsGradients.blue,
      ),
      StatData(
        title: 'Total Records',
        value: _overallStats!.totalRecords.toString(),
        unit: 'records',
        icon: Icons.analytics_rounded,
        gradient: StatsGradients.purple,
      ),
    ];

    return OverallstatsWidget(stats: statsData);
  }

  Widget _buildLaneGauges() {
    return LanePerformanceWidget(
      laneStats: _laneStats,
      title: 'Lane Performance',
    );
  }

  Widget _buildChartsSection() {
    return AnalyticsChartsWidget(
      speedData: getFilteredRecords(),
      laneStats: _laneStats,
      filterDate: TimeRangeExtension.getFilterDate(_selectedTimeFilter),
      title: 'Speed Analytics',
      breakpoint: 800.0,
      onRefresh: () {
        // Handle refresh action
        _refreshData();
      },
    );
  }

  Widget _buildRecentDataTable() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Speed Data',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
        RecentDataTable(data: _speedData, height: 800),
      ],
    );
  }

  /// Return filtered records based on the current sensor selection state.
  List<SpeedData> getFilteredRecords() {
    if (_sensorSelectionState.selectedSensorRange == SensorRange.all) {
      return _speedData;
    } else if (_sensorSelectionState.selectedSensorRange == SensorRange.specific &&
        _sensorSelectionState.selectedSpecificSensor != null) {
      return _speedData
          .where((data) =>
              data.sensorName == _sensorSelectionState.selectedSpecificSensor)
          .toList();
    }
    return [];
  }

  @override
  void dispose() {
    _dataSubscription.cancel();
    _refreshController.dispose();
    _speedService.dispose();
    super.dispose();
  }
}

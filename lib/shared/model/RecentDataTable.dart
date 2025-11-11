import 'package:chronos/shared/model/SpeedData.dart';
import 'package:chronos/shared/state/Lane.dart';
import 'package:chronos/shared/state/SortField.dart';
import 'package:chronos/shared/state/SortOrder.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class RecentDataTable extends StatefulWidget {
  final List<SpeedData> data;
  final double? height;

  const RecentDataTable({super.key, required this.data, this.height});

  @override
  State<RecentDataTable> createState() => _RecentDataTableState();
}

class _RecentDataTableState extends State<RecentDataTable> {
  // Filtering state
  Lane? _selectedLane;
  double _minSpeed = 0; // Min speed range slider
  double _maxSpeed = 450; // Max speed range slider
  DateTimeRange? _dateRange;
  String _searchText = '';
  Map<String, Color> sensorColors = {};

  // Sorting state
  SortField _sortField = SortField.time;
  SortOrder _sortOrder = SortOrder.descending;

  // UI state
  bool _showFilters = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initializeFilters();
    sensorColors = getSensorColors(widget.data);
  }

  // Initialize filter values based on data
  void _initializeFilters() {
    if (widget.data.isNotEmpty) {
      final speeds = widget.data.map((e) => e.speed).toList();
      _minSpeed = speeds.reduce((a, b) => a < b ? a : b);
      _maxSpeed = speeds.reduce((a, b) => a > b ? a : b);
    }
  }

  // Apply filters and sorting to the data
  List<SpeedData> get _filteredAndSortedData {
    var filtered = widget.data.where((item) {
      // Lane filter
      if (_selectedLane != null && item.lane != _selectedLane) return false;

      // Speed filter
      if (item.speed < _minSpeed || item.speed > _maxSpeed) return false;

      // Date range filter
      if (_dateRange != null) {
        final itemDate = DateTime(
          item.createdAt.year,
          item.createdAt.month,
          item.createdAt.day,
        );
        if (itemDate.isBefore(_dateRange!.start) ||
            itemDate.isAfter(_dateRange!.end)) {
          return false;
        }
      }

      // Search filter
      if (_searchText.isNotEmpty) {
        final searchLower = _searchText.toLowerCase();
        final matchesLane = item.lane.displayName.toLowerCase().contains(
          searchLower,
        );
        final matchesSpeed = item.speed.toString().contains(searchLower);
        final matchesTime = DateFormat(
          'HH:mm:ss',
        ).format(item.createdAt).contains(searchLower);
        if (!matchesLane && !matchesSpeed && !matchesTime) return false;
      }

      return true;
    }).toList();

    // Sort the filtered data
    filtered.sort((a, b) {
      int comparison = 0;
      switch (_sortField) {
        case SortField.time:
          comparison = a.createdAt.compareTo(b.createdAt);
          break;
        case SortField.lane:
          comparison = a.lane.displayName.compareTo(b.lane.displayName);
          break;
        case SortField.speed:
          comparison = a.speed.compareTo(b.speed);
          break;
        case SortField.sensorName:
          comparison = a.sensorName.compareTo(b.sensorName);
          break;
      }
      return _sortOrder == SortOrder.ascending ? comparison : -comparison;
    });

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filteredData = _filteredAndSortedData;

    // Calculate dynamic height if not provided
    final containerHeight = widget.height ?? _calculateOptimalHeight(context);

    return Container(
      height: containerHeight,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Color(0xFFF8F9FA)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(theme, filteredData.length),
          _buildSearchAndFilters(theme),
          if (_showFilters) _buildAdvancedFilters(theme),
          _buildSortingControls(theme),
          const Divider(height: 1),
          // Use Flexible instead of Expanded to prevent overflow
          Flexible(child: _buildDataView(filteredData, theme)),
        ],
      ),
    );
  }

  double _calculateOptimalHeight(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    double baseHeight = 400;

    // Add height for filters if shown
    if (_showFilters) {
      baseHeight += 120;
    }

    // Calculate based on data length but cap it
    final dataHeight = widget.data.length * 80.0;
    final maxDataHeight = screenHeight * 0.4; // 40% of screen height

    return (baseHeight + dataHeight).clamp(400, maxDataHeight);
  }

  // Return a map of colors for sensors
  Map<String, Color> getSensorColors(List<SpeedData> data) {
    final sensorNames = data.map((e) => e.sensorName).toSet().toList();
    final colors = <String, Color>{};
    final colorOptions = [
      Colors.red,
      Colors.green,
      Colors.blue,
      Colors.orange,
      Colors.purple,
      Colors.teal,
      Colors.brown,
      Colors.cyan,
      Colors.indigo,
      Colors.lime,
    ];

    for (var i = 0; i < sensorNames.length; i++) {
      colors[sensorNames[i]] = colorOptions[i % colorOptions.length];
    }

    return colors;
  }

  Widget _buildHeader(ThemeData theme, int filteredCount) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade600, Colors.blue.shade800],
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.table_chart, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Speed Records Data',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '$filteredCount of ${widget.data.length} records',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          _buildQuickActions(theme),
        ],
      ),
    );
  }

  Widget _buildQuickActions(ThemeData theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: _clearAllFilters,
          icon: const Icon(Icons.clear_all, color: Colors.white),
          tooltip: 'Clear all filters',
        ),
        IconButton(
          onPressed: () => setState(() => _showFilters = !_showFilters),
          icon: Icon(
            _showFilters ? Icons.filter_list_off : Icons.filter_list,
            color: Colors.white,
          ),
          tooltip: _showFilters ? 'Hide filters' : 'Show filters',
        ),
      ],
    );
  }

  Widget _buildSearchAndFilters(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchText = value),
              decoration: InputDecoration(
                hintText: 'Search by lane, speed, or time...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchText.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchText = '');
                        },
                        icon: const Icon(Icons.clear),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
            ),
          ),
          const SizedBox(width: 12),
          _buildLaneFilter(theme),
        ],
      ),
    );
  }

  Widget _buildLaneFilter(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade50,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Lane?>(
          value: _selectedLane,
          hint: const Text('All Lanes'),
          items: [
            const DropdownMenuItem<Lane?>(
              value: null,
              child: Text('All Lanes'),
            ),
            ...Lane.values.map(
              (lane) => DropdownMenuItem<Lane?>(
                value: lane,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: lane.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(lane.displayName),
                  ],
                ),
              ),
            ),
          ],
          onChanged: (value) => setState(() => _selectedLane = value),
        ),
      ),
    );
  }

  Widget _buildAdvancedFilters(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tune, color: Colors.blue.shade700, size: 20),
              const SizedBox(width: 8),
              Text(
                'Advanced Filters',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.blue.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSpeedRangeFilter(theme),
          const SizedBox(height: 16),
          _buildDateRangeFilter(theme),
        ],
      ),
    );
  }

  Widget _buildSpeedRangeFilter(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Speed Range (${_minSpeed.toStringAsFixed(1)} - ${_maxSpeed.toStringAsFixed(1)} km/h)',
          style: theme.textTheme.labelMedium,
        ),
        RangeSlider(
          values: RangeValues(_minSpeed, _maxSpeed),
          min: 0,
          max: 300,
          divisions: 30,
          labels: RangeLabels(
            _minSpeed.toStringAsFixed(1),
            _maxSpeed.toStringAsFixed(1),
          ),
          onChanged: (values) {
            setState(() {
              _minSpeed = values.start;
              _maxSpeed = values.end;
            });
          },
        ),
      ],
    );
  }

  Widget _buildDateRangeFilter(ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _selectDateRange,
            icon: const Icon(Icons.date_range),
            label: Text(
              _dateRange == null
                  ? 'Select Date Range'
                  : '${DateFormat('MMM dd').format(_dateRange!.start)} - ${DateFormat('MMM dd').format(_dateRange!.end)}',
            ),
          ),
        ),
        if (_dateRange != null) ...[
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => setState(() => _dateRange = null),
            icon: const Icon(Icons.clear),
            tooltip: 'Clear date filter',
          ),
        ],
      ],
    );
  }

  Widget _buildSortingControls(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            Icon(Icons.sort, size: 16, color: Colors.grey.shade600),
            const SizedBox(width: 8),
            Text(
              'Sort by:',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 12),
            _buildSortButton('Time', SortField.time, Icons.access_time),
            _buildSortButton('Lane', SortField.lane, Icons.directions),
            _buildSortButton('Speed', SortField.speed, Icons.speed),
            _buildSortButton(
              'Sensor Name',
              SortField.sensorName,
              Icons.sensors,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSortButton(String label, SortField field, IconData icon) {
    final isSelected = _sortField == field;
    final isAscending = _sortOrder == SortOrder.ascending;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () {
          setState(() {
            if (_sortField == field) {
              _sortOrder = _sortOrder == SortOrder.ascending
                  ? SortOrder.descending
                  : SortOrder.ascending;
            } else {
              _sortField = field;
              _sortOrder = SortOrder.descending;
            }
          });
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? Colors.blue.shade100 : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? Colors.blue.shade300 : Colors.grey.shade300,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 14,
                color: isSelected ? Colors.blue.shade700 : Colors.grey.shade600,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: isSelected
                      ? Colors.blue.shade700
                      : Colors.grey.shade600,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
              if (isSelected) ...[
                const SizedBox(width: 4),
                Icon(
                  isAscending ? Icons.arrow_upward : Icons.arrow_downward,
                  size: 12,
                  color: Colors.blue.shade700,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDataView(List<SpeedData> data, ThemeData theme) {
    if (data.isEmpty) {
      return _buildEmptyState(theme);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: data.length,
      itemBuilder: (context, index) {
        final speedData = data[index];
        return _buildDataCard(speedData, index, theme);
      },
    );
  }

  Widget _buildDataCard(
    final SpeedData speedData,
    final int index,
    final ThemeData theme,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Index
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.blue.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue.shade700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),

          // Time
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('HH:mm:ss').format(speedData.createdAt),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  DateFormat('dd/MM/yyyy').format(speedData.createdAt),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),

          // Lane
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: speedData.lane.color,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    speedData.lane.displayName,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),

          // Speed
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  speedData.speed.toStringAsFixed(1),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: SpeedData.getSpeedColor(speedData.speed),
                  ),
                ),
                const Text(
                  'km/h',
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),

          // Sensor name
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  speedData.sensorName,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: sensorColors[speedData.sensorName] ?? Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'No records found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your filters or search criteria',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _clearAllFilters,
              icon: const Icon(Icons.refresh),
              label: const Text('Clear Filters'),
            ),
          ],
        ),
      ),
    );
  }

  void _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
    );
    if (picked != null) {
      setState(() => _dateRange = picked);
    }
  }

  void _clearAllFilters() {
    setState(() {
      _selectedLane = null;
      _minSpeed = 0;
      _maxSpeed = 300;
      _dateRange = null;
      _searchText = '';
      _searchController.clear();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

/// This file defines an enum for different time ranges used in the application.
enum TimeRange { lastHour, last24Hours, last7Days, allTime }

/// Extension on [TimeRange] to provide a human-readable string for each time range.
extension TimeRangeExtension on TimeRange {
  String get label {
    switch (this) {
      case TimeRange.lastHour:
        return 'Last Hour';
      case TimeRange.last24Hours:
        return 'Last 24 Hours';
      case TimeRange.last7Days:
        return 'Last 7 Days';
      case TimeRange.allTime:
        return 'All Time';
    }
  }

  /// Returns the duration corresponding to the time range.
  Duration get duration {
    switch (this) {
      case TimeRange.lastHour:
        return const Duration(hours: 1);
      case TimeRange.last24Hours:
        return const Duration(days: 1);
      case TimeRange.last7Days:
        return const Duration(days: 7);
      case TimeRange.allTime:
        return Duration.zero; // Represents no limit
    }
  }

  /// Returns the DateTime representing the start of the filter based on the selected time range.
  static DateTime? getFilterDate(final TimeRange selectedTimeFilter) {
    final now = DateTime.now();
    switch (selectedTimeFilter) {
      case TimeRange.lastHour:
        return now.subtract(const Duration(hours: 1));
      case TimeRange.last24Hours:
        return now.subtract(const Duration(days: 1));
      case TimeRange.last7Days:
        return now.subtract(const Duration(days: 7));
      case TimeRange.allTime:
        return null; // Fallback case, should not happen
    }
  }

  /// Converts the time range to a string representation.
  static TimeRange fromString(String value) {
    switch (value.trim().toLowerCase()) {
      case 'last hour':
        return TimeRange.lastHour;
      case 'last 24 hours':
        return TimeRange.last24Hours;
      case 'last 7 days':
        return TimeRange.last7Days;
      case 'all time':
        return TimeRange.allTime;
      default:
        throw ArgumentError('Invalid time range: $value');
    }
  }
}

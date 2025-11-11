/// This file defines the API endpoints used in the application.
enum ApiEndpoint { health, getLastSpeed, today, record }

/// Extension on [ApiEndpoint] to provide the path for each endpoint.
extension ApiEndpointExtension on ApiEndpoint {
  String get path {
    switch (this) {
      case ApiEndpoint.health:
        return '/health';
      case ApiEndpoint.getLastSpeed:
        return '/api/get-speed/last';
      case ApiEndpoint.today:
        return '/api/get-speed/today';
      case ApiEndpoint.record:
        return '/api/get-speed?limit=500';
    }
  }
}

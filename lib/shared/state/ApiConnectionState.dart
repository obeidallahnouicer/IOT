/// Connection states for API health tracking
enum ApiConnectionState {
  unknown,
  // When the service is intentionally running without contacting the API
  // because it relies on client-side sensors/GPS only.
  clientOnly,
  connected,
  disconnected,
  reconnecting
}
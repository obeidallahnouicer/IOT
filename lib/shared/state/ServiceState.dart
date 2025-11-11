
/// Service states for better state management
enum ServiceState {
  uninitialized,
  initializing,
  running,
  paused,
  error,
  disposed
}
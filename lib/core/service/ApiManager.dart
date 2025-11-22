// ApiManager stub
// The project has been refactored to work fully locally. This stub remains
// to avoid import breakages for legacy code. It intentionally provides no
// network functionality.

class ApiManager {
  static final ApiManager _instance = ApiManager._internal();
  factory ApiManager() => _instance;
  ApiManager._internal();

  /// All network calls are disabled in the local-only build.
  Future<T> unsupported<T>() async {
    throw UnsupportedError('Network calls are disabled in local-only build');
  }
}

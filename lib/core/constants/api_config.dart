// lib/core/constants/api_config.dart

/// Single source of truth for where the backend lives.
///
/// Override at run time without editing code:
///   flutter run --dart-define=API_HOST=192.168.1.20
class ApiConfig {
  static const String host = String.fromEnvironment(
    'API_HOST',
    defaultValue: '172.18.210.221',
    // defaultValue: '10.23.103.221',
  );
  static const int port = 8000;

  static const String baseUrl = 'http://$host:$port';
  static const Duration timeout = Duration(seconds: 10);
}

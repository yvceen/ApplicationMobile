class AppConfig {
  // Pass API url at runtime:
  // flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );
}

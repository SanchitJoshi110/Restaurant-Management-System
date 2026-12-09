class ApiConstants {
  // Server address is supplied at build time via --dart-define, so it is
  // never hardcoded in source. See README.md "Configuration" section for
  // the build command to use per environment.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080/restaurant_api/',
  );
}

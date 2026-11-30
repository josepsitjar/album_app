/// Environment configuration injected via `--dart-define`.
abstract final class AppConfig {
  static const String _rawBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://www.keepyourphoto.com/apidjrframework/',
  );

  /// Normalized API base URL guaranteed to end with `/`.
  static String get apiBaseUrl =>
      _rawBaseUrl.endsWith('/') ? _rawBaseUrl : '$_rawBaseUrl/';
}

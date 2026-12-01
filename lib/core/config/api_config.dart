/// Central place for backend configuration.
///
/// INTENTIONALLY EMPTY.
/// No backend package is installed and no request is ever made by this build.
/// Fill these values only when a real API layer is added:
///
/// * keep secrets out of source control (use --dart-define or a secure store),
/// * never log the key, and never ship a privileged key inside the app.
abstract final class ApiConfig {
  /// TODO: set the API base URL (https only).
  static const String baseUrl = '';

  /// TODO: set a *public* client key. Empty by design.
  static const String apiKey = '';

  /// Timeouts used by the future network client.
  static const Duration requestTimeout = Duration(seconds: 20);

  /// This build is UI-only.
  static bool get isConfigured => baseUrl.isNotEmpty && apiKey.isNotEmpty;
}

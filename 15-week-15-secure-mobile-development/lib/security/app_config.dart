/// Konfigurasi per environment.
///
/// Nilai `--dart-define` terkompilasi ke dalam aplikasi dan dapat diekstrak
/// siapa pun dari binary, jadi hanya boleh berisi konfigurasi publik
/// (mis. URL API) — **bukan** secret atau API key.
class AppConfig {
  const AppConfig({this.apiBaseUrl = defaultApiBaseUrl});

  static const String defaultApiBaseUrl = 'https://api.kampus.example';

  final String apiBaseUrl;

  factory AppConfig.fromEnvironment() {
    return const AppConfig(
      apiBaseUrl: String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: defaultApiBaseUrl,
      ),
    );
  }
}

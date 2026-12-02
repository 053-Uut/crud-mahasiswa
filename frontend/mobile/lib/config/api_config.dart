/// Konfigurasi alamat REST API.
///
/// Nilai default dipakai saat `flutter run -d chrome --web-port=5000`.
/// Bisa diubah tanpa mengedit kode dengan:
/// `flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000/api`
class ApiConfig {
  ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000/api',
  );
}

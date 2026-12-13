/// Alamat backend API (notification_api).
///
/// - Emulator Android : http://10.0.2.2:5000/api  (10.0.2.2 = "localhost" milik laptop)
/// - HP fisik (WiFi)  : jalankan dengan
///   flutter run --dart-define=API_BASE_URL=http://IP-LAPTOP:5000/api
///   (IP laptop dicetak saat `python app.py`, HP & laptop harus satu WiFi)
class ApiConfig {
  ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:5000/api',
  );

  /// Batas waktu menunggu respons server.
  static const Duration timeout = Duration(seconds: 15);
}
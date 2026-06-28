/// URL base de la API .NET (misma que usa Mecan-Taller).
///
/// - Emulador Android: `http://10.0.2.2:65091`
/// - Celular físico (misma WiFi): `http://IP_DE_TU_PC:65091`
/// - Windows desktop / web local: `http://localhost:65091`
class ApiConfig {
  // static const String baseUrl = 'http://10.0.2.2:65091'; // emulador Android
  // static const String baseUrl = 'http://localhost:65091'; // Windows desktop
  // static const String baseUrl = 'http://192.168.1.6:65091'; // celular WiFi (misma red + firewall)
  static const String baseUrl = 'http://localhost:65091'; // celular USB (adb reverse tcp:65091 tcp:65091)
}

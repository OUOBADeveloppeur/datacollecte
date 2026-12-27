import 'package:flutter/foundation.dart' show kReleaseMode;

class ApiConfig {
  // Serveur déployé : utilisé uniquement par les builds release (APK)
  static const String _serverUrl = 'https://centre-wuri-11.mtdpce-test.gov.bf/api';

  // Backend local : utilisé en développement (flutter run), même adresse que le front
  static const String _localUrl = 'http://192.168.63.1:8000/api';

  // Autre adresse possible : --dart-define=API_BASE_URL=http://...
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: kReleaseMode ? _serverUrl : _localUrl,
  );
  
  static const String loginUrl = '$baseUrl/auth/login';
  static const String syncCentresUrl = '$baseUrl/centres/sync';
  static const String geoUrl = '$baseUrl/geo/regions';
}

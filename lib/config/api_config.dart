class ApiConfig {
  // L'URL de base pour joindre le serveur Laravel depuis un émulateur Android
  // URL du serveur de production (accessible depuis internet)
  static const String baseUrl = 'https://centre-wuri-11.mtdpce-test.gov.bf/api';
  
  static const String loginUrl = '$baseUrl/auth/login';
  static const String syncCentresUrl = '$baseUrl/centres/sync';
  static const String geoUrl = '$baseUrl/geo/regions';
}

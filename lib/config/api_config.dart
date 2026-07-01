class ApiConfig {
  // L'URL de base pour joindre le serveur Laravel depuis un émulateur Android
  // Si vous testez sur un vrai téléphone, remplacez 10.0.2.2 par l'IP de votre ordinateur (ex: 192.168.1.50)
  static const String baseUrl = 'http://192.168.11.94:8000/api';
  
  static const String loginUrl = '$baseUrl/auth/login';
  static const String syncCentresUrl = '$baseUrl/centres/sync';
  static const String geoUrl = '$baseUrl/geo/regions';
}

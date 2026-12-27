import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:datacollecte/controleur/auth_controller.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<AuthController> connecter(MockClientHandler reponse) async {
    final auth = AuthController();
    await http.runWithClient(() => auth.login('agent', 'secret'), () => MockClient(reponse));
    return auth;
  }

  test('connexion réussie', () async {
    final auth = await connecter((request) async {
      expect(request.headers['Accept'], 'application/json');
      return http.Response('{"token":"abc"}', 200);
    });
    expect(auth.isAuthenticated, isTrue);
    expect(auth.token, 'abc');
  });

  test("chaque échec affiche sa raison", () async {
    final cas = <MockClientHandler, String>{
      (_) async => http.Response('{}', 422): 'mot de passe incorrect',
      (_) async => http.Response('{}', 429): 'Trop de tentatives',
      (_) async => http.Response('', 403): 'code 403',
      (_) async => http.Response('<html>', 200): 'Réponse inattendue',
      (_) async => throw const SocketException('hors ligne'): 'Serveur injoignable',
      (_) async => throw const HandshakeException('certificat'): 'Connexion sécurisée impossible',
    };
    for (final MapEntry(key: reponse, value: message) in cas.entries) {
      final auth = await connecter(reponse);
      expect(auth.isAuthenticated, isFalse);
      expect(auth.loginError, contains(message));
    }
  });
}

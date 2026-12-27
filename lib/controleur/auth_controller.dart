import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class AuthController extends ChangeNotifier {
  bool _isAuthenticated = false;
  String? _token;

  bool get isAuthenticated => _isAuthenticated;
  String? get token => _token;

  /// Raison du dernier échec de connexion, à afficher à l'agent
  String loginError = '';

  /// Vérifie si un token est déjà stocké au lancement de l'application
  Future<void> checkStoredToken() async {
    final prefs = await SharedPreferences.getInstance();
    final storedToken = prefs.getString('auth_token');
    
    if (storedToken != null && storedToken.isNotEmpty) {
      _token = storedToken;
      _isAuthenticated = true;
      notifyListeners();
    }
  }

  Future<bool> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.loginUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _token = data['token'];
        _isAuthenticated = true;

        // Stocker le token localement
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', _token!);
        
        notifyListeners();
        return true;
      } else {
        debugPrint('Erreur de connexion: ${response.statusCode}');
        loginError = switch (response.statusCode) {
          422 => 'Identifiant ou mot de passe incorrect. Respectez les majuscules et minuscules.',
          429 => 'Trop de tentatives. Attendez une minute avant de réessayer.',
          _ => 'Le serveur a refusé la connexion (code ${response.statusCode}). Contactez l\'administrateur.',
        };
        return false;
      }
    } on HandshakeException catch (e) {
      debugPrint('Erreur de certificat lors de la connexion: $e');
      loginError = 'Connexion sécurisée impossible. Vérifiez la date du téléphone, puis contactez l\'administrateur.';
      return false;
    } on FormatException catch (e) {
      debugPrint('Réponse illisible lors de la connexion: $e');
      loginError = 'Réponse inattendue du serveur. Contactez l\'administrateur.';
      return false;
    } catch (e) {
      debugPrint('Erreur réseau lors de la connexion: $e');
      loginError = 'Serveur injoignable. Vérifiez votre connexion internet.';
      return false;
    }
  }

  Future<void> logout() async {
    _isAuthenticated = false;
    _token = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');

    notifyListeners();
  }
}

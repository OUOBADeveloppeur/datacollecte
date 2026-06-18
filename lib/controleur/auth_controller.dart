import 'package:flutter/material.dart';

/// Simple authentication controller. Replace with real auth as needed.
class AuthController extends ChangeNotifier {
  bool _isAuthenticated = false;

  bool get isAuthenticated => _isAuthenticated;

  Future<bool> login(String username, String password) async {
    // Simulate network / validation delay
    await Future.delayed(const Duration(milliseconds: 600));

    // Very simple validation: non-empty credentials
    if (username.isNotEmpty && password.isNotEmpty) {
      _isAuthenticated = true;
      notifyListeners();
      return true;
    }

    return false;
  }

  Future<void> logout() async {
    _isAuthenticated = false;
    notifyListeners();
  }
}

import 'package:flutter/material.dart';
import '../service/AuthService.dart';

class AuthNotifier extends ChangeNotifier {
  final AuthService _service = AuthService();
  String? _user;

  String? get user => _user;

  bool get isAuthenticated => _user != null;

  Future<void> restore() async {
    final ok = await _service.restoreSession();
    if (ok) {
      _user = _service.currentUser;
      notifyListeners();
    }
  }

  Future<bool> login(String username, String password) async {
    final ok = await _service.login(username, password);
    if (ok) {
      _user = username;
      notifyListeners();
    }
    return ok;
  }

  Future<bool> register(String username, String password) async {
    final ok = await _service.register(username, password);
    if (ok) {
      _user = username;
      notifyListeners();
    }
    return ok;
  }

  Future<void> logout() async {
    await _service.logout();
    _user = null;
    notifyListeners();
  }
}

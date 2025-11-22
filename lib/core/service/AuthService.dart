import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:crypto/crypto.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  static const _sessionKey = 'chronos_session_user';

  String? _currentUser;

  String? get currentUser => _currentUser;

  Future<bool> register(String username, String password) async {
    final key = 'user:$username';
    final existing = await _secureStorage.read(key: key);
    if (existing != null) return false; // already exists

    final salt = _generateSalt();
    final hashed = _hashPassword(password, salt);
    final payload = jsonEncode({'salt': salt, 'hash': hashed});
    await _secureStorage.write(key: key, value: payload);

    // Auto-login after register
    await _secureStorage.write(key: _sessionKey, value: username);
    _currentUser = username;
    return true;
  }

  Future<bool> login(String username, String password) async {
    final key = 'user:$username';
    final stored = await _secureStorage.read(key: key);
    if (stored == null) return false;

    final data = jsonDecode(stored) as Map<String, dynamic>;
    final salt = data['salt'] as String;
    final hash = data['hash'] as String;

    final attemptHash = _hashPassword(password, salt);
    if (attemptHash == hash) {
      await _secureStorage.write(key: _sessionKey, value: username);
      _currentUser = username;
      return true;
    }

    return false;
  }

  Future<void> logout() async {
    await _secureStorage.delete(key: _sessionKey);
    _currentUser = null;
  }

  Future<bool> restoreSession() async {
    final username = await _secureStorage.read(key: _sessionKey);
    if (username == null) return false;
    _currentUser = username;
    return true;
  }

  String _generateSalt() {
    final bytes = List<int>.generate(16, (i) => DateTime.now().microsecondsSinceEpoch.remainder(256));
    return base64Url.encode(bytes);
  }

  String _hashPassword(String password, String salt) {
    final bytes = utf8.encode('$salt:$password');
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}

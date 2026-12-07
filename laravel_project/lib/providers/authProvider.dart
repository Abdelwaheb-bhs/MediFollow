import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:laravel_project/providers/dioProvider.dart';

/// Holds the current staff session (token + user) and keeps it persisted in
/// SharedPreferences so the app restores the session on restart.
class AuthProvider extends ChangeNotifier {
  final DioProvider _dioProvider = DioProvider();

  static const String _tokenKey = 'token';
  static const String _userKey = 'user';

  String? _token;
  Map<String, dynamic>? _user;
  bool _restoring = true;

  String? get token => _token;
  Map<String, dynamic>? get user => _user;
  bool get restoring => _restoring;
  bool get isAuthenticated => _token != null && _user != null;
  String get displayName => _user?['name']?.toString() ?? 'Staff';
  String get role => _user?['role']?.toString() ?? '';

  /// Restores a previous session from storage at app start.
  Future<void> restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString(_tokenKey);
      final userJson = prefs.getString(_userKey);
      if (_token != null && userJson != null) {
        _user = Map<String, dynamic>.from(json.decode(userJson) as Map);
      }
    } catch (_) {
      _token = null;
      _user = null;
    }
    _restoring = false;
    notifyListeners();
  }

  /// Returns null on success, or a user-facing error message.
  Future<String?> login(String email, String password) async {
    try {
      final result = await _dioProvider.login(email, password);
      _token = result['token'] as String?;
      _user = result['user'] as Map<String, dynamic>?;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, _token!);
      await prefs.setString(_userKey, json.encode(_user));

      notifyListeners();
      return null;
    } catch (error) {
      return error.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
    }
  }

  /// Clears the session locally and revokes the token on the server.
  Future<void> logout() async {
    final token = _token;
    _token = null;
    _user = null;
    notifyListeners();

    if (token != null) {
      await _dioProvider.logout(token);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }
}

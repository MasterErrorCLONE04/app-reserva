import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static SharedPreferences? _prefs;
  
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Token
  static Future<void> saveToken(String token) async {
    await _prefs?.setString(_tokenKey, token);
  }

  static String? getToken() {
    return _prefs?.getString(_tokenKey);
  }

  static Future<void> deleteToken() async {
    await _prefs?.remove(_tokenKey);
  }

  // User data
  static Future<void> saveUser(String userJson) async {
    await _prefs?.setString(_userKey, userJson);
  }

  static String? getUser() {
    return _prefs?.getString(_userKey);
  }

  static Future<void> deleteUser() async {
    await _prefs?.remove(_userKey);
  }

  // Clear all
  static Future<void> clearAll() async {
    await deleteToken();
    await deleteUser();
  }
}


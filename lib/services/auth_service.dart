import 'dart:convert';
import 'package:dio/dio.dart';
import '../models/user.dart';
import 'api_service.dart';
import 'storage_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _apiService.dio.post('/login', data: {
        'email': email,
        'password': password,
      });

      if (response.data['success'] == true) {
        final data = response.data['data'];
        final token = data['token'] as String;
        final userJson = jsonEncode(data['user']);

        await StorageService.saveToken(token);
        await StorageService.saveUser(userJson);
        _apiService.updateToken(token);

        return {
          'success': true,
          'user': User.fromJson(data['user']),
          'token': token,
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Error al iniciar sesión',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? role,
  }) async {
    try {
      final response = await _apiService.dio.post('/register', data: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        if (role != null) 'role': role,
      });

      if (response.data['success'] == true) {
        final data = response.data['data'];
        final token = data['token'] as String;
        final userJson = jsonEncode(data['user']);

        await StorageService.saveToken(token);
        await StorageService.saveUser(userJson);
        _apiService.updateToken(token);

        return {
          'success': true,
          'user': User.fromJson(data['user']),
          'token': token,
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Error al registrar',
        'errors': response.data['errors'],
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
        'errors': _extractErrors(e),
      };
    }
  }

  Future<bool> logout() async {
    try {
      await _apiService.dio.post('/logout');
      await StorageService.clearAll();
      return true;
    } catch (e) {
      await StorageService.clearAll();
      return false;
    }
  }

  Future<User?> getCurrentUser() async {
    try {
      final response = await _apiService.dio.get('/user');
      if (response.data['success'] == true) {
        return User.fromJson(response.data['data']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> checkAuth() async {
    final token = StorageService.getToken();
    if (token != null) {
      _apiService.updateToken(token);
    }
  }

  String _handleError(DioException error) {
    if (error.response != null) {
      final data = error.response?.data;
      if (data is Map && data.containsKey('message')) {
        return data['message'] as String;
      }
      return 'Error del servidor: ${error.response?.statusCode}';
    }
    return 'Error de conexión. Verifica tu internet.';
  }

  Map<String, dynamic>? _extractErrors(DioException error) {
    if (error.response?.data is Map) {
      final data = error.response?.data as Map;
      return data['errors'] as Map<String, dynamic>?;
    }
    return null;
  }
}


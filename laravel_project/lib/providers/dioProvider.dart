import 'package:dio/dio.dart';
import 'package:laravel_project/utils/config.dart';

class DioProvider {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: Config.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Accept': 'application/json'},
    ),
  );

  /// Authenticates against POST /api/login and returns
  /// `{'token': String, 'user': Map}` or throws a descriptive message.
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/login',
        data: {'email': email, 'password': password},
      );

      final data = response.data;
      if (response.statusCode == 200 &&
          data is Map &&
          data['token'] != null &&
          data['user'] != null) {
        return {
          'token': data['token'].toString(),
          'user': Map<String, dynamic>.from(data['user'] as Map),
        };
      }
      throw Exception('Unexpected login response from the server.');
    } on DioException catch (error) {
      throw Exception(_messageFor(error, fallback: 'Invalid email or password.'));
    }
  }

  /// Fetches the authenticated user from GET /api/user.
  Future<Map<String, dynamic>> me(String token) async {
    try {
      final response = await _dio.get(
        '/user',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      if (response.statusCode == 200 && response.data is Map) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      throw Exception('Unexpected user response from the server.');
    } on DioException catch (error) {
      throw Exception(_messageFor(error, fallback: 'Could not load your account.'));
    }
  }

  /// Revokes the current token via POST /api/logout. Errors are ignored on
  /// purpose: local logout must always succeed.
  Future<void> logout(String token) async {
    try {
      await _dio.post(
        '/logout',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } catch (_) {}
  }

  String _messageFor(DioException error, {required String fallback}) {
    final data = error.response?.data;
    if (data is Map) {
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) return first.first.toString();
      }
      if (data['message'] is String) return data['message'];
    }
    return fallback;
  }
}

import 'package:dio/dio.dart';
import 'package:laravel_project/utils/config.dart';

class ChatService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: Config.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 120),
      headers: {'Accept': 'application/json'},
    ),
  );

  /// Sends a question to POST /api/chat and returns the assistant reply.
  ///
  /// [history] is the previous turns: `{'role': 'user'|'assistant',
  /// 'content': ...}`. [patientId] gives the assistant the patient context
  /// selected in the UI.
  Future<String> sendMessage({
    required String token,
    required String message,
    List<Map<String, dynamic>> history = const [],
    int? patientId,
  }) async {
    try {
      final response = await _dio.post(
        '/chat',
        data: {
          'message': message,
          if (history.isNotEmpty) 'history': history,
          if (patientId != null) 'patient_id': patientId,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      final data = response.data;
      if (response.statusCode == 200 && data is Map && data['reply'] != null) {
        return data['reply'].toString();
      }
      throw Exception('The assistant returned an unexpected response.');
    } on DioException catch (error) {
      final data = error.response?.data;
      if (data is Map && data['message'] is String) {
        throw Exception(data['message']);
      }
      throw Exception('Could not reach the AI assistant. Check your connection.');
    }
  }
}

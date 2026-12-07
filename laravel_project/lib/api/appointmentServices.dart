import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:laravel_project/utils/config.dart';
import 'appointmentModel.dart';

class AppointmentService {
  String get baseUrl => '${Config.apiBaseUrl}/appointments';

  Map<String, String> _headers(String token) => {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

  String _serverError(http.Response response, String fallback) {
    try {
      final body = json.decode(response.body);
      if (body is Map && body['message'] is String) return body['message'];
      final errors = body is Map ? body['errors'] : null;
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) return first.first.toString();
      }
    } catch (_) {}
    return '$fallback (${response.statusCode})';
  }

  Future<List<Appointment>> getAppointments(String token) async {
    final response = await http.get(
      Uri.parse(baseUrl),
      headers: _headers(token),
    );

    if (response.statusCode != 200) {
      throw Exception(_serverError(response, 'Failed to load appointments'));
    }

    final List<dynamic> data = json.decode(response.body);
    return data.map((item) => Appointment.fromJson(item)).toList();
  }

  Future<Appointment> createAppointment(
    Appointment appointment,
    String token,
  ) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: _headers(token),
      body: json.encode(appointment.toJson()),
    );

    if (response.statusCode == 201) {
      return Appointment.fromJson(json.decode(response.body));
    }
    throw Exception(_serverError(response, 'Failed to create appointment'));
  }

  Future<Appointment> updateStatus({
    required int appointmentId,
    required String status,
    required String token,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$appointmentId'),
      headers: _headers(token),
      body: json.encode({'status': status}),
    );

    if (response.statusCode == 200) {
      return Appointment.fromJson(json.decode(response.body));
    }
    throw Exception(_serverError(response, 'Failed to update appointment'));
  }

  Future<Appointment> cancelAppointment(int appointmentId, String token) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/$appointmentId'),
      headers: _headers(token),
    );

    if (response.statusCode == 200) {
      return Appointment.fromJson(json.decode(response.body));
    }
    throw Exception(_serverError(response, 'Failed to cancel appointment'));
  }

  /// Convenience wrapper used by the booking screen.
  Future<Appointment> createAppointmentFromBooking({
    required int patientId,
    required String date,
    required String day,
    required String time,
    required String token,
    String reasonForVisit = 'Consultation',
  }) {
    return createAppointment(
      Appointment(
        patientId: patientId,
        date: DateTime.parse(date),
        time: time,
        status: 'scheduled',
        reasonForVisit: reasonForVisit,
        totalFee: 0,
      ),
      token,
    );
  }
}

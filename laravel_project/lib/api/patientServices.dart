import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:laravel_project/utils/config.dart';
import 'patientModel.dart';

class Patientservice {
  static String get baseUrl => '${Config.apiBaseUrl}/malades';

  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token',
    };
  }

  String _serverError(http.Response response, String fallback) {
    try {
      final body = json.decode(response.body);
      if (body is Map) {
        if (body['message'] is String) return body['message'];
        final errors = body['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final first = errors.values.first;
          if (first is List && first.isNotEmpty) return first.first.toString();
        }
      }
    } catch (_) {}
    return '$fallback (${response.statusCode})';
  }

  // Fetch all patients
  Future<List<Patient>> fetchpatients() async {
    final response = await http.get(
      Uri.parse(baseUrl),
      headers: await _headers(),
    );

    if (response.statusCode != 200) {
      throw Exception(_serverError(response, 'Failed to load patients'));
    }

    final List<dynamic> body = json.decode(response.body);
    return body.map((dynamic item) => Patient.fromJson(item)).toList();
  }

  // Create a new patient
  Future<Patient> createPatient(Patient patient) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {
        ...await _headers(),
        'Content-Type': 'application/json',
      },
      body: json.encode(patient.toJson()),
    );

    if (response.statusCode == 201) {
      return Patient.fromJson(json.decode(response.body));
    }
    throw Exception(_serverError(response, 'Failed to create patient'));
  }

  // Update an existing patient
  Future<Patient> updatePatient(Patient patient) async {
    final response = await http.put(
      Uri.parse('$baseUrl/${patient.id}'),
      headers: {
        ...await _headers(),
        'Content-Type': 'application/json',
      },
      body: json.encode(patient.toJson()),
    );

    if (response.statusCode == 200) {
      return Patient.fromJson(json.decode(response.body));
    }
    throw Exception(_serverError(response, 'Failed to update patient'));
  }

  // Delete a patient
  Future<void> deletePatient(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/$id'),
      headers: await _headers(),
    );

    if (response.statusCode != 204) {
      throw Exception(_serverError(response, 'Failed to delete patient'));
    }
  }
}

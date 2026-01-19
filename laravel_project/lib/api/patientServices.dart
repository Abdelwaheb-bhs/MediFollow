import 'dart:convert';
import 'package:http/http.dart' as http;
import 'patientModel.dart';

class Patientservice {
  static const String baseUrl = 'http://10.0.2.2:8000/api/malades';

  // Fetch all patients
  Future<List<Patient>> fetchpatients() async {
    final response = await http.get(Uri.parse(baseUrl));
      List<dynamic> body = json.decode(response.body);
      return body.map((dynamic item) => Patient.fromJson(item)).toList();
  
  }

  // Create a new product
  Future<Patient> createProduct(Patient patient) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(patient.toJson()),
    );

    if (response.statusCode == 201) {
      return Patient.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to create product');
    }
  }

  // Update an existing product
  Future<Patient> updateProduct(Patient product) async {
    final response = await http.put(
      Uri.parse('$baseUrl/${product.id}'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(product.toJson()),
    );

    if (response.statusCode == 200) {
      return Patient.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to update product');
    }
  }

  // Delete a product
  Future<void> deleteProduct(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));

    if (response.statusCode != 204) {
      throw Exception('Failed to delete product');
    }
  }
}
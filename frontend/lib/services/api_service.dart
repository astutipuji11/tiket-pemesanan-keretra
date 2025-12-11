import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://localhost:5000/api';
  // static const String baseUrl = 'http://10.0.2.2:5000/api';
  static String? token; // For future JWT implementation

  static Future<Map<String, dynamic>> login(
    String username,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> getPassengers() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/passengers'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> addPassenger(
    String name,
    String destination,
    String seat,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/passengers'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'destination': destination,
          'seat': seat,
        }),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> getPassengerDetail(int id) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/passengers/$id'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> deletePassenger(int id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/passengers/$id'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }
}

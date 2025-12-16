import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:final_version/core/constants/api_endpoints.dart';

class ExpertService {
  final String baseUrl;

  ExpertService({String? baseUrl}) : baseUrl = baseUrl ?? ApiEndpoints.baseUrl;

  Future<Map<String, dynamic>> createTicket({
    required String userId,
    required String category,
    required String message,
    String? imageUrl,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl${ApiEndpoints.expertTicket}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'user_id': userId,
          'category': category,
          'message': message,
          'image_url': imageUrl,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to create ticket: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error creating ticket: $e');
    }
  }
}

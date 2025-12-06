import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:final_version/core/constants/api_endpoints.dart';

class ExpertService {
  static const String _defaultBaseUrl = 'http://10.20.170.58:2004';
  final String baseUrl;

  ExpertService({this.baseUrl = _defaultBaseUrl});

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

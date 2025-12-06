import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:final_version/core/constants/api_endpoints.dart';

class ChatService {
  static const String _defaultBaseUrl = 'http://10.94.30.58:2004';
  final String baseUrl;
  // Resolve local backend address - use actual PC IP for physical devices
  String get _sarvamBaseUrl => 'http://10.94.30.58:8001';

  ChatService({this.baseUrl = _defaultBaseUrl});

  Future<Map<String, dynamic>> sendMessage({
    required String conversationId,
    required String message,
    String? context,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final currentLang = prefs.getString('language')?.toLowerCase() ?? 'en';

      final response = await http.post(
        Uri.parse('$_sarvamBaseUrl/llm'),
        body: {'prompt': message, 'lang': currentLang},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {'response': data['response']};
      } else {
        throw Exception('Failed to get response from AI');
      }
    } catch (e) {
      throw Exception('Error communicating with AI: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getChatHistory() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl${ApiEndpoints.chatHistory}'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['conversations'] ?? []);
      } else {
        throw Exception('Failed to fetch chat history: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching chat history: $e');
    }
  }

  Future<String> sendSarvamMessage({
    required String message,
    required String lang,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_sarvamBaseUrl/llm'),
            headers: {'Content-Type': 'application/x-www-form-urlencoded'},
            body: {'prompt': message, 'lang': lang},
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw Exception('Request timed out');
            },
          );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['response'] as String;
      } else {
        throw Exception(
          'Failed to get response from Sarvam server: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Error communicating with Sarvam server: $e');
    }
  }
}

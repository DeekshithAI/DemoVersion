import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:final_version/core/constants/api_endpoints.dart';
import 'package:final_version/features/history/services/db_service.dart';
import 'package:final_version/features/history/models/history_item.dart';

class Ml2ApiService {
  final String baseUrl;

  Ml2ApiService({String? baseUrl}) : baseUrl = baseUrl ?? ApiEndpoints.baseUrl;

  // ------------------------------------
  // 🔥 LOCAL BACKEND PREDICTION (MAIN)
  // ------------------------------------
  Future<Map<String, dynamic>> predict(File imageFile) async {
    return await predictLocal(imageFile);
  }

  /// Retrieve local analysis history stored in local DB
  Future<List<Map<String, dynamic>>> getLocalHistory() async {
    try {
      final db = DbService();
      final items = await db.getAll();

      return items.map((HistoryItem it) {
        return {
          'id': it.id,
          'image_path': it.imagePath,
          'score': it.score,
          'label': it.label,
          'recommendation_summary': it.recommendationSummary,
          'created_at': it.createdAt.toIso8601String(),
          'timestamp': it.createdAt.toIso8601String(),
          'part': it.part,
          'status': it.status,
          'part_confidence': it.partConfidence,
          'status_confidence': it.statusConfidence,
        };
      }).toList();
    } catch (e) {
      debugPrint('ERROR in getLocalHistory(): $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> predictLocal(File imageFile) async {
    try {
      final url = Uri.parse('$baseUrl${ApiEndpoints.predict}');

      debugPrint("=== LOCAL PREDICT ===");
      debugPrint("POST $url");
      debugPrint("Image: ${imageFile.path}");

      var request = http.MultipartRequest('POST', url);

      request.files.add(
        await http.MultipartFile.fromPath('file', imageFile.path),
      );

      var response = await request.send();
      var finalResponse = await http.Response.fromStream(response);

      debugPrint("Status: ${finalResponse.statusCode}");
      debugPrint("Body: ${finalResponse.body}");

      if (finalResponse.statusCode == 200) {
        final decoded = json.decode(finalResponse.body);

        // Backend flagged invalid/OOD image
        if (decoded["error"] != null) {
          return {
            "error": decoded["error"],
            "is_out_of_distribution": true,
            "reason": decoded["reason"] ?? "Invalid coconut tree image",
            "part": {"prediction": "Unknown", "confidence": 0.0},
            "status": {"prediction": "Unknown", "confidence": 0.0},
            "recommendations": [],
            "fertilizers": [],
          };
        }

        return decoded;
      } else {
        throw Exception(
          "Prediction failed: ${finalResponse.statusCode} -> ${finalResponse.body}",
        );
      }
    } catch (e) {
      debugPrint("ERROR in predictLocal(): $e");
      rethrow;
    }
  }

  // ------------------------------------
  // 🧩 BYTE-BASED PREDICTION (for in-memory images)
  // ------------------------------------
  Future<Map<String, dynamic>> analyzeImageBytes(Uint8List bytes) async {
    try {
      final url = Uri.parse('$baseUrl/sideview/predict');

      debugPrint("=== BYTE-BASED PREDICT ===");
      debugPrint("POST $url");

      var request = http.MultipartRequest('POST', url);

      request.files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: 'upload.jpg'),
      );

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);

      debugPrint("Status: ${response.statusCode}");
      debugPrint("Body: ${response.body}");

      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception("Server error: ${response.body}");
      }
    } catch (e) {
      debugPrint('ERROR in analyzeImageBytes(): $e');
      rethrow;
    }
  }

  // ------------------------------------
  // 💚 LOCAL BACKEND HEALTH CHECK
  // ------------------------------------
  Future<void> getHealth() async {
    try {
      final url = Uri.parse('$baseUrl/health');

      debugPrint("GET $url");

      final response = await http
          .get(url)
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () => throw Exception("Backend health check timeout"),
          );

      if (response.statusCode != 200) {
        throw Exception("Backend unhealthy: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Backend health check failed: $e");
      rethrow;
    }
  }
}

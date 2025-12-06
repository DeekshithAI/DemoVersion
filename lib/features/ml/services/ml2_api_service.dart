import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:final_version/core/constants/api_endpoints.dart';

class Ml2ApiService {
  // Backend URLs
  static const String _defaultLocalBackend = 'http://10.20.170.58:2004';
  static const String _huggingFaceApi =
      'https://deekshi07-side-view-model.hf.space';

  final String baseUrl;
  Database? _localDb;
  bool _useHuggingFace = false; // Fallback flag

  Ml2ApiService({this.baseUrl = _defaultLocalBackend});

  // --------------------------
  // LOCAL DATABASE FUNCTIONS
  // --------------------------

  Future<Database> _getLocalDatabase() async {
    if (_localDb != null) return _localDb!;

    final path = join(await getDatabasesPath(), 'analysis_history.db');

    _localDb = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE analysis_history (
            id INTEGER PRIMARY KEY,
            crop_type TEXT,
            part TEXT,
            status TEXT,
            confidence REAL,
            recommendations TEXT,
            fertilizers TEXT,
            image_path TEXT,
            timestamp TEXT,
            created_at TEXT
          )
        ''');
      },
    );

    return _localDb!;
  }

  Future<void> saveAnalysis(
    Map<String, dynamic> result, {
    String? imagePath,
  }) async {
    try {
      // Don't save invalid/error results to history
      if (result['error'] != null || result['is_out_of_distribution'] == true) {
        debugPrint('Skipping save: Invalid image detected');
        return;
      }

      final db = await _getLocalDatabase();
      // Normalize values so only supported types are stored in sqflite
      String stringifyPart(dynamic part) {
        if (part == null) return 'Unknown';
        if (part is String) return part;
        if (part is Map) {
          return (part['prediction'] ??
                  part['label'] ??
                  part['class'] ??
                  part.toString())
              .toString();
        }
        return part.toString();
      }

      String stringifyStatus(dynamic status) {
        if (status == null) return 'Unknown';
        if (status is String) return status;
        if (status is Map) {
          return (status['prediction'] ??
                  status['label'] ??
                  status['class'] ??
                  status.toString())
              .toString();
        }
        return status.toString();
      }

      double extractConfidence(Map<String, dynamic> res) {
        // Support various shapes: top-level confidence, nested status.confidence, part.confidence
        final c = res['confidence'] ?? res['score'] ?? res['status_confidence'];
        if (c is num) return c.toDouble();
        // try nested
        if (res['status'] is Map && (res['status']['confidence'] is num)) {
          return (res['status']['confidence'] as num).toDouble();
        }
        if (res['part'] is Map && (res['part']['confidence'] is num)) {
          return (res['part']['confidence'] as num).toDouble();
        }
        return 0.0;
      }

      // Extract from nested format: result['part']['prediction'] and result['status']['prediction']
      final partRaw = result['part'];
      final statusRaw = result['status'];

      final partPrediction = partRaw is Map
          ? stringifyPart(partRaw['prediction'])
          : stringifyPart(partRaw);
      final statusPrediction = statusRaw is Map
          ? stringifyStatus(statusRaw['prediction'])
          : stringifyStatus(statusRaw);

      // Use status confidence for main confidence value
      final statusConfidence =
          statusRaw is Map && statusRaw['confidence'] is num
          ? (statusRaw['confidence'] as num).toDouble()
          : extractConfidence(result);

      final dataToInsert = {
        'crop_type': partPrediction,
        'part': partPrediction,
        'status': statusPrediction,
        'confidence': statusConfidence,
        'recommendations': jsonEncode(result['recommendations'] ?? []),
        'fertilizers': jsonEncode(result['fertilizers'] ?? []),
        'image_path': imagePath ?? '',
        'timestamp': DateTime.now().toIso8601String(),
        'created_at': DateTime.now().toString(),
      };

      await db.insert('analysis_history', dataToInsert);
    } catch (e) {
      debugPrint("ERROR saving analysis: $e");
    }
  }

  Future<List<Map<String, dynamic>>> getLocalHistory() async {
    try {
      final db = await _getLocalDatabase();
      final maps = await db.query(
        'analysis_history',
        orderBy: 'timestamp DESC',
      );

      return maps.map((map) {
        return {
          ...map,
          'recommendations': jsonDecode(
            (map['recommendations'] as String?) ?? '[]',
          ),
          'fertilizers': jsonDecode((map['fertilizers'] as String?) ?? '[]'),
        };
      }).toList();
    } catch (e) {
      debugPrint('ERROR fetching history: $e');
      return [];
    }
  }

  Future<void> clearLocalHistory() async {
    try {
      final db = await _getLocalDatabase();
      await db.delete('analysis_history');
    } catch (e) {
      debugPrint("ERROR clearing history: $e");
    }
  }

  // ----------------------------------
  //   🔥 PREDICTION METHODS
  // ----------------------------------

  Future<Map<String, dynamic>> predict(File imageFile) async {
    return predictHuggingFace(imageFile);
  }

  Future<Map<String, dynamic>> predictHuggingFace(File imageFile) async {
    try {
      debugPrint("=== HUGGING FACE PREDICT REQUEST ===");
      debugPrint("URL: $_huggingFaceApi/api/predict");

      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);

      final response = await http.post(
        Uri.parse('$_huggingFaceApi/api/predict'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'data': ['data:image/jpeg;base64,$base64Image'],
        }),
      );

      debugPrint("Status: ${response.statusCode}");
      debugPrint("Body: ${response.body}");

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        final data = result['data'];
        if (data != null && data.isNotEmpty) {
          return _parseHuggingFaceResponse(data[0].toString());
        }
      }
      throw Exception(
        'Failed to get prediction from Hugging Face: ${response.statusCode}',
      );
    } catch (e) {
      debugPrint('Hugging Face Error: $e');
      rethrow;
    }
  }

  Map<String, dynamic> _parseHuggingFaceResponse(String text) {
    Map<String, dynamic> result = {
      'part': {'prediction': 'Unknown', 'confidence': 0.0},
      'status': {'prediction': 'Unknown', 'confidence': 0.0},
      'recommendations': [],
      'fertilizers': [],
    };

    try {
      // Parse Part
      final partMatch = RegExp(r'\*\*Plant Part:\*\* (.*?)\n').firstMatch(text);
      if (partMatch != null) {
        result['part']['prediction'] = partMatch.group(1)?.trim() ?? 'Unknown';
      }

      // Parse Status
      final statusMatch = RegExp(
        r'\*\*Health Status:\*\* (.*?)\n',
      ).firstMatch(text);
      if (statusMatch != null) {
        result['status']['prediction'] =
            statusMatch.group(1)?.trim() ?? 'Unknown';
      }

      // Parse Confidence
      final confMatch = RegExp(r'Confidence: (0\.\d+)').firstMatch(text);
      if (confMatch != null) {
        double conf = double.tryParse(confMatch.group(1) ?? '0') ?? 0.0;
        result['part']['confidence'] = conf;
        result['status']['confidence'] = conf;
        result['confidence'] = conf;
      }

      // Parse Recommendations
      if (text.contains('**Recommendations:**')) {
        final parts = text.split('**Recommendations:**');
        if (parts.length > 1) {
          final recSection = parts[1].split('🧪')[0];
          final recs = recSection
              .split('\n')
              .where((l) => l.trim().startsWith('•'))
              .map((l) => l.replaceAll('•', '').trim())
              .toList();
          result['recommendations'] = recs;
        }
      }

      // Parse Fertilizers
      if (text.contains('**Suggested Fertilizers:**')) {
        final parts = text.split('**Suggested Fertilizers:**');
        if (parts.length > 1) {
          final fertSection = parts[1];
          final ferts = fertSection
              .split('\n')
              .where((l) => l.trim().startsWith('•'))
              .map((l) => l.replaceAll('•', '').trim())
              .toList();
          result['fertilizers'] = ferts;
        }
      }
    } catch (e) {
      debugPrint('Error parsing HF response: $e');
    }
    return result;
  }

  Future<Map<String, dynamic>> predictLocal(File imageFile) async {
    try {
      final url = Uri.parse('$baseUrl${ApiEndpoints.predict}');

      debugPrint("=== PREDICT REQUEST ===");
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
        final decodedResponse = json.decode(finalResponse.body);

        // Check if backend returned an error (invalid image)
        if (decodedResponse["error"] != null) {
          return {
            "error": decodedResponse["error"],
            "is_out_of_distribution": true,
            "reason": decodedResponse["reason"] ?? "Invalid coconut image",
            "part": {"prediction": "Unknown", "confidence": 0.0},
            "status": {"prediction": "Unknown", "confidence": 0.0},
            "recommendations": [],
            "fertilizers": [],
          };
        }

        return decodedResponse;
      } else {
        throw Exception(
          "Prediction failed: ${finalResponse.statusCode} -> ${finalResponse.body}",
        );
      }
    } catch (e) {
      debugPrint("ERROR in predict(): $e");
      rethrow;
    }
  }

  /// Check if backend is healthy
  Future<void> getHealth() async {
    try {
      final url = Uri.parse('$baseUrl${ApiEndpoints.predict}');
      final response = await http
          .get(url)
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () => throw Exception('Backend health check timeout'),
          );

      if (response.statusCode != 200) {
        throw Exception('Backend unhealthy: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Backend health check failed: $e');
      rethrow;
    }
  }
}




// (venv) PS C:\dev\final\endGame\final_verson\backend_new> cd c:\dev\final\endGame\final_verson\backend_new\sarvam-ai
// (venv) PS C:\dev\final\endGame\final_verson\backend_new\sarvam-ai> .\venv\Scripts\Activate.ps1
// (venv) PS C:\dev\final\endGame\final_verson\backend_new\sarvam-ai> python main.py
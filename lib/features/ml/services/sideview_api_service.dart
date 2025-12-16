import 'dart:io';
import 'package:dio/dio.dart';
import '../../../core/constants/api_endpoints.dart';

/// Sideview API Service
///
/// Purpose: Handle all API calls for sideview disease analysis
///
/// Endpoints:
/// - POST /api/drone/sideview: Analyze video (requires farmer_id, survey_id)
/// - POST /sideview/analyze: Analyze single image
///
/// Returns: Disease classification results with health status and confidence scores
///
/// Usage:
/// ```dart
/// final service = SideviewApiService();
///
/// // Analyze video
/// final result = await service.analyzeVideo(
///   videoFile: videoFile,
///   farmerId: 123,
///   surveyId: 456,
/// );
///
/// // Analyze image
/// final result = await service.analyzeImage(imageFile);
/// ```
class SideviewApiService {
  final Dio _dio;

  SideviewApiService() : _dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl));

  /// Analyze sideview video and get aggregated health results
  ///
  /// This endpoint processes video frame-by-frame and aggregates results by tree.
  /// Used in Drone Survey workflow for comprehensive analysis.
  ///
  /// Parameters:
  /// - [videoFile]: MP4/MOV video file (<100MB recommended)
  /// - [farmerId]: Farmer ID from FarmerService (required for tracking)
  /// - [surveyId]: Survey session ID (links to database)
  ///
  /// Returns: Map with total_trees, farmer_id, survey_id, and trees array
  /// Each tree contains parts (stem, bud, leaves) with health_status and confidence
  ///
  /// Throws: Exception with error message if API call fails
  Future<Map<String, dynamic>> analyzeVideo({
    required File videoFile,
    required int farmerId,
    required int surveyId,
  }) async {
    try {
      final formData = FormData.fromMap({
        'farmer_id': farmerId,
        'survey_id': surveyId,
        'file': await MultipartFile.fromFile(
          videoFile.path,
          filename: 'sideview.mp4',
        ),
      });

      final response = await _dio.post('/api/drone/sideview', data: formData);

      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to analyze video: ${e.message}');
    }
  }

  /// Analyze single image for quick disease check
  ///
  /// This endpoint analyzes a single image of tree parts.
  /// Used in Analyze Crop feature for quick diagnosis without survey tracking.
  ///
  /// Parameters:
  /// - [imageFile]: JPG/PNG image file
  ///
  /// Returns: Map with disease prediction, health status, and confidence
  ///
  /// Throws: Exception with error message if API call fails
  Future<Map<String, dynamic>> analyzeImage(File imageFile) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          imageFile.path,
          filename: 'image.jpg',
        ),
      });

      final response = await _dio.post('/sideview/analyze', data: formData);

      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception('Failed to analyze image: ${e.message}');
    }
  }
}

import 'dart:io';
import 'package:dio/dio.dart';
import '../models/farmer_model.dart';
import '../models/survey_model.dart';
import '../models/tree_model.dart';

/// Drone Survey API Client
/// Handles all backend communication for the Drone Survey module
class DroneApiClient {
  final Dio _dio;

  DroneApiClient({required String baseUrl})
      : _dio = Dio(BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        )) {
    _dio.interceptors
        .add(LogInterceptor(responseBody: true, requestBody: true));
  }

  // ============ FARMER ENDPOINTS ============

  /// POST /api/farmer/create
  Future<FarmerModel> createFarmer(String name, {String? phone}) async {
    final response = await _dio.post(
      '/api/farmer/create',
      data: {'name': name, 'phone': phone},
    );
    return FarmerModel.fromJson(response.data as Map<String, dynamic>);
  }

  /// GET /api/farmer/{farmer_id}
  Future<FarmerModel> getFarmer(int farmerId) async {
    final response = await _dio.get('/api/farmer/$farmerId');
    return FarmerModel.fromJson(response.data as Map<String, dynamic>);
  }

  /// GET /api/farmer/{farmer_id}/surveys
  Future<List<SurveyModel>> getFarmerSurveys(int farmerId) async {
    final response = await _dio.get('/api/farmer/$farmerId/surveys');
    return (response.data as List<dynamic>)
        .map((e) => SurveyModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ============ SURVEY ENDPOINTS ============

  /// POST /api/survey/start
  Future<SurveyModel> startSurvey(int farmerId, {String? landLocation}) async {
    final response = await _dio.post(
      '/api/survey/start',
      data: {'farmer_id': farmerId, 'land_location': landLocation},
    );
    return SurveyModel.fromJson(response.data as Map<String, dynamic>);
  }

  /// GET /api/survey/{survey_id}/trees
  Future<List<TreeModel>> getSurveyTrees(int surveyId) async {
    final response = await _dio.get('/api/survey/$surveyId/trees');
    final data = response.data as Map<String, dynamic>;
    return (data['trees'] as List<dynamic>)
        .map((e) => TreeModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// GET /api/survey/{survey_id}/report
  Future<Map<String, dynamic>> getSurveyReport(int surveyId) async {
    final response = await _dio.get('/api/survey/$surveyId/report');
    return response.data as Map<String, dynamic>;
  }

  // ============ DRONE ENDPOINTS ============

  /// POST /api/drone/topview
  /// Upload topview image for tree detection
  Future<Map<String, dynamic>> uploadTopview({
    required int farmerId,
    required int surveyId,
    required File imageFile,
    Function(int sent, int total)? onProgress,
  }) async {
    final fileName = imageFile.path.split(Platform.pathSeparator).last;
    final formData = FormData.fromMap({
      'farmer_id': farmerId.toString(),
      'survey_id': surveyId.toString(),
      'file': await MultipartFile.fromFile(imageFile.path, filename: fileName),
    });

    final response = await _dio.post(
      '/api/drone/topview',
      data: formData,
      onSendProgress: onProgress,
    );
    return response.data as Map<String, dynamic>;
  }

  /// POST /api/drone/sideview
  /// Upload sideview video for disease analysis
  Future<Map<String, dynamic>> uploadSideview({
    required int farmerId,
    required int surveyId,
    required File videoFile,
    Function(int sent, int total)? onProgress,
  }) async {
    final fileName = videoFile.path.split(Platform.pathSeparator).last;
    final formData = FormData.fromMap({
      'farmer_id': farmerId.toString(),
      'survey_id': surveyId.toString(),
      'file': await MultipartFile.fromFile(videoFile.path, filename: fileName),
    });

    final response = await _dio.post(
      '/api/drone/sideview',
      data: formData,
      onSendProgress: onProgress,
      options: Options(
        receiveTimeout:
            const Duration(minutes: 5), // Long timeout for video processing
      ),
    );
    return response.data as Map<String, dynamic>;
  }

  /// GET /api/drone/{farmer_id}/{survey_id}/image
  /// Get annotated image URL
  String getAnnotatedImageUrl(int farmerId, int surveyId) {
    return '${_dio.options.baseUrl}/api/drone/$farmerId/$surveyId/image';
  }

  /// GET /api/drone/{farmer_id}/{survey_id}/annotated-image
  /// Get annotated image metadata
  Future<Map<String, dynamic>> getAnnotatedImageInfo(
      int farmerId, int surveyId) async {
    final response =
        await _dio.get('/api/drone/$farmerId/$surveyId/annotated-image');
    return response.data as Map<String, dynamic>;
  }

  // ============ UTILITY METHODS ============

  /// GET /health
  Future<Map<String, dynamic>> healthCheck() async {
    final response = await _dio.get('/health');
    return response.data as Map<String, dynamic>;
  }

  /// Download image to local file
  Future<void> downloadImage(String url, String savePath,
      {Function(int, int)? onProgress}) async {
    await _dio.download(url, savePath, onReceiveProgress: onProgress);
  }
}

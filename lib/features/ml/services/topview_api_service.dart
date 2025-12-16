import 'dart:io';
import 'package:dio/dio.dart';
import '../../../core/constants/api_endpoints.dart';

/// TopView API Service for tree detection
class TopviewApiService {
  final Dio _dio;

  TopviewApiService()
    : _dio = Dio(
        BaseOptions(
          baseUrl: ApiEndpoints.baseUrl,
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      ) {
    _dio.interceptors.add(
      LogInterceptor(responseBody: true, requestBody: true),
    );
  }

  /// Detect trees in topview image
  /// Returns: {"count": 88, "centroids": [{"x1": ..., "cx": ..., "cy": ...}]}
  Future<Map<String, dynamic>> detectTrees(File imageFile) async {
    try {
      final fileName = imageFile.path.split(Platform.pathSeparator).last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
        ),
      });

      final response = await _dio.post('/topview/detect', data: formData);

      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Tree detection failed: $e');
    }
  }

  /// Get annotated image with detected trees marked
  /// Returns the image bytes
  Future<List<int>> getAnnotatedImage(File imageFile) async {
    try {
      final fileName = imageFile.path.split(Platform.pathSeparator).last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
        ),
      });

      final response = await _dio.post(
        '/topview/detect/image',
        data: formData,
        options: Options(responseType: ResponseType.bytes),
      );

      return response.data as List<int>;
    } catch (e) {
      throw Exception('Failed to get annotated image: $e');
    }
  }
}

import 'package:dio/dio.dart';
import '../../../core/constants/api_endpoints.dart';

class FarmerApiService {
  final Dio _dio;

  FarmerApiService() : _dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl));

  /// Create farmer on backend. Returns map with id, name, phone.
  Future<Map<String, dynamic>> createFarmer({
    required String name,
    String? phone,
  }) async {
    final payload = {"name": name, "phone": phone};
    final response = await _dio.post('/api/farmer/create', data: payload);
    return response.data as Map<String, dynamic>;
  }
}

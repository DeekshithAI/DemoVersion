import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:final_version/features/settings/services/farmer_service.dart';
import 'package:final_version/core/constants/api_endpoints.dart';

/// Service for interacting with the backend farmer API
///
/// Endpoints:
/// - POST /api/farmer/create: Register new farmer
/// - GET /api/farmer/{id}: Get farmer details
/// - GET /api/farmer/all: Get all farmers
///
/// Usage:
/// ```dart
/// // Register a new farmer
/// final farmer = await BackendFarmerService.registerFarmer(
///   name: "John Doe",
///   phone: "1234567890",
/// );
///
/// // Get farmer details
/// final farmer = await BackendFarmerService.getFarmerDetails(farmerId: 123);
/// ```
class BackendFarmerService {
  static final String baseUrl = ApiEndpoints.baseUrl;

  /// Register a new farmer with the backend
  ///
  /// Automatically saves the farmer_id to local storage using FarmerService
  ///
  /// Parameters:
  /// - [name]: Farmer's full name (required)
  /// - [phone]: Farmer's phone number (optional)
  ///
  /// Returns: Map with farmer details (id, name, phone, created_at)
  /// Throws: Exception if registration fails
  static Future<Map<String, dynamic>> registerFarmer({
    required String name,
    String? phone,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/farmer/create'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'phone': phone ?? ''}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Automatically save farmer data to local storage
        await FarmerService.setFarmerData(
          farmerId: data['id'],
          name: data['name'],
          phone: data['phone'] ?? '',
        );

        return data;
      } else {
        throw Exception('Failed to register farmer: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error registering farmer: $e');
    }
  }

  /// Get farmer details from backend by ID
  ///
  /// Parameters:
  /// - [farmerId]: The farmer's unique ID
  ///
  /// Returns: Map with farmer details (id, name, phone, created_at, total_surveys)
  /// Throws: Exception if farmer not found or request fails
  static Future<Map<String, dynamic>> getFarmerDetails({
    required int farmerId,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/farmer/$farmerId'),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else if (response.statusCode == 404) {
        throw Exception('Farmer not found');
      } else {
        throw Exception('Failed to get farmer details: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting farmer details: $e');
    }
  }

  /// Check if a farmer exists in the backend
  ///
  /// Parameters:
  /// - [farmerId]: The farmer's unique ID
  ///
  /// Returns: true if farmer exists, false otherwise
  static Future<bool> farmerExists({required int farmerId}) async {
    try {
      await getFarmerDetails(farmerId: farmerId);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Sync local farmer data with backend
  ///
  /// Checks if the locally stored farmer ID exists in the backend
  /// If not found, clears local data
  ///
  /// Returns: true if sync successful, false if local data was cleared
  static Future<bool> syncLocalWithBackend() async {
    final farmerId = await FarmerService.getFarmerId();

    if (farmerId == null) {
      return false;
    }

    final exists = await farmerExists(farmerId: farmerId);

    if (!exists) {
      // Clear invalid local data
      await FarmerService.clearFarmerData();
      return false;
    }

    return true;
  }
}

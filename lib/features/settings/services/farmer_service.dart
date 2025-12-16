import 'package:shared_preferences/shared_preferences.dart';

/// Farmer Service
///
/// Purpose: Manage farmer authentication and profile data
/// Storage: Uses SharedPreferences for local persistence
///
/// Key data stored:
/// - farmer_id: Unique identifier (required for all API calls)
/// - farmer_name: Display name
/// - farmer_phone: Contact number
///
/// Usage:
/// ```dart
/// // Check if logged in
/// final isLoggedIn = await FarmerService.isLoggedIn();
///
/// // Get farmer ID for API calls
/// final farmerId = await FarmerService.getFarmerId();
///
/// // Set farmer data after login
/// await FarmerService.setFarmerData(id: 123, name: "John", phone: "1234567890");
///
/// // Logout
/// await FarmerService.clearFarmerData();
/// ```
class FarmerService {
  // SharedPreferences keys
  static const String _farmerIdKey = 'farmer_id';
  static const String _farmerNameKey = 'farmer_name';
  static const String _farmerPhoneKey = 'farmer_phone';

  /// Get the current farmer ID
  static Future<int?> getFarmerId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_farmerIdKey);
  }

  /// Set the farmer ID
  static Future<bool> setFarmerId(int farmerId) async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.setInt(_farmerIdKey, farmerId);
  }

  /// Get farmer name
  static Future<String?> getFarmerName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_farmerNameKey);
  }

  /// Set farmer name
  static Future<bool> setFarmerName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.setString(_farmerNameKey, name);
  }

  /// Get farmer phone
  static Future<String?> getFarmerPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_farmerPhoneKey);
  }

  /// Set farmer phone
  static Future<bool> setFarmerPhone(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.setString(_farmerPhoneKey, phone);
  }

  /// Check if farmer is logged in (has farmer ID)
  static Future<bool> isLoggedIn() async {
    final farmerId = await getFarmerId();
    return farmerId != null && farmerId > 0;
  }

  /// Clear all farmer data (logout)
  static Future<bool> clearFarmerData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_farmerIdKey);
    await prefs.remove(_farmerNameKey);
    await prefs.remove(_farmerPhoneKey);
    return true;
  }

  /// Set all farmer data at once (login)
  static Future<bool> setFarmerData({
    required int farmerId,
    required String name,
    required String phone,
  }) async {
    await setFarmerId(farmerId);
    await setFarmerName(name);
    await setFarmerPhone(phone);
    return true;
  }
}

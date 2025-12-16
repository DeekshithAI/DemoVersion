import 'package:flutter/material.dart';
import 'dart:io';
import '../../../core/constants/api_endpoints.dart';
import '../models/survey_model.dart';
import '../models/tree_model.dart';
import '../models/farmer_model.dart';
import '../services/drone_api_client.dart';

class DroneSurveyProvider with ChangeNotifier {
  late final DroneApiClient _apiClient;

  DroneSurveyProvider() {
    _apiClient = DroneApiClient(baseUrl: ApiEndpoints.baseUrl);
  }

  // Current survey state
  SurveyModel? _currentSurvey;
  FarmerModel? _currentFarmer;
  List<TreeModel> _detectedTrees = [];
  bool _isLoading = false;
  String? _error;
  double _uploadProgress = 0.0;

  // Survey history
  List<SurveyModel> _surveyHistory = []; // Getters
  SurveyModel? get currentSurvey => _currentSurvey;
  FarmerModel? get currentFarmer => _currentFarmer;
  List<TreeModel> get detectedTrees => _detectedTrees;
  List<TreeModel> get currentTrees => _detectedTrees; // Alias for compatibility
  bool get isLoading => _isLoading;
  String? get error => _error;
  double get uploadProgress => _uploadProgress;
  List<SurveyModel> get surveyHistory => _surveyHistory;
  Map<String, dynamic>? _surveyReport;
  Map<String, dynamic>? get surveyReport => _surveyReport;
  String? _localSurveyRef;
  String? get localSurveyRef => _localSurveyRef;

  void setLocalSurveyRef(String ref) {
    _localSurveyRef = ref;
    notifyListeners();
  }

  // Create or get farmer
  Future<void> setFarmer(int farmerId) async {
    _setLoading(true);
    try {
      _currentFarmer = await _apiClient.getFarmer(farmerId);
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load farmer: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // Create new farmer
  Future<FarmerModel?> createFarmer(String name, {String? phone}) async {
    _setLoading(true);
    try {
      _currentFarmer = await _apiClient.createFarmer(name, phone: phone);
      _error = null;
      notifyListeners();
      return _currentFarmer;
    } catch (e) {
      _error = 'Failed to create farmer: $e';
      notifyListeners();
      return null;
    } finally {
      _setLoading(false);
    }
  }

  // Start new survey
  Future<void> startSurvey(int farmerId, {String? landLocation}) async {
    _setLoading(true);
    try {
      _currentSurvey = await _apiClient.startSurvey(
        farmerId,
        landLocation: landLocation,
      );
      _detectedTrees = [];
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to start survey: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // Upload and process topview image
  Future<Map<String, dynamic>> uploadTopviewImage(File imageFile) async {
    if (_currentSurvey == null || _currentFarmer == null) {
      _error = 'No active survey or farmer';
      notifyListeners();
      throw Exception('No active survey or farmer');
    }

    _setLoading(true);
    _uploadProgress = 0.0;
    notifyListeners();
    try {
      final res = await _apiClient.uploadTopview(
        farmerId: _currentFarmer!.id,
        surveyId: _currentSurvey!.id,
        imageFile: imageFile,
        onProgress: (sent, total) {
          _uploadProgress = sent / total;
          notifyListeners();
        },
      );

      // Load trees after upload
      _detectedTrees = await _apiClient.getSurveyTrees(_currentSurvey!.id);

      _error = null;
      _uploadProgress = 1.0;
      notifyListeners();
      return res as Map<String, dynamic>;
    } catch (e) {
      _error = 'Failed to upload topview image: $e';
      _uploadProgress = 0.0;
      notifyListeners();
      rethrow;
    } finally {
      _setLoading(false);
    }
  } // Upload and process sideview video

  Future<void> uploadSideviewVideo(File videoFile) async {
    if (_currentSurvey == null || _currentFarmer == null) {
      _error = 'No active survey or farmer';
      notifyListeners();
      return;
    }

    _setLoading(true);
    try {
      await _apiClient.uploadSideview(
        farmerId: _currentFarmer!.id,
        surveyId: _currentSurvey!.id,
        videoFile: videoFile,
      );

      // Reload trees after sideview analysis
      _detectedTrees = await _apiClient.getSurveyTrees(_currentSurvey!.id);

      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to upload sideview video: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // Get survey report
  Future<Map<String, dynamic>?> getSurveyReport() async {
    if (_currentSurvey == null) {
      _error = 'No active survey';
      notifyListeners();
      return null;
    }

    _setLoading(true);
    try {
      _surveyReport = await _apiClient.getSurveyReport(_currentSurvey!.id);
      _error = null;
      notifyListeners();
      return _surveyReport;
    } catch (e) {
      _error = 'Failed to get survey report: $e';
      notifyListeners();
      return null;
    } finally {
      _setLoading(false);
    }
  }

  // Load survey report (alias for compatibility)
  Future<void> loadSurveyReport(int surveyId) async {
    _setLoading(true);
    try {
      _surveyReport = await _apiClient.getSurveyReport(surveyId);
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load survey report: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // Create or load farmer (compatibility method)
  Future<void> createOrLoadFarmer(String name, {String? phone}) async {
    await createFarmer(name, phone: phone);
  }

  // Start new survey (compatibility method)
  Future<void> startNewSurvey({String? landLocation}) async {
    if (_currentFarmer == null) {
      _error = 'No farmer selected';
      notifyListeners();
      return;
    }
    await startSurvey(_currentFarmer!.id, landLocation: landLocation);
  } // Load survey history for current farmer

  Future<void> loadSurveyHistory() async {
    if (_currentFarmer == null) {
      _error = 'No farmer selected';
      notifyListeners();
      return;
    }

    _setLoading(true);
    try {
      _surveyHistory = await _apiClient.getFarmerSurveys(_currentFarmer!.id);
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load survey history: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // Load survey trees
  Future<void> loadSurveyTrees(int surveyId) async {
    _setLoading(true);
    try {
      _detectedTrees = await _apiClient.getSurveyTrees(surveyId);
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load survey trees: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // Get annotated image URL
  String? getAnnotatedImageUrl() {
    if (_currentSurvey == null || _currentFarmer == null) return null;
    return _apiClient.getAnnotatedImageUrl(
      _currentFarmer!.id,
      _currentSurvey!.id,
    );
  }

  // Reset current survey
  void resetSurvey() {
    _currentSurvey = null;
    _detectedTrees = [];
    _error = null;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Helper method to set loading state
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}

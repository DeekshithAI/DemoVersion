// Survey Model
class SurveyModel {
  final int id;
  final int farmerId;
  final String? landLocation;
  final int? totalTrees;
  final String? topviewImagePath;
  final DateTime createdAt;

  SurveyModel({
    required this.id,
    required this.farmerId,
    this.landLocation,
    this.totalTrees,
    this.topviewImagePath,
    required this.createdAt,
  });

  factory SurveyModel.fromJson(Map<String, dynamic> json) {
    return SurveyModel(
      id: json['survey_id'] ?? json['id'] as int,
      farmerId: json['farmer_id'] as int,
      landLocation: json['land_location'] as String?,
      totalTrees: json['total_trees'] as int?,
      topviewImagePath:
          json['topview_image'] ?? json['topview_image_path'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'farmer_id': farmerId,
      'land_location': landLocation,
      'total_trees': totalTrees,
      'topview_image_path': topviewImagePath,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

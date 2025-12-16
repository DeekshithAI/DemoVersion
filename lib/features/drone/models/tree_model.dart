import 'tree_part_model.dart';

// Tree Model
class TreeModel {
  final int id;
  final int treeNumber;
  final String? finalStatus; // healthy, unhealthy, critical
  final double? finalHealthPercentage;
  final bool criticalAlert;
  final int? cx; // centroid x
  final int? cy; // centroid y
  final List<TreePartModel> parts;
  final DateTime createdAt;

  TreeModel({
    required this.id,
    required this.treeNumber,
    this.finalStatus,
    this.finalHealthPercentage,
    required this.criticalAlert,
    this.cx,
    this.cy,
    required this.parts,
    required this.createdAt,
  });

  factory TreeModel.fromJson(Map<String, dynamic> json) {
    return TreeModel(
      id: json['tree_id'] ?? json['id'] as int,
      treeNumber: json['tree_number'] as int,
      finalStatus: json['final_status'] as String?,
      finalHealthPercentage: json['final_health_percentage'] != null
          ? (json['final_health_percentage'] as num).toDouble()
          : null,
      criticalAlert: json['critical_alert'] as bool? ?? false,
      cx: json['cx'] as int?,
      cy: json['cy'] as int?,
      parts: (json['parts'] as List<dynamic>?)
              ?.map((e) => TreePartModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tree_id': id,
      'tree_number': treeNumber,
      'final_status': finalStatus,
      'final_health_percentage': finalHealthPercentage,
      'critical_alert': criticalAlert,
      'cx': cx,
      'cy': cy,
      'parts': parts.map((e) => e.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  String get statusDisplay {
    if (criticalAlert) return 'Critical';
    return finalStatus?.toUpperCase() ?? 'UNKNOWN';
  }

  bool get isHealthy => finalStatus?.toLowerCase() == 'healthy';
  bool get isUnhealthy => finalStatus?.toLowerCase() == 'unhealthy';
  bool get isCritical =>
      finalStatus?.toLowerCase() == 'critical' || criticalAlert;
}

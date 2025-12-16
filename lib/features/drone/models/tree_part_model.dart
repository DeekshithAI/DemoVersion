// Tree Part Model
class TreePartModel {
  final String partName; // stem, bud, leaves
  final String status; // healthy, unhealthy, critical, bud_rot, etc.
  final double confidence;
  final Map<String, dynamic>? extra;
  final DateTime? timestamp;

  TreePartModel({
    required this.partName,
    required this.status,
    required this.confidence,
    this.extra,
    this.timestamp,
  });

  factory TreePartModel.fromJson(Map<String, dynamic> json) {
    return TreePartModel(
      partName: json['part_name'] as String,
      status: json['status'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      extra: json['extra'] as Map<String, dynamic>?,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'part_name': partName,
      'status': status,
      'confidence': confidence,
      if (extra != null) 'extra': extra,
      if (timestamp != null) 'timestamp': timestamp!.toIso8601String(),
    };
  }

  bool get isHealthy => status.toLowerCase() == 'healthy';
  bool get isCritical =>
      status.toLowerCase() == 'critical' ||
      ['bud_rot', 'stem_bleeding', 'bud_root_dropping']
          .contains(status.toLowerCase());
}

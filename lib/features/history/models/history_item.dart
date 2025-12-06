class HistoryItem {
  final int? id;
  final String imagePath;
  final double score;
  final String label;
  final String recommendationSummary;
  final DateTime createdAt;
  final String? part;
  final String? status;
  final double? partConfidence;
  final double? statusConfidence;

  HistoryItem({
    this.id,
    required this.imagePath,
    required this.score,
    required this.label,
    required this.recommendationSummary,
    required this.createdAt,
    this.part,
    this.status,
    this.partConfidence,
    this.statusConfidence,
  });

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'image_path': imagePath,
      'score': score,
      'label': label,
      'recommendation_summary': recommendationSummary,
      'created_at': createdAt.toIso8601String(),
      'part': part,
      'status': status,
      'part_confidence': partConfidence,
      'status_confidence': statusConfidence,
    };
  }

  static HistoryItem fromMap(Map<String, Object?> map) {
    return HistoryItem(
      id: map['id'] as int?,
      imagePath: map['image_path'] as String,
      score: (map['score'] as num).toDouble(),
      label: map['label'] as String,
      recommendationSummary: map['recommendation_summary'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      part: map['part'] as String?,
      status: map['status'] as String?,
      partConfidence: map['part_confidence'] != null
          ? (map['part_confidence'] as num).toDouble()
          : null,
      statusConfidence: map['status_confidence'] != null
          ? (map['status_confidence'] as num).toDouble()
          : null,
    );
  }
}



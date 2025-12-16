// Farmer Model
class FarmerModel {
  final int id;
  final String name;
  final String? phone;
  final DateTime createdAt;

  FarmerModel({
    required this.id,
    required this.name,
    this.phone,
    required this.createdAt,
  });

  factory FarmerModel.fromJson(Map<String, dynamic> json) {
    return FarmerModel(
      id: json['id'] as int,
      name: json['name'] as String,
      phone: json['phone'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

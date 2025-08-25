// frontend/lib/models/benefit.dart
class Benefit {
  final int id;
  final String name;
  final String description;
  final String? icon;
  final bool isActive;
  final DateTime createdAt;

  Benefit({
    required this.id,
    required this.name,
    required this.description,
    this.icon,
    required this.isActive,
    required this.createdAt,
  });

  factory Benefit.fromJson(Map<String, dynamic> json) {
    return Benefit(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String,
      icon: json['icon'] as String?,
      isActive: json['isActive'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
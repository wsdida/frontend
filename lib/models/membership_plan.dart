// frontend/lib/models/membership_plan.dart
import 'benefit.dart';

class MembershipPlan {
  final int id;
  final String name;
  final String code;
  final String description;
  final double price;
  final int durationDays;
  final bool isActive;
  final int sortOrder;
  final List<Benefit> benefits;
  final DateTime createdAt;

  MembershipPlan({
    required this.id,
    required this.name,
    required this.code,
    required this.description,
    required this.price,
    required this.durationDays,
    required this.isActive,
    required this.sortOrder,
    required this.benefits,
    required this.createdAt,
  });

  factory MembershipPlan.fromJson(Map<String, dynamic> json) {
    return MembershipPlan(
      id: json['id'] as int,
      name: json['name'] as String,
      code: json['code'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      durationDays: json['durationDays'] as int,
      isActive: json['isActive'] as bool,
      sortOrder: json['sortOrder'] as int,
      benefits: (json['benefits'] as List?)
          ?.map((item) => Benefit.fromJson(item as Map<String, dynamic>))
          .toList() ?? [],
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'description': description,
      'price': price,
      'durationDays': durationDays,
      'isActive': isActive,
      'sortOrder': sortOrder,
      'benefits': benefits.map((e) => e.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
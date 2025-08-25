// frontend/lib/models/membership_status.dart
import 'membership_plan.dart';
import 'benefit.dart';

class MembershipStatus {
  final int userId;
  final MembershipPlan? currentPlan;
  final DateTime? expiryDate;
  final bool isActive;
  final List<Benefit> benefits;
  final int daysRemaining;

  MembershipStatus({
    required this.userId,
    this.currentPlan,
    this.expiryDate,
    required this.isActive,
    required this.benefits,
    required this.daysRemaining,
  });

  factory MembershipStatus.fromJson(Map<String, dynamic> json) {
    return MembershipStatus(
      userId: json['userId'] as int,
      currentPlan: json['currentPlan'] != null
          ? MembershipPlan.fromJson(json['currentPlan'] as Map<String, dynamic>)
          : null,
      expiryDate: json['expiryDate'] != null
          ? DateTime.parse(json['expiryDate'] as String)
          : null,
      isActive: json['isActive'] as bool,
      benefits: (json['benefits'] as List?)
          ?.map((item) => Benefit.fromJson(item as Map<String, dynamic>))
          .toList() ?? [],
      daysRemaining: json['daysRemaining'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'currentPlan': currentPlan?.toJson(),
      'expiryDate': expiryDate?.toIso8601String(),
      'isActive': isActive,
      'benefits': benefits.map((e) => e.toJson()).toList(),
      'daysRemaining': daysRemaining,
    };
  }
}
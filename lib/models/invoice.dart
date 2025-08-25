// frontend/lib/models/invoice.dart
import 'membership_plan.dart';

class Invoice {
  final int id;
  final int userId;
  final String orderId;
  final MembershipPlan plan;
  final double amount;
  final String status;
  final String paymentMethod;
  final DateTime? paymentDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  Invoice({
    required this.id,
    required this.userId,
    required this.orderId,
    required this.plan,
    required this.amount,
    required this.status,
    required this.paymentMethod,
    this.paymentDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Invoice.fromJson(Map<String, dynamic> json) {
    return Invoice(
      id: json['id'] as int,
      userId: json['userId'] as int,
      orderId: json['orderId'] as String,
      plan: MembershipPlan.fromJson(json['plan'] as Map<String, dynamic>),
      amount: (json['amount'] as num).toDouble(),
      status: json['status'] as String,
      paymentMethod: json['paymentMethod'] as String,
      paymentDate: json['paymentDate'] != null
          ? DateTime.parse(json['paymentDate'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'orderId': orderId,
      'plan': plan.toJson(),
      'amount': amount,
      'status': status,
      'paymentMethod': paymentMethod,
      'paymentDate': paymentDate?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
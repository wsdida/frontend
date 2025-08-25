// frontend/lib/models/upgrade_result.dart
class UpgradeResult {
  final String orderId;
  final String paymentUrl;
  final String paymentMethod;
  final String status;
  final String message;

  UpgradeResult({
    required this.orderId,
    required this.paymentUrl,
    required this.paymentMethod,
    required this.status,
    required this.message,
  });

  factory UpgradeResult.fromJson(Map<String, dynamic> json) {
    return UpgradeResult(
      orderId: json['orderId'] as String,
      paymentUrl: json['paymentUrl'] as String,
      paymentMethod: json['paymentMethod'] as String,
      status: json['status'] as String,
      message: json['message'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'paymentUrl': paymentUrl,
      'paymentMethod': paymentMethod,
      'status': status,
      'message': message,
    };
  }
}
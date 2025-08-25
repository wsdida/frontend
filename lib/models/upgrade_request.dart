// frontend/lib/models/upgrade_request.dart
class UpgradeRequest {
  final int planId;
  final String paymentMethod;
  final String? returnUrl;
  final String? cancelUrl;

  UpgradeRequest({
    required this.planId,
    this.paymentMethod = 'alipay',
    this.returnUrl,
    this.cancelUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'planId': planId,
      'paymentMethod': paymentMethod,
      'returnUrl': returnUrl,
      'cancelUrl': cancelUrl,
    };
  }
}
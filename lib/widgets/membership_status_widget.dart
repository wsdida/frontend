// frontend/lib/widgets/membership_status_widget.dart
import 'package:flutter/material.dart';
import '../models/membership_status.dart';
import '../utils/time_utils.dart';

class MembershipStatusWidget extends StatelessWidget {
  final MembershipStatus status;

  const MembershipStatusWidget({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '会员状态',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: status.isActive
                        ? (status.daysRemaining > 0
                        ? Colors.green.withOpacity(0.1)
                        : Colors.orange.withOpacity(0.1))
                        : Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status.isActive
                        ? (status.daysRemaining > 0
                        ? '有效期内'
                        : '即将到期')
                        : '未激活',
                    style: TextStyle(
                      color: status.isActive
                          ? (status.daysRemaining > 0 ? Colors.green : Colors.orange)
                          : Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            if (status.currentPlan != null) ...[
              // 当前计划信息
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      status.currentPlan!.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (status.expiryDate != null)
                      Text(
                        '到期时间: ${TimeUtils.formatDateTime(status.expiryDate!)}',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    if (status.daysRemaining > 0)
                      Text(
                        '剩余天数: ${status.daysRemaining}天',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 权益列表
              const Text(
                '会员权益',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              ...status.benefits.map((benefit) => _buildBenefitItem(benefit)).toList(),
            ] else ...[
              // 未开通会员
              Center(
                child: Column(
                  children: [
                    const Icon(
                      Icons.card_membership,
                      size: 48,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      '您还没有开通会员',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBenefitItem(benefit) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle,
            color: Colors.green,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              benefit.name,
              style: const TextStyle(
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
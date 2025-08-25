// frontend/lib/screens/membership/membership_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/membership_provider.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/membership_plan_card.dart';
import '../../widgets/membership_status_widget.dart';

class MembershipScreen extends StatefulWidget {
  const MembershipScreen({super.key});

  @override
  State<MembershipScreen> createState() => _MembershipScreenState();
}

class _MembershipScreenState extends State<MembershipScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final membershipProvider = Provider.of<MembershipProvider>(context, listen: false);
      membershipProvider.refreshAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: '会员中心',
        showBackButton: true,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          final membershipProvider = Provider.of<MembershipProvider>(context, listen: false);
          await membershipProvider.refreshAll();
        },
        child: Consumer<MembershipProvider>(
          builder: (context, membershipProvider, child) {
            if (membershipProvider.isLoadingPlans || membershipProvider.isLoadingStatus) {
              return const Center(child: CircularProgressIndicator());
            }

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // 会员状态
                if (membershipProvider.membershipStatus != null)
                  MembershipStatusWidget(
                    status: membershipProvider.membershipStatus!,
                  ),

                const SizedBox(height: 24),

                // 会员计划标题
                const Text(
                  '选择会员计划',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                // 会员计划列表
                if (membershipProvider.plans.isEmpty)
                  const Center(
                    child: Text('暂无会员计划'),
                  )
                else
                  Column(
                    children: membershipProvider.plans.map((plan) {
                      final currentPlan = membershipProvider.membershipStatus?.currentPlan;
                      final isSelected = currentPlan?.id == plan.id;

                      return MembershipPlanCard(
                        plan: plan,
                        isSelected: isSelected,
                        onUpgrade: isSelected
                            ? null
                            : () => _upgradeMembership(plan.id),
                      );
                    }).toList(),
                  ),

                const SizedBox(height: 24),

                // 发票记录
                _buildInvoiceSection(membershipProvider),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildInvoiceSection(MembershipProvider membershipProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '购买记录',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        if (membershipProvider.isLoadingInvoices)
          const Center(child: CircularProgressIndicator())
        else if (membershipProvider.invoices == null ||
            membershipProvider.invoices!.content.isEmpty)
          Center(
            child: Column(
              children: [
                const Icon(Icons.receipt, size: 48, color: Colors.grey),
                const SizedBox(height: 16),
                const Text('暂无购买记录'),
              ],
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: membershipProvider.invoices!.content.length,
            itemBuilder: (context, index) {
              final invoice = membershipProvider.invoices!.content[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(invoice.plan.name),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('¥${invoice.amount.toStringAsFixed(2)}'),
                      Text(
                        invoice.createdAt.toString().substring(0, 10),
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(invoice.status),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      _getStatusText(invoice.status),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'failed':
        return Colors.red;
      case 'refunded':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return '已支付';
      case 'pending':
        return '待支付';
      case 'failed':
        return '失败';
      case 'refunded':
        return '已退款';
      default:
        return status;
    }
  }

  void _upgradeMembership(int planId) {
    final membershipProvider = Provider.of<MembershipProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('确认升级'),
          content: const Text('您确定要升级到此会员计划吗？'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                // 这里应该跳转到支付页面
                // 实际项目中需要对接支付SDK
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('支付功能待实现')),
                );
              },
              child: const Text('确认'),
            ),
          ],
        );
      },
    );
  }
}
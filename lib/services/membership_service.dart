// frontend/lib/services/membership_service.dart
import 'package:dio/dio.dart';
import '../models/membership_plan.dart';
import '../models/membership_status.dart';
import '../models/upgrade_request.dart';
import '../models/upgrade_result.dart';
import '../models/benefit.dart';
import '../models/invoice.dart';
import '../models/pagination.dart';
import '../utils/network_utils.dart';
import 'api_service.dart';

class MembershipService {
  final ApiService _apiService;

  MembershipService(this._apiService);

  Future<List<MembershipPlan>> getPlans() async {
    try {
      final response = await NetworkUtils.get('/membership/plans');
      return (response.data as List)
          .map((item) => MembershipPlan.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '获取会员计划失败');
    }
  }

  Future<MembershipStatus> getMembershipStatus() async {
    try {
      final response = await NetworkUtils.get('/membership/status');
      return MembershipStatus.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '获取会员状态失败');
    }
  }

  Future<UpgradeResult> upgradeMembership(UpgradeRequest request) async {
    try {
      final response = await NetworkUtils.post(
        '/membership/upgrade',
        data: request.toJson(),
      );
      return UpgradeResult.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '升级会员失败');
    }
  }

  Future<List<Benefit>> getBenefits() async {
    try {
      final response = await NetworkUtils.get('/membership/benefits');
      return (response.data as List)
          .map((item) => Benefit.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '获取权益失败');
    }
  }

  Future<Pagination<Invoice>> getInvoices({
    int page = 0,
    int size = 10,
  }) async {
    try {
      final response = await NetworkUtils.get('/membership/invoices', queryParameters: {
        'page': page,
        'size': size,
      });
      return Pagination.fromJson(response.data, Invoice.fromJson);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '获取发票失败');
    }
  }

  Future<List<Benefit>> getPlanBenefits(int planId) async {
    try {
      final response = await NetworkUtils.get('/membership/plans/$planId/benefits');
      return (response.data as List)
          .map((item) => Benefit.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '获取计划权益失败');
    }
  }
}
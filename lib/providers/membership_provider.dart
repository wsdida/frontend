// frontend/lib/providers/membership_provider.dart
import 'package:flutter/material.dart';
import '../models/membership_plan.dart';
import '../models/membership_status.dart';
import '../models/upgrade_request.dart';
import '../models/upgrade_result.dart';
import '../models/benefit.dart';
import '../models/invoice.dart';
import '../models/pagination.dart';
import '../services/membership_service.dart';
import '../services/api_service.dart';

class MembershipProvider extends ChangeNotifier {
  final MembershipService _membershipService;

  // 会员计划
  List<MembershipPlan> _plans = [];
  bool _isLoadingPlans = false;

  // 会员状态
  MembershipStatus? _membershipStatus;
  bool _isLoadingStatus = false;

  // 权益
  List<Benefit> _benefits = [];
  bool _isLoadingBenefits = false;

  // 发票
  Pagination<Invoice>? _invoices;
  bool _isLoadingInvoices = false;

  // 升级状态
  bool _isUpgrading = false;
  String? _upgradeError;

  MembershipProvider() : _membershipService = MembershipService(ApiService()) {
    loadPlans();
    loadBenefits();
  }

  // Getters
  List<MembershipPlan> get plans => _plans;
  bool get isLoadingPlans => _isLoadingPlans;

  MembershipStatus? get membershipStatus => _membershipStatus;
  bool get isLoadingStatus => _isLoadingStatus;

  List<Benefit> get benefits => _benefits;
  bool get isLoadingBenefits => _isLoadingBenefits;

  Pagination<Invoice>? get invoices => _invoices;
  bool get isLoadingInvoices => _isLoadingInvoices;

  bool get isUpgrading => _isUpgrading;
  String? get upgradeError => _upgradeError;

  // 加载会员计划
  Future<void> loadPlans() async {
    if (_isLoadingPlans) return;

    _isLoadingPlans = true;
    notifyListeners();

    try {
      final plans = await _membershipService.getPlans();
      _plans = plans;
    } catch (e) {
      debugPrint('加载会员计划失败: $e');
    } finally {
      _isLoadingPlans = false;
      notifyListeners();
    }
  }

  // 加载会员状态
  Future<void> loadMembershipStatus() async {
    if (_isLoadingStatus) return;

    _isLoadingStatus = true;
    notifyListeners();

    try {
      final status = await _membershipService.getMembershipStatus();
      _membershipStatus = status;
    } catch (e) {
      debugPrint('加载会员状态失败: $e');
    } finally {
      _isLoadingStatus = false;
      notifyListeners();
    }
  }

  // 加载权益
  Future<void> loadBenefits() async {
    if (_isLoadingBenefits) return;

    _isLoadingBenefits = true;
    notifyListeners();

    try {
      final benefits = await _membershipService.getBenefits();
      _benefits = benefits;
    } catch (e) {
      debugPrint('加载权益失败: $e');
    } finally {
      _isLoadingBenefits = false;
      notifyListeners();
    }
  }

  // 加载发票
  Future<void> loadInvoices({int page = 0, int size = 10}) async {
    if (_isLoadingInvoices) return;

    _isLoadingInvoices = true;
    notifyListeners();

    try {
      final invoices = await _membershipService.getInvoices(
        page: page,
        size: size,
      );
      _invoices = invoices;
    } catch (e) {
      debugPrint('加载发票失败: $e');
    } finally {
      _isLoadingInvoices = false;
      notifyListeners();
    }
  }

  // 升级会员
  Future<UpgradeResult?> upgradeMembership(UpgradeRequest request) async {
    if (_isUpgrading) return null;

    _isUpgrading = true;
    _upgradeError = null;
    notifyListeners();

    try {
      final result = await _membershipService.upgradeMembership(request);
      return result;
    } catch (e) {
      _upgradeError = e.toString();
      debugPrint('升级会员失败: $e');
      return null;
    } finally {
      _isUpgrading = false;
      notifyListeners();
    }
  }

  // 刷新所有数据
  Future<void> refreshAll() async {
    await Future.wait([
      loadPlans(),
      loadMembershipStatus(),
      loadBenefits(),
    ]);
  }

  // 获取计划权益
  Future<List<Benefit>> getPlanBenefits(int planId) async {
    try {
      return await _membershipService.getPlanBenefits(planId);
    } catch (e) {
      debugPrint('获取计划权益失败: $e');
      return [];
    }
  }
}
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../auth/provider/auth_provider.dart';

class PlanDistributionItem {
  final String planName;
  final int companyCount;
  PlanDistributionItem({required this.planName, required this.companyCount});
  factory PlanDistributionItem.fromJson(Map<String, dynamic> json) =>
      PlanDistributionItem(planName: json['plan_name'] as String, companyCount: json['company_count'] as int);
}

class GrowthPoint {
  final String month; // 'YYYY-MM'
  final int count;
  GrowthPoint({required this.month, required this.count});
  factory GrowthPoint.fromJson(Map<String, dynamic> json) =>
      GrowthPoint(month: json['month'] as String, count: json['count'] as int);
}

class StatusBreakdownItem {
  final String status;
  final int count;
  StatusBreakdownItem({required this.status, required this.count});
  factory StatusBreakdownItem.fromJson(Map<String, dynamic> json) =>
      StatusBreakdownItem(status: json['status'] as String, count: json['count'] as int);
}

class AnalyticsState {
  final bool isLoading;
  final String? errorMessage;
  final double mrr;
  final List<PlanDistributionItem> planDistribution;
  final List<GrowthPoint> companyGrowth;
  final List<GrowthPoint> employeeGrowth;
  final List<StatusBreakdownItem> statusBreakdown;

  const AnalyticsState({
    this.isLoading = false,
    this.errorMessage,
    this.mrr = 0,
    this.planDistribution = const [],
    this.companyGrowth = const [],
    this.employeeGrowth = const [],
    this.statusBreakdown = const [],
  });

  AnalyticsState copyWith({
    bool? isLoading,
    String? errorMessage,
    double? mrr,
    List<PlanDistributionItem>? planDistribution,
    List<GrowthPoint>? companyGrowth,
    List<GrowthPoint>? employeeGrowth,
    List<StatusBreakdownItem>? statusBreakdown,
  }) {
    return AnalyticsState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      mrr: mrr ?? this.mrr,
      planDistribution: planDistribution ?? this.planDistribution,
      companyGrowth: companyGrowth ?? this.companyGrowth,
      employeeGrowth: employeeGrowth ?? this.employeeGrowth,
      statusBreakdown: statusBreakdown ?? this.statusBreakdown,
    );
  }
}

class AnalyticsNotifier extends StateNotifier<AnalyticsState> {
  AnalyticsNotifier(this._ref) : super(const AnalyticsState());
  final Ref _ref;

  Future<void> fetchAnalytics() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final dio = _ref.read(apiClientProvider).dio;
      final response = await dio.get('/platform/analytics');
      state = state.copyWith(
        isLoading: false,
        mrr: (response.data['mrr'] as num).toDouble(),
        planDistribution: (response.data['planDistribution'] as List)
            .map((j) => PlanDistributionItem.fromJson(j as Map<String, dynamic>))
            .toList(),
        companyGrowth: (response.data['companyGrowth'] as List)
            .map((j) => GrowthPoint.fromJson(j as Map<String, dynamic>))
            .toList(),
        employeeGrowth: (response.data['employeeGrowth'] as List)
            .map((j) => GrowthPoint.fromJson(j as Map<String, dynamic>))
            .toList(),
        statusBreakdown: (response.data['statusBreakdown'] as List)
            .map((j) => StatusBreakdownItem.fromJson(j as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      final msg = e.response?.data is Map && e.response?.data['error'] != null ? e.response!.data['error'] as String : 'Could not reach the server';
      state = state.copyWith(isLoading: false, errorMessage: msg);
    }
  }
}

final analyticsProvider = StateNotifierProvider<AnalyticsNotifier, AnalyticsState>((ref) {
  return AnalyticsNotifier(ref);
});
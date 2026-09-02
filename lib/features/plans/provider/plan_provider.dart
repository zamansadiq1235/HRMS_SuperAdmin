import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../auth/provider/auth_provider.dart';

class Plan {
  final String id;
  final String name;
  final double priceMonthly;
  final int employeeLimit;

  Plan({required this.id, required this.name, required this.priceMonthly, required this.employeeLimit});

  factory Plan.fromJson(Map<String, dynamic> json) => Plan(
        id: json['id'] as String,
        name: json['name'] as String,
        priceMonthly: (json['price_monthly'] as num).toDouble(),
        employeeLimit: json['employee_limit'] as int,
      );
}

class PlansState {
  final bool isLoading;
  final String? errorMessage;
  final List<Plan> plans;

  const PlansState({this.isLoading = false, this.errorMessage, this.plans = const []});

  PlansState copyWith({bool? isLoading, String? errorMessage, List<Plan>? plans}) {
    return PlansState(isLoading: isLoading ?? this.isLoading, errorMessage: errorMessage, plans: plans ?? this.plans);
  }
}

class PlansNotifier extends StateNotifier<PlansState> {
  PlansNotifier(this._ref) : super(const PlansState());
  final Ref _ref;

  Future<void> fetchPlans() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final dio = _ref.read(apiClientProvider).dio;
      final response = await dio.get('/platform/plans');
      final list = (response.data['plans'] as List).map((j) => Plan.fromJson(j as Map<String, dynamic>)).toList();
      state = state.copyWith(isLoading: false, plans: list);
    } on DioException catch (e) {
      final msg = e.response?.data is Map && e.response?.data['error'] != null ? e.response!.data['error'] as String : 'Could not reach the server';
      state = state.copyWith(isLoading: false, errorMessage: msg);
    }
  }

  Future<String?> assignPlan(String companyId, String planId) async {
    try {
      final dio = _ref.read(apiClientProvider).dio;
      await dio.post('/platform/plans/companies/$companyId/subscription', data: {'planId': planId});
      return null;
    } on DioException catch (e) {
      return e.response?.data is Map && e.response?.data['error'] != null ? e.response!.data['error'] as String : 'Could not reach the server';
    }
  }
}

final plansProvider = StateNotifierProvider<PlansNotifier, PlansState>((ref) {
  return PlansNotifier(ref);
});
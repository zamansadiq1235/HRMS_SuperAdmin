import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../auth/provider/auth_provider.dart';

class PlatformStats {
  final int totalCompanies;
  final int totalEmployees;
  final int activeSubscriptions;
  final int openSupportTickets;

  PlatformStats({
    required this.totalCompanies,
    required this.totalEmployees,
    required this.activeSubscriptions,
    required this.openSupportTickets,
  });

  factory PlatformStats.fromJson(Map<String, dynamic> json) => PlatformStats(
        totalCompanies: json['totalCompanies'] as int? ?? 0,
        totalEmployees: json['totalEmployees'] as int? ?? 0,
        activeSubscriptions: json['activeSubscriptions'] as int? ?? 0,
        openSupportTickets: json['openSupportTickets'] as int? ?? 0,
      );
}

class RecentCompany {
  final String id;
  final String name;
  final String status;
  final String createdAt;

  RecentCompany({required this.id, required this.name, required this.status, required this.createdAt});

  factory RecentCompany.fromJson(Map<String, dynamic> json) => RecentCompany(
        id: json['id'] as String,
        name: json['name'] as String,
        status: json['status'] as String,
        createdAt: json['created_at'] as String,
      );
}

class PlatformDashboardState {
  final bool isLoading;
  final String? errorMessage;
  final PlatformStats? stats;
  final List<RecentCompany> recentCompanies;

  const PlatformDashboardState({this.isLoading = false, this.errorMessage, this.stats, this.recentCompanies = const []});

  PlatformDashboardState copyWith({bool? isLoading, String? errorMessage, PlatformStats? stats, List<RecentCompany>? recentCompanies}) {
    return PlatformDashboardState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      stats: stats ?? this.stats,
      recentCompanies: recentCompanies ?? this.recentCompanies,
    );
  }
}

class PlatformDashboardNotifier extends StateNotifier<PlatformDashboardState> {
  PlatformDashboardNotifier(this._ref) : super(const PlatformDashboardState());
  final Ref _ref;

  Future<void> fetchOverview() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final dio = _ref.read(apiClientProvider).dio;
      final response = await dio.get('/platform/dashboard/overview');
      state = state.copyWith(
        isLoading: false,
        stats: PlatformStats.fromJson(response.data['stats'] as Map<String, dynamic>),
        recentCompanies: (response.data['recentCompanies'] as List)
            .map((j) => RecentCompany.fromJson(j as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      final msg = e.response?.data is Map && e.response?.data['error'] != null
          ? e.response!.data['error'] as String
          : 'Could not reach the server';
      state = state.copyWith(isLoading: false, errorMessage: msg);
    }
  }
}

final platformDashboardProvider = StateNotifierProvider<PlatformDashboardNotifier, PlatformDashboardState>((ref) {
  return PlatformDashboardNotifier(ref);
});
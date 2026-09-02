import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../auth/provider/auth_provider.dart';

class AuditLogEntry {
  final String id;
  final String action;
  final String? entity;
  final String? actorName;
  final String? companyName;
  final String createdAt;

  AuditLogEntry({
    required this.id,
    required this.action,
    this.entity,
    this.actorName,
    this.companyName,
    required this.createdAt,
  });

  factory AuditLogEntry.fromJson(Map<String, dynamic> json) => AuditLogEntry(
        id: json['id'] as String,
        action: json['action'] as String,
        entity: json['entity'] as String?,
        actorName: json['actor_name'] as String?,
        companyName: json['company_name'] as String?,
        createdAt: json['created_at'] as String,
      );
}

class AuditLogsState {
  final bool isLoading;
  final String? errorMessage;
  final List<AuditLogEntry> logs;

  const AuditLogsState({this.isLoading = false, this.errorMessage, this.logs = const []});

  AuditLogsState copyWith({bool? isLoading, String? errorMessage, List<AuditLogEntry>? logs}) {
    return AuditLogsState(isLoading: isLoading ?? this.isLoading, errorMessage: errorMessage, logs: logs ?? this.logs);
  }
}

class AuditLogsNotifier extends StateNotifier<AuditLogsState> {
  AuditLogsNotifier(this._ref) : super(const AuditLogsState());
  final Ref _ref;

  Future<void> fetchLogs({String? actionFilter}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final dio = _ref.read(apiClientProvider).dio;
      final response = await dio.get('/audit-logs', queryParameters: {
        if (actionFilter != null && actionFilter.isNotEmpty) 'action': actionFilter,
      });
      final list = (response.data['logs'] as List).map((j) => AuditLogEntry.fromJson(j as Map<String, dynamic>)).toList();
      state = state.copyWith(isLoading: false, logs: list);
    } on DioException catch (e) {
      final msg = e.response?.data is Map && e.response?.data['error'] != null ? e.response!.data['error'] as String : 'Could not reach the server';
      state = state.copyWith(isLoading: false, errorMessage: msg);
    }
  }
}

final auditLogsProvider = StateNotifierProvider<AuditLogsNotifier, AuditLogsState>((ref) {
  return AuditLogsNotifier(ref);
});
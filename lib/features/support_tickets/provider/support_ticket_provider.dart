import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../auth/provider/auth_provider.dart';

class PlatformTicket {
  final String id;
  final String subject;
  final String? description;
  final String status;
  final String companyName;
  final String raisedByName;
  final String createdAt;

  PlatformTicket({
    required this.id,
    required this.subject,
    this.description,
    required this.status,
    required this.companyName,
    required this.raisedByName,
    required this.createdAt,
  });

  factory PlatformTicket.fromJson(Map<String, dynamic> json) => PlatformTicket(
        id: json['id'] as String,
        subject: json['subject'] as String,
        description: json['description'] as String?,
        status: json['status'] as String,
        companyName: json['company_name'] as String? ?? '—',
        raisedByName: json['raised_by_name'] as String? ?? '—',
        createdAt: json['created_at'] as String,
      );
}

class SupportTicketsState {
  final bool isLoading;
  final String? errorMessage;
  final List<PlatformTicket> tickets;

  const SupportTicketsState({this.isLoading = false, this.errorMessage, this.tickets = const []});

  SupportTicketsState copyWith({bool? isLoading, String? errorMessage, List<PlatformTicket>? tickets}) {
    return SupportTicketsState(isLoading: isLoading ?? this.isLoading, errorMessage: errorMessage, tickets: tickets ?? this.tickets);
  }
}

class SupportTicketsNotifier extends StateNotifier<SupportTicketsState> {
  SupportTicketsNotifier(this._ref) : super(const SupportTicketsState());
  final Ref _ref;

  Future<void> fetchTickets() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final dio = _ref.read(apiClientProvider).dio;
      final response = await dio.get('/support-tickets');
      final list = (response.data['tickets'] as List).map((j) => PlatformTicket.fromJson(j as Map<String, dynamic>)).toList();
      state = state.copyWith(isLoading: false, tickets: list);
    } on DioException catch (e) {
      final msg = e.response?.data is Map && e.response?.data['error'] != null ? e.response!.data['error'] as String : 'Could not reach the server';
      state = state.copyWith(isLoading: false, errorMessage: msg);
    }
  }

  Future<void> updateStatus(String id, String status) async {
    try {
      final dio = _ref.read(apiClientProvider).dio;
      await dio.patch('/support-tickets/$id/status', data: {'status': status});
      await fetchTickets();
    } on DioException catch (e) {
      state = state.copyWith(errorMessage: e.response?.data is Map ? e.response!.data['error'] as String? : null);
    }
  }
}

final supportTicketsProvider = StateNotifierProvider<SupportTicketsNotifier, SupportTicketsState>((ref) {
  return SupportTicketsNotifier(ref);
});
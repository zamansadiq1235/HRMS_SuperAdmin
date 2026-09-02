import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../auth/provider/auth_provider.dart';

class FeatureFlag {
  final String id;
  final String key;
  final String? description;
  final bool isEnabled;

  FeatureFlag({required this.id, required this.key, this.description, required this.isEnabled});

  factory FeatureFlag.fromJson(Map<String, dynamic> json) => FeatureFlag(
        id: json['id'] as String,
        key: json['key'] as String,
        description: json['description'] as String?,
        isEnabled: json['is_enabled_globally'] as bool? ?? false,
      );
}

class FeatureFlagsState {
  final bool isLoading;
  final String? errorMessage;
  final List<FeatureFlag> flags;

  const FeatureFlagsState({this.isLoading = false, this.errorMessage, this.flags = const []});

  FeatureFlagsState copyWith({bool? isLoading, String? errorMessage, List<FeatureFlag>? flags}) {
    return FeatureFlagsState(isLoading: isLoading ?? this.isLoading, errorMessage: errorMessage, flags: flags ?? this.flags);
  }
}

class FeatureFlagsNotifier extends StateNotifier<FeatureFlagsState> {
  FeatureFlagsNotifier(this._ref) : super(const FeatureFlagsState());
  final Ref _ref;

  Future<void> fetchFlags() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final dio = _ref.read(apiClientProvider).dio;
      final response = await dio.get('/platform/feature-flags');
      final list = (response.data['featureFlags'] as List).map((j) => FeatureFlag.fromJson(j as Map<String, dynamic>)).toList();
      state = state.copyWith(isLoading: false, flags: list);
    } on DioException catch (e) {
      final msg = e.response?.data is Map && e.response?.data['error'] != null ? e.response!.data['error'] as String : 'Could not reach the server';
      state = state.copyWith(isLoading: false, errorMessage: msg);
    }
  }

  Future<String?> createFlag(String key, String? description) async {
    try {
      final dio = _ref.read(apiClientProvider).dio;
      await dio.post('/platform/feature-flags', data: {'key': key, if (description != null && description.isNotEmpty) 'description': description});
      await fetchFlags();
      return null;
    } on DioException catch (e) {
      return e.response?.data is Map && e.response?.data['error'] != null ? e.response!.data['error'] as String : 'Could not reach the server';
    }
  }

  Future<void> toggleFlag(String id, bool isEnabled) async {
    try {
      final dio = _ref.read(apiClientProvider).dio;
      await dio.patch('/platform/feature-flags/$id/toggle', data: {'isEnabled': isEnabled});
      await fetchFlags();
    } on DioException catch (e) {
      state = state.copyWith(errorMessage: e.response?.data is Map ? e.response!.data['error'] as String? : null);
    }
  }

  Future<void> deleteFlag(String id) async {
    try {
      final dio = _ref.read(apiClientProvider).dio;
      await dio.delete('/platform/feature-flags/$id');
      await fetchFlags();
    } on DioException catch (e) {
      state = state.copyWith(errorMessage: e.response?.data is Map ? e.response!.data['error'] as String? : null);
    }
  }
}

final featureFlagsProvider = StateNotifierProvider<FeatureFlagsNotifier, FeatureFlagsState>((ref) {
  return FeatureFlagsNotifier(ref);
});
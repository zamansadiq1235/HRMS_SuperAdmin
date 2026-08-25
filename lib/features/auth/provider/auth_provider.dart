import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hrms_ownerside/core/api/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kAccessTokenKey = 'owner_auth_access_token';
const _kRefreshTokenKey = 'owner_auth_refresh_token';

class AuthUser {
  final String id;
  final String role;
  AuthUser({required this.id, required this.role});
}

class AuthState {
  final bool isLoading;
  final bool isRestoring;
  final String? errorMessage;
  final AuthUser? user;
  final String? accessToken;

  const AuthState({this.isLoading = false, this.isRestoring = true, this.errorMessage, this.user, this.accessToken});

  bool get isAuthenticated => user != null && accessToken != null;
  bool get isPlatformOwner => user?.role == 'platform_owner';

  AuthState copyWith({bool? isLoading, bool? isRestoring, String? errorMessage, AuthUser? user, String? accessToken}) {
    return AuthState(
      isLoading: isLoading ?? false,
      isRestoring: isRestoring ?? this.isRestoring,
      errorMessage: errorMessage,
      user: user ?? this.user,
      accessToken: accessToken ?? this.accessToken,
    );
  }
}

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._apiClient) : super(const AuthState()) {
    _restoreSession();
  }

  final ApiClient _apiClient;

  Future<void> _restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedRefreshToken = prefs.getString(_kRefreshTokenKey);
      if (savedRefreshToken == null) {
        state = state.copyWith(isRestoring: false);
        return;
      }
      final response = await _apiClient.dio.post('/auth/refresh', data: {'refreshToken': savedRefreshToken});
      final newAccessToken = response.data['accessToken'] as String;
      final newRefreshToken = response.data['refreshToken'] as String;
      final userFromToken = _decodeUserFromJwt(newAccessToken);

      await _persistTokens(newAccessToken, newRefreshToken);
      _apiClient.setAccessToken(newAccessToken);
      state = AuthState(isRestoring: false, accessToken: newAccessToken, user: userFromToken);
    } catch (_) {
      await _clearPersistedTokens();
      state = state.copyWith(isRestoring: false);
    }
  }

  AuthUser? _decodeUserFromJwt(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      final json = _base64UrlDecode(parts[1]);
      return AuthUser(id: json['sub'] as String, role: json['role'] as String);
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> _base64UrlDecode(String input) {
    var output = input.replaceAll('-', '+').replaceAll('_', '/');
    switch (output.length % 4) {
      case 2: output += '=='; break;
      case 3: output += '='; break;
    }
    return jsonDecode(utf8.decode(base64Decode(output))) as Map<String, dynamic>;
  }

  Future<void> _persistTokens(String accessToken, String refreshToken) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kAccessTokenKey, accessToken);
    await prefs.setString(_kRefreshTokenKey, refreshToken);
  }

  Future<void> _clearPersistedTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kAccessTokenKey);
    await prefs.remove(_kRefreshTokenKey);
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final response = await _apiClient.dio.post('/auth/login', data: {'email': email, 'password': password});
      final data = response.data as Map<String, dynamic>;
      final accessToken = data['accessToken'] as String;
      final refreshToken = data['refreshToken'] as String;
      final userJson = data['user'] as Map<String, dynamic>;
      final role = userJson['role'] as String;

      if (role != 'platform_owner') {
        state = AuthState(isLoading: false, isRestoring: false, errorMessage: 'This account is not a platform owner account.');
        return;
      }

      await _persistTokens(accessToken, refreshToken);
      _apiClient.setAccessToken(accessToken);
      state = AuthState(
        isLoading: false,
        isRestoring: false,
        accessToken: accessToken,
        user: AuthUser(id: userJson['id'] as String, role: role),
      );
    } on DioException catch (e) {
      final serverMessage = e.response?.data is Map ? (e.response?.data['error'] as String?) : null;
      state = AuthState(isLoading: false, isRestoring: false, errorMessage: serverMessage ?? 'Could not reach the server.');
    } catch (e) {
      state = AuthState(isLoading: false, isRestoring: false, errorMessage: 'Unexpected error: $e');
    }
  }

  Future<void> logout() async {
    await _clearPersistedTokens();
    _apiClient.setAccessToken(null);
    state = const AuthState(isRestoring: false);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(apiClientProvider));
});
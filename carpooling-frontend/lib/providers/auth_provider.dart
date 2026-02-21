import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carpooling_frontend/core/api/api_client.dart';
import 'package:carpooling_frontend/core/api/api_endpoints.dart';
import 'package:carpooling_frontend/core/storage/token_storage.dart';
import 'package:carpooling_frontend/models/user_model.dart';

// ─── Auth State ──────────────────────────────────────────────────────────────

class AuthState {
  final String? accessToken;
  final UserModel? user;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.accessToken,
    this.user,
    this.isLoading = false,
    this.error,
  });

  bool get isAuthenticated => accessToken != null;

  AuthState copyWith({
    String? accessToken,
    UserModel? user,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      accessToken: accessToken ?? this.accessToken,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  final _api = ApiClient.instance;

  Future<void> requestOtp(String phone) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _api.post(ApiEndpoints.requestOtp, data: {'phone': phone});
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _errorMsg(e));
      rethrow;
    }
  }

  Future<bool> verifyOtp(String phone, String code) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _api.post(
        ApiEndpoints.verifyOtp,
        data: {'phone': phone, 'code': code},
      );
      final data = response.data as Map<String, dynamic>;
      final access = data['access'] as String;
      final refresh = data['refresh'] as String;

      await TokenStorage.instance.saveTokens(access: access, refresh: refresh);

      // Fetch user profile
      final meResponse = await _api.get(ApiEndpoints.me);
      final user = UserModel.fromJson(meResponse.data as Map<String, dynamic>);

      state = AuthState(accessToken: access, user: user, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _errorMsg(e));
      return false;
    }
  }

  Future<void> loadUser() async {
    try {
      final hasToken = await TokenStorage.instance.hasTokens();
      if (!hasToken) return;

      final response = await _api.get(ApiEndpoints.me);
      final user = UserModel.fromJson(response.data as Map<String, dynamic>);
      final token = await TokenStorage.instance.getAccessToken();
      state = AuthState(accessToken: token, user: user);
    } catch (_) {
      // Token invalid — clear
      await TokenStorage.instance.clearTokens();
    }
  }

  Future<void> logout() async {
    await TokenStorage.instance.clearTokens();
    state = const AuthState();
  }

  String _errorMsg(Object e) => e.toString().replaceAll('DioException', '').trim();
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);

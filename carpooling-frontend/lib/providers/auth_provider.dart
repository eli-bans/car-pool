import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carpooling_frontend/core/api/api_client.dart';
import 'package:carpooling_frontend/core/api/api_endpoints.dart';
import 'package:carpooling_frontend/core/notifications/fcm_service.dart';
import 'package:carpooling_frontend/core/storage/token_storage.dart';
import 'package:carpooling_frontend/models/user_model.dart';

// ─── Auth State ──────────────────────────────────────────────────────────────

class AuthState {
  final String? accessToken;
  final UserModel? user;
  final bool isLoading;
  final String? error;
  final bool isDemoMode;

  const AuthState({
    this.accessToken,
    this.user,
    this.isLoading = false,
    this.error,
    this.isDemoMode = false,
  });

  bool get isAuthenticated => accessToken != null;

  AuthState copyWith({
    String? accessToken,
    UserModel? user,
    bool? isLoading,
    String? error,
    bool? isDemoMode,
  }) {
    return AuthState(
      accessToken: accessToken ?? this.accessToken,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isDemoMode: isDemoMode ?? this.isDemoMode,
    );
  }
}

UserModel get _demoUser => const UserModel(
      id: 'demo',
      phone: '+233000000000',
      fullName: 'Demo User',
      profilePicture: null,
      ratingAverage: 5.0,
      ratingCount: 0,
    );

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

      // Register FCM token now that the user is authenticated
      FcmService.instance.initialize().catchError((_) {});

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

      final isDemo = await TokenStorage.instance.isDemoMode();
      if (isDemo) {
        state = AuthState(accessToken: 'demo', user: _demoUser, isDemoMode: true);
        return;
      }

      final response = await _api.get(ApiEndpoints.me);
      final user = UserModel.fromJson(response.data as Map<String, dynamic>);
      final token = await TokenStorage.instance.getAccessToken();
      state = AuthState(accessToken: token, user: user);

      // Re-register FCM token on every app launch (token may have rotated)
      FcmService.instance.initialize().catchError((_) {});
    } catch (_) {
      // Token invalid — clear
      await TokenStorage.instance.clearTokens();
    }
  }

  Future<void> loginAsDemo() async {
    await TokenStorage.instance.saveTokens(access: 'demo', refresh: 'demo');
    state = AuthState(accessToken: 'demo', user: _demoUser, isDemoMode: true);
  }

  Future<void> logout() async {
    // Deregister FCM token so this device stops receiving notifications
    await FcmService.instance.deregisterToken();
    await TokenStorage.instance.clearTokens();
    state = const AuthState();
  }

  String _errorMsg(Object e) {
    if (e is DioException) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        return 'Cannot reach server. Use "Try demo" or start the backend.';
      }
    }
    return e.toString().replaceAll('DioException', '').trim();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:carpooling_frontend/core/api/api_endpoints.dart';
import 'package:carpooling_frontend/core/storage/token_storage.dart';

class ApiClient {
  ApiClient._() {
    _dio = _createDio();
    _addInterceptors();
  }

  static final ApiClient instance = ApiClient._();

  late final Dio _dio;
  late final Dio _refreshDio; // Separate Dio instance without auth interceptor (for token refresh)

  Dio get dio => _dio;

  Dio _createDio() {
    final baseUrl = dotenv.env['API_BASE_URL'] ?? 'http://localhost:8000';
    return Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
  }

  void _addInterceptors() {
    _refreshDio = Dio(dio.options);

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await TokenStorage.instance.getAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            final refreshed = await _tryRefreshToken();
            if (refreshed) {
              // Retry original request
              final token = await TokenStorage.instance.getAccessToken();
              final options = error.requestOptions;
              options.headers['Authorization'] = 'Bearer $token';
              try {
                final response = await dio.fetch(options);
                return handler.resolve(response);
              } catch (e) {
                return handler.reject(error);
              }
            } else {
              await TokenStorage.instance.clearTokens();
              return handler.reject(error);
            }
          }
          return handler.next(error);
        },
      ),
    );
  }

  Future<bool> _tryRefreshToken() async {
    try {
      final refresh = await TokenStorage.instance.getRefreshToken();
      if (refresh == null) return false;

      final response = await _refreshDio.post(
        ApiEndpoints.refreshToken,
        data: {'refresh': refresh},
      );
      final newAccess = response.data['access'] as String?;
      if (newAccess != null) {
        await TokenStorage.instance.saveAccessToken(newAccess);
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  // ─── Convenience methods ─────────────────────────────────────────────

  Future<Response<T>> get<T>(String path, {Map<String, dynamic>? queryParams}) =>
      _dio.get<T>(path, queryParameters: queryParams);

  Future<Response<T>> post<T>(String path, {dynamic data}) =>
      _dio.post<T>(path, data: data);

  Future<Response<T>> patch<T>(String path, {dynamic data}) =>
      _dio.patch<T>(path, data: data);

  Future<Response<T>> delete<T>(String path) => _dio.delete<T>(path);
}

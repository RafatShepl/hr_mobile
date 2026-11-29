import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/api.dart';

/// Singleton Dio client with JWT auth + automatic refresh.
class ApiClient {
  ApiClient._() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: ApiConfig.connectTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      headers: {'Accept': 'application/json'},
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: 'access_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (e, handler) async {
        // Auto-refresh on 401
        if (e.response?.statusCode == 401 && !_isRefreshing) {
          final refreshed = await _refreshToken();
          if (refreshed) {
            // Retry the original request with the new token
            final req = e.requestOptions;
            req.headers['Authorization'] = 'Bearer ${await _storage.read(key: 'access_token')}';
            try {
              final resp = await _dio.fetch(req);
              return handler.resolve(resp);
            } catch (_) {
              return handler.next(e);
            }
          }
        }
        handler.next(e);
      },
    ));
  }

  static final ApiClient instance = ApiClient._();
  late final Dio _dio;
  final _storage = const FlutterSecureStorage();
  bool _isRefreshing = false;

  Dio get dio => _dio;

  Future<bool> _refreshToken() async {
    _isRefreshing = true;
    try {
      final refresh = await _storage.read(key: 'refresh_token');
      if (refresh == null) return false;
      final resp = await Dio(BaseOptions(baseUrl: ApiConfig.baseUrl)).post(
        ApiConfig.refresh,
        data: {'refresh': refresh},
      );
      await _storage.write(key: 'access_token', value: resp.data['access']);
      if (resp.data['refresh'] != null) {
        await _storage.write(key: 'refresh_token', value: resp.data['refresh']);
      }
      return true;
    } catch (_) {
      return false;
    } finally {
      _isRefreshing = false;
    }
  }

  Future<void> setTokens({required String access, required String refresh}) async {
    await _storage.write(key: 'access_token', value: access);
    await _storage.write(key: 'refresh_token', value: refresh);
  }

  Future<void> clearTokens() async {
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
  }

  Future<String?> get accessToken => _storage.read(key: 'access_token');
}

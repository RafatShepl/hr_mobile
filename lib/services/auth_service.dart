import '../config/api.dart';
import '../models/user.dart';
import 'api_client.dart';

class AuthService {
  final _api = ApiClient.instance;

  Future<AppUser> login(String email, String password) async {
    final resp = await _api.dio.post(ApiConfig.login, data: {
      'email': email,
      'password': password,
    });
    await _api.setTokens(
      access: resp.data['access'],
      refresh: resp.data['refresh'],
    );
    return await me();
  }

  Future<AppUser> me() async {
    final resp = await _api.dio.get(ApiConfig.me);
    return AppUser.fromJson(resp.data);
  }

  Future<Map<String, dynamic>> meRaw() async {
    final resp = await _api.dio.get(ApiConfig.me);
    return Map<String, dynamic>.from(resp.data);
  }

  /// Update the current user's personal fields (PATCH /api/me/).
  Future<Map<String, dynamic>> updateMe(Map<String, dynamic> data) async {
    final resp = await _api.dio.patch(ApiConfig.me, data: data);
    return Map<String, dynamic>.from(resp.data);
  }

  Future<void> logout() async {
    await _api.clearTokens();
  }
}

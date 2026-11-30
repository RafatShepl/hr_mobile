import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final _service = AuthService();
  final _api = ApiClient.instance;

  bool _isLoading = true;
  AppUser? _user;
  Map<String, dynamic>? _employee;
  String? _error;

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  AppUser? get user => _user;
  Map<String, dynamic>? get employee => _employee;
  String? get error => _error;

  /// Load any persisted token and try to fetch the current user.
  Future<void> init() async {
    final token = await _api.accessToken;
    if (token == null) {
      _isLoading = false;
      notifyListeners();
      return;
    }
    try {
      final raw = await _service.meRaw();
      _user = AppUser.fromJson(raw);
      _employee = raw['employee'] is Map ? Map<String, dynamic>.from(raw['employee']) : null;
    } catch (_) {
      await _api.clearTokens();
      _user = null;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _user = await _service.login(email, password);
      // Reload with employee info
      final raw = await _service.meRaw();
      _user = AppUser.fromJson(raw);
      _employee = raw['employee'] is Map ? Map<String, dynamic>.from(raw['employee']) : null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'بيانات الدخول غير صحيحة';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update personal fields and refresh local user state.
  Future<bool> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? email,
    String? password,
  }) async {
    _error = null;
    final data = <String, dynamic>{};
    if (firstName != null) data['first_name'] = firstName;
    if (lastName != null) data['last_name'] = lastName;
    if (phone != null) data['phone'] = phone;
    if (email != null) data['email'] = email;
    if (password != null && password.isNotEmpty) data['password'] = password;
    if (data.isEmpty) return true;

    try {
      final raw = await _service.updateMe(data);
      _user = AppUser.fromJson(raw);
      _employee = raw['employee'] is Map ? Map<String, dynamic>.from(raw['employee']) : _employee;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'تعذر حفظ البيانات';
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _service.logout();
    _user = null;
    _employee = null;
    notifyListeners();
  }
}

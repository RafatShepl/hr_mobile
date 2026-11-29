import 'package:flutter/foundation.dart';

/// API endpoint configuration.
///
/// On the web (Chrome) we use localhost.
/// On the Android emulator we use 10.0.2.2 which routes to the host machine.
/// On a physical device replace `_androidEmulator` with the machine's LAN IP.
class ApiConfig {
  static const String _web = 'http://192.168.10.147:8080';
  static const String _androidEmulator = 'http://10.0.2.2:8000';
  // static const String _physicalDevice = 'http://192.168.1.10:8000';

  static String get baseUrl {
    if (kIsWeb) return _web;
    return _androidEmulator;
  }

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Endpoints
  static const String login = '/api/auth/login/';
  static const String refresh = '/api/auth/refresh/';
  static const String me = '/api/me/';

  static const String departments = '/api/departments/';
  static const String employees = '/api/employees/';

  static const String attendance = '/api/attendance/';
  static const String checkIn = '/api/attendance/check_in/';
  static const String checkOut = '/api/attendance/check_out/';
  static const String attendanceToday = '/api/attendance/today/';

  static const String locations = '/api/locations/';
  static const String locationsBulk = '/api/locations/bulk_upload/';

  static const String tasks = '/api/tasks/';
  static const String tasksMyToday = '/api/tasks/my_today/';

  static const String leaveTypes = '/api/leave-types/';
  static const String leaveRequests = '/api/leave-requests/';
  static const String leaveBalances = '/api/leave-balances/';

  static const String conversations = '/api/conversations/';

  // Payroll
  static const String payslips = '/api/payslips/';
  static const String myPayslip = '/api/payslips/my/';
  static const String salaryComponents = '/api/salary-components/';

  // Documents
  static const String documents = '/api/documents/';
  static const String documentCategories = '/api/document-categories/';
  static const String documentRequests = '/api/document-requests/';

  // Notifications
  static const String notifications = '/api/notifications/';

  // Tracking
  static const String locationLogs = '/api/location-logs/';
  static const String geofences = '/api/geofences/';
}


/// Jitsi Meet — voice/video call configuration.
class JitsiConfig {
  // Public Jitsi server (works immediately, free, but limited customization).
  // Replace with your self-hosted instance for full control:
  //   static const String domain = 'jitsi.your-company.com';
  static const String domain = 'meet.jit.si';

  /// Anvil-namespaced room prefix to avoid collisions with random users on the
  /// public Jitsi server.
  static const String roomPrefix = 'AnvilHR';
}


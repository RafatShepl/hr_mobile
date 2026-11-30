import 'package:dio/dio.dart';

import '../config/api.dart';
import '../models/attendance.dart';
import '../models/work_location.dart';
import '../utils/geo.dart';
import 'api_client.dart';

class AttendanceService {
  final _api = ApiClient.instance;

  Future<Attendance?> today() async {
    final resp = await _api.dio.get(ApiConfig.attendanceToday);
    if (resp.data == null) return null;
    return Attendance.fromJson(resp.data);
  }

  Future<List<WorkLocation>> workLocations() async {
    final resp = await _api.dio.get(ApiConfig.workLocations);
    final data = resp.data;
    final List raw;
    if (data is Map && data['results'] is List) {
      raw = data['results'] as List;
    } else if (data is List) {
      raw = data;
    } else {
      raw = const [];
    }
    return raw
        .whereType<Map>()
        .map((e) => WorkLocation.fromJson(Map<String, dynamic>.from(e)))
        .where((w) => w.isActive)
        .toList();
  }

  Future<Attendance> checkIn({
    required double latitude,
    required double longitude,
    required String deviceId,
    String? wifiSsid,
    String? wifiBssid,
    String? selfiePath,
    int? locationId,
  }) async {
    final form = FormData.fromMap({
      // Full Decimal(20,15) precision — never truncate place/punch coords.
      'latitude': coordPayload(latitude),
      'longitude': coordPayload(longitude),
      'device_id': deviceId,
      if (wifiSsid != null && wifiSsid.isNotEmpty) 'wifi_ssid': wifiSsid,
      if (wifiBssid != null && wifiBssid.isNotEmpty) 'wifi_bssid': wifiBssid,
      if (locationId != null) 'location_id': locationId,
      if (selfiePath != null) 'selfie': await MultipartFile.fromFile(selfiePath),
    });
    final resp = await _api.dio.post(ApiConfig.checkIn, data: form);
    return Attendance.fromJson(resp.data);
  }

  Future<Attendance> checkOut({
    required double latitude,
    required double longitude,
    required String deviceId,
    String? wifiSsid,
    String? wifiBssid,
    String? selfiePath,
  }) async {
    final form = FormData.fromMap({
      'latitude': coordPayload(latitude),
      'longitude': coordPayload(longitude),
      'device_id': deviceId,
      if (wifiSsid != null && wifiSsid.isNotEmpty) 'wifi_ssid': wifiSsid,
      if (wifiBssid != null && wifiBssid.isNotEmpty) 'wifi_bssid': wifiBssid,
      if (selfiePath != null) 'selfie': await MultipartFile.fromFile(selfiePath),
    });
    final resp = await _api.dio.post(ApiConfig.checkOut, data: form);
    return Attendance.fromJson(resp.data);
  }
}

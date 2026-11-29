import 'package:dio/dio.dart';

import '../config/api.dart';
import '../models/attendance.dart';
import 'api_client.dart';

class AttendanceService {
  final _api = ApiClient.instance;

  Future<Attendance?> today() async {
    final resp = await _api.dio.get(ApiConfig.attendanceToday);
    if (resp.data == null) return null;
    return Attendance.fromJson(resp.data);
  }

  Future<Attendance> checkIn({
    required double latitude,
    required double longitude,
    String? selfiePath,
    int? locationId,
  }) async {
    final form = FormData.fromMap({
      'latitude': latitude,
      'longitude': longitude,
      if (locationId != null) 'location_id': locationId,
      if (selfiePath != null) 'selfie': await MultipartFile.fromFile(selfiePath),
    });
    final resp = await _api.dio.post(ApiConfig.checkIn, data: form);
    return Attendance.fromJson(resp.data);
  }

  Future<Attendance> checkOut({
    required double latitude,
    required double longitude,
    String? selfiePath,
  }) async {
    final form = FormData.fromMap({
      'latitude': latitude,
      'longitude': longitude,
      if (selfiePath != null) 'selfie': await MultipartFile.fromFile(selfiePath),
    });
    final resp = await _api.dio.post(ApiConfig.checkOut, data: form);
    return Attendance.fromJson(resp.data);
  }
}

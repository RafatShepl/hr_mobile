import 'package:dio/dio.dart';

import '../config/api.dart';
import '../models/leave.dart';
import 'api_client.dart';

class LeaveService {
  final _dio = ApiClient.instance.dio;

  Future<List<LeaveType>> getTypes() async {
    final r = await _dio.get(ApiConfig.leaveTypes);
    final list = (r.data is List ? r.data : r.data['results']) as List;
    return list.map((e) => LeaveType.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<List<LeaveBalance>> getBalances() async {
    final r = await _dio.get(ApiConfig.leaveBalances);
    final list = (r.data is List ? r.data : r.data['results']) as List;
    return list.map((e) => LeaveBalance.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<List<LeaveRequest>> getRequests({String? status}) async {
    final r = await _dio.get(ApiConfig.leaveRequests, queryParameters: {
      if (status != null) 'status': status,
    });
    final list = (r.data is List ? r.data : r.data['results']) as List;
    return list.map((e) => LeaveRequest.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  /// Required: leave_type, start_date, end_date, reason.
  /// Optional: attachment (required by API when leave type needs it).
  /// employee + days_count are set by the server.
  Future<LeaveRequest> createRequest({
    required int leaveTypeId,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
    String? attachmentPath,
  }) async {
    final form = FormData.fromMap({
      'leave_type': leaveTypeId,
      'start_date': _fmt(startDate),
      'end_date': _fmt(endDate),
      'reason': reason,
      if (attachmentPath != null && attachmentPath.isNotEmpty)
        'attachment': await MultipartFile.fromFile(attachmentPath),
    });
    final r = await _dio.post(ApiConfig.leaveRequests, data: form);
    return LeaveRequest.fromJson(Map<String, dynamic>.from(r.data));
  }

  Future<void> cancelRequest(int id) async {
    await _dio.delete('${ApiConfig.leaveRequests}$id/');
  }

  String _fmt(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

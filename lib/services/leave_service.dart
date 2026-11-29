import '../config/api.dart';
import '../models/leave.dart';
import 'api_client.dart';

class LeaveService {
  final _dio = ApiClient.instance.dio;

  Future<List<LeaveType>> getTypes() async {
    final r = await _dio.get(ApiConfig.leaveTypes);
    final list = (r.data is List ? r.data : r.data['results']) as List;
    return list.map((e) => LeaveType.fromJson(e)).toList();
  }

  Future<List<LeaveBalance>> getBalances() async {
    final r = await _dio.get(ApiConfig.leaveBalances);
    final list = (r.data is List ? r.data : r.data['results']) as List;
    return list.map((e) => LeaveBalance.fromJson(e)).toList();
  }

  Future<List<LeaveRequest>> getRequests({String? status}) async {
    final r = await _dio.get(ApiConfig.leaveRequests, queryParameters: {
      if (status != null) 'status': status,
    });
    final list = (r.data is List ? r.data : r.data['results']) as List;
    return list.map((e) => LeaveRequest.fromJson(e)).toList();
  }

  Future<LeaveRequest> createRequest({
    required int leaveTypeId,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) async {
    final r = await _dio.post(ApiConfig.leaveRequests, data: {
      'leave_type': leaveTypeId,
      'start_date': _fmt(startDate),
      'end_date': _fmt(endDate),
      'reason': reason,
    });
    return LeaveRequest.fromJson(r.data);
  }

  Future<void> cancelRequest(int id) async {
    await _dio.delete('${ApiConfig.leaveRequests}$id/');
  }

  String _fmt(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

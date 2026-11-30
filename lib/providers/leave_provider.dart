import 'package:flutter/foundation.dart';

import '../models/leave.dart';
import '../services/leave_service.dart';

class LeaveProvider extends ChangeNotifier {
  final _service = LeaveService();

  List<LeaveType> types = [];
  List<LeaveBalance> balances = [];
  List<LeaveRequest> requests = [];
  bool isLoading = false;
  String? error;

  Future<void> loadAll() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _service.getTypes(),
        _service.getBalances(),
        _service.getRequests(),
      ]);
      types = results[0] as List<LeaveType>;
      balances = results[1] as List<LeaveBalance>;
      requests = results[2] as List<LeaveRequest>;
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> submit({
    required int leaveTypeId,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
    String? attachmentPath,
  }) async {
    try {
      error = null;
      final req = await _service.createRequest(
        leaveTypeId: leaveTypeId,
        startDate: startDate,
        endDate: endDate,
        reason: reason,
        attachmentPath: attachmentPath,
      );
      requests.insert(0, req);
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> cancel(int id) async {
    try {
      await _service.cancelRequest(id);
      requests.removeWhere((r) => r.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  List<LeaveRequest> get pending => requests.where((r) => r.isPending).toList();
  List<LeaveRequest> get approved => requests.where((r) => r.isApproved).toList();
}

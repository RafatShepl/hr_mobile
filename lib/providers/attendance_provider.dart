import 'package:flutter/foundation.dart';

import '../models/attendance.dart';
import '../services/attendance_service.dart';

class AttendanceProvider extends ChangeNotifier {
  final _service = AttendanceService();

  Attendance? _today;
  bool _loading = false;

  Attendance? get today => _today;
  bool get loading => _loading;
  bool get isCheckedIn => _today?.isCheckedIn ?? false;
  bool get isCheckedOut => _today?.isCheckedOut ?? false;

  Future<void> loadToday() async {
    _loading = true;
    notifyListeners();
    try {
      _today = await _service.today();
    } catch (_) {}
    _loading = false;
    notifyListeners();
  }

  Future<void> checkIn({required double lat, required double lng, String? selfiePath}) async {
    
    _today = await _service.checkIn(latitude: lat, longitude: lng, selfiePath: selfiePath);
    notifyListeners();
  }

  Future<void> checkOut({required double lat, required double lng, String? selfiePath}) async {
    _today = await _service.checkOut(latitude: lat, longitude: lng, selfiePath: selfiePath);
    notifyListeners();
  }
}

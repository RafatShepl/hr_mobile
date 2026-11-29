import 'package:flutter/foundation.dart';

import '../models/payslip.dart';
import '../services/payroll_service.dart';

class PayrollProvider extends ChangeNotifier {
  final _service = PayrollService();

  List<Payslip> payslips = [];
  Payslip? selected;
  bool isLoading = false;
  String? error;

  Future<void> loadMine() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      payslips = await _service.getMine();
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadDetail(int id) async {
    try {
      selected = await _service.getDetail(id);
      notifyListeners();
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }
}

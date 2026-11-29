import '../config/api.dart';
import '../models/payslip.dart';
import 'api_client.dart';

class PayrollService {
  final _dio = ApiClient.instance.dio;

  Future<List<Payslip>> getMine() async {
    final r = await _dio.get(ApiConfig.payslips, queryParameters: {'mine': true});
    final list = (r.data is List ? r.data : r.data['results']) as List;
    return list.map((e) => Payslip.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Payslip> getDetail(int id) async {
    final r = await _dio.get('${ApiConfig.payslips}$id/');
    return Payslip.fromJson(r.data as Map<String, dynamic>);
  }
}

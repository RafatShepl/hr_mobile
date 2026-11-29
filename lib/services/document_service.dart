import '../config/api.dart';
import '../models/document.dart';
import 'api_client.dart';

class DocumentService {
  final _dio = ApiClient.instance.dio;

  Future<List<DocumentItem>> getMyDocuments() async {
    final r = await _dio.get(ApiConfig.documents, queryParameters: {'mine': true});
    final list = (r.data is List ? r.data : r.data['results']) as List;
    return list.map((e) => DocumentItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> requestDocument({
    required int categoryId,
    required String purpose,
  }) async {
    await _dio.post(ApiConfig.documentRequests, data: {
      'category': categoryId,
      'purpose': purpose,
    });
  }
}

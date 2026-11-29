import 'package:flutter/foundation.dart';

import '../models/document.dart';
import '../services/document_service.dart';

class DocumentProvider extends ChangeNotifier {
  final _service = DocumentService();

  List<DocumentItem> documents = [];
  bool isLoading = false;
  String? error;

  Future<void> loadMine() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      documents = await _service.getMyDocuments();
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  List<DocumentItem> get expiringSoon =>
      documents.where((d) => d.isExpiringSoon).toList();
  List<DocumentItem> get expired =>
      documents.where((d) => d.isExpired).toList();
}

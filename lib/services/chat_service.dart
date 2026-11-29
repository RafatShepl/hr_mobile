import '../config/api.dart';
import '../models/conversation.dart';
import 'api_client.dart';

class ChatService {
  final _api = ApiClient.instance;

  Future<List<Conversation>> conversations() async {
    final resp = await _api.dio.get(ApiConfig.conversations);
    final list = resp.data is List ? resp.data : (resp.data['results'] ?? []);
    return (list as List).map((j) => Conversation.fromJson(j)).toList();
  }

  Future<List<Message>> messages(int convId) async {
    final resp = await _api.dio.get('${ApiConfig.conversations}$convId/messages/');
    final list = resp.data is List ? resp.data : (resp.data['results'] ?? []);
    return (list as List).map((j) => Message.fromJson(j)).toList();
  }

  Future<Message> send(int convId, String text) async {
    final resp = await _api.dio.post('${ApiConfig.conversations}$convId/send/', data: {
      'text': text,
      'msg_type': 'text',
    });
    return Message.fromJson(resp.data);
  }

  Future<void> markRead(int convId) async {
    await _api.dio.post('${ApiConfig.conversations}$convId/mark_read/');
  }
}

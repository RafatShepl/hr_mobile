import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../config/api.dart';
import '../models/notification.dart';
import 'api_client.dart';

/// Live events from `ws/notifications/`. History is still loaded over HTTP.
class NotificationSocketEvent {
  final String type;
  final AppNotification? notification;
  final int? unread;
  final int? readId;

  const NotificationSocketEvent({
    required this.type,
    this.notification,
    this.unread,
    this.readId,
  });
}

class NotificationSocket {
  WebSocketChannel? _channel;
  StreamSubscription? _sub;
  Timer? _ping;
  Timer? _retry;
  bool _closed = true;
  final _events = StreamController<NotificationSocketEvent>.broadcast();

  Stream<NotificationSocketEvent> get events => _events.stream;

  Future<void> connect() async {
    _closed = false;
    await _open();
  }

  Future<void> close() async {
    _closed = true;
    _retry?.cancel();
    _ping?.cancel();
    await _sub?.cancel();
    _sub = null;
    await _channel?.sink.close();
    _channel = null;
  }

  Future<void> markRead(int id) async {
    _send({'type': 'read', 'id': id});
  }

  Future<void> _open() async {
    if (_closed) return;
    final token = await ApiClient.instance.accessToken;
    if (token == null || token.isEmpty) {
      _scheduleRetry();
      return;
    }
    await _sub?.cancel();
    _ping?.cancel();
    try {
      final uri = Uri.parse(
        '${ApiConfig.notificationsWs}?token=${Uri.encodeQueryComponent(token)}',
      );
      final channel = WebSocketChannel.connect(uri);
      _channel = channel;
      await channel.ready.timeout(const Duration(seconds: 10));
      _sub = channel.stream.listen(
        _onMessage,
        onError: (_) => _scheduleRetry(),
        onDone: _scheduleRetry,
        cancelOnError: true,
      );
      _ping = Timer.periodic(const Duration(seconds: 25), (_) {
        _send({'type': 'ping'});
      });
    } catch (_) {
      _scheduleRetry();
    }
  }

  void _onMessage(dynamic raw) {
    Map<String, dynamic> msg;
    try {
      final decoded = jsonDecode(raw is String ? raw : utf8.decode(raw as List<int>));
      if (decoded is! Map) return;
      msg = Map<String, dynamic>.from(decoded);
    } catch (_) {
      return;
    }
    final type = msg['type']?.toString() ?? '';
    AppNotification? note;
    final data = msg['data'];
    if (type == 'notification' && data is Map) {
      note = AppNotification.fromJson(Map<String, dynamic>.from(data));
    }
    _events.add(NotificationSocketEvent(
      type: type,
      notification: note,
      unread: msg['unread'] is int ? msg['unread'] as int : null,
      readId: msg['id'] is int ? msg['id'] as int : null,
    ));
  }

  void _send(Map<String, dynamic> payload) {
    try {
      _channel?.sink.add(jsonEncode(payload));
    } catch (_) {}
  }

  void _scheduleRetry() {
    if (_closed) return;
    _ping?.cancel();
    _retry?.cancel();
    _retry = Timer(const Duration(seconds: 3), () {
      _open();
    });
  }
}

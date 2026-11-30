import 'dart:async';

import 'package:flutter/foundation.dart';

import '../config/api.dart';
import '../models/notification.dart';
import '../services/api_client.dart';
import '../services/notification_socket.dart';

class NotificationProvider extends ChangeNotifier {
  final _api = ApiClient.instance;
  final _socket = NotificationSocket();
  StreamSubscription? _sub;

  List<AppNotification> _items = [];
  bool _loading = false;
  bool _started = false;

  List<AppNotification> get items => _items;
  bool get loading => _loading;
  int get unread => _items.where((n) => !n.isRead).length;

  Future<void> start() async {
    if (_started) {
      await load();
      return;
    }
    _started = true;
    _sub = _socket.events.listen(_onEvent);
    await load();
    if (!_started) return;
    await _socket.connect();
  }

  Future<void> stop() async {
    _started = false;
    await _sub?.cancel();
    _sub = null;
    await _socket.close();
    _items = [];
    notifyListeners();
  }

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    try {
      final resp = await _api.dio.get(ApiConfig.notifications);
      final data = resp.data;
      final list = data is List ? data : (data['results'] ?? []);
      _items = (list as List)
          .map((e) => AppNotification.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      // Keep whatever is already on screen if the history call fails.
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> markRead(int id) async {
    final idx = _items.indexWhere((n) => n.id == id);
    if (idx == -1 || _items[idx].isRead) return;
    _items[idx] = _items[idx].copyWith(isRead: true);
    notifyListeners();
    try {
      await _api.dio.post('${ApiConfig.notifications}$id/read/');
    } catch (_) {
      _socket.markRead(id);
    }
  }

  void _onEvent(NotificationSocketEvent event) {
    if (event.type == 'notification' && event.notification != null) {
      final note = event.notification!;
      _items.removeWhere((n) => n.id == note.id);
      _items.insert(0, note);
      notifyListeners();
      return;
    }
    if (event.type == 'read' && event.readId != null) {
      final idx = _items.indexWhere((n) => n.id == event.readId);
      if (idx != -1 && !_items[idx].isRead) {
        _items[idx] = _items[idx].copyWith(isRead: true);
        notifyListeners();
      }
    }
  }
}

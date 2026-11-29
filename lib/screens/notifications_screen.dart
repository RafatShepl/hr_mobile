import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../config/api.dart';
import '../config/theme.dart';
import '../services/api_client.dart';

class NotificationItem {
  final int id;
  final String title;
  final String body;
  final String? icon;
  final String? type;
  final DateTime createdAt;
  final bool isRead;

  NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    this.icon,
    this.type,
    required this.createdAt,
    this.isRead = false,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> j) => NotificationItem(
        id: j['id'] as int,
        title: j['title'] ?? '',
        body: j['body'] ?? j['message'] ?? '',
        icon: j['icon'],
        type: j['type'],
        createdAt: DateTime.parse(j['created_at']),
        isRead: j['is_read'] ?? false,
      );
}


class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<NotificationItem> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final r = await ApiClient.instance.dio.get(ApiConfig.notifications);
      final list = (r.data is List ? r.data : r.data['results']) as List;
      _items = list.map((e) => NotificationItem.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      // Endpoint may not exist yet — show empty rather than error.
      _items = [];
      _error = null;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _markRead(int id) async {
    try {
      await ApiClient.instance.dio.post('${ApiConfig.notifications}$id/read/');
      setState(() {
        final idx = _items.indexWhere((n) => n.id == id);
        if (idx >= 0) {
          _items[idx] = NotificationItem(
            id: _items[idx].id,
            title: _items[idx].title,
            body: _items[idx].body,
            icon: _items[idx].icon,
            type: _items[idx].type,
            createdAt: _items[idx].createdAt,
            isRead: true,
          );
        }
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('yyyy-MM-dd HH:mm');

    return Scaffold(
      backgroundColor: AppColors.gray50,
      appBar: AppBar(
        title: const Text('الإشعارات'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _items.isEmpty
                  ? const Center(child: Text('لا توجد إشعارات'))
                  : ListView.builder(
                      itemCount: _items.length,
                      itemBuilder: (_, i) {
                        final n = _items[i];
                        return Container(
                          color: n.isRead ? null : AppColors.primaryLight.withValues(alpha: 0.3),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppColors.primaryLight,
                              child: const Icon(Icons.notifications, color: AppColors.primary),
                            ),
                            title: Text(n.title,
                                style: TextStyle(
                                    fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w700)),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(n.body, maxLines: 2, overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 4),
                                Text(df.format(n.createdAt),
                                    style: const TextStyle(fontSize: 11, color: AppColors.gray500)),
                              ],
                            ),
                            onTap: n.isRead ? null : () => _markRead(n.id),
                          ),
                        );
                      },
                    ),
    );
  }
}

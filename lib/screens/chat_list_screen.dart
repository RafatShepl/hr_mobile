import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../models/conversation.dart';
import '../providers/auth_provider.dart';
import '../services/call_service.dart';
import '../services/chat_service.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final _service = ChatService();
  late Future<List<Conversation>> _future;

  @override
  void initState() {
    super.initState();
    _future = _service.conversations();
  }

  Future<void> _refresh() async {
    final list = await _service.conversations();
    if (mounted) setState(() => _future = Future.value(list));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المحادثات'),
        actions: [IconButton(icon: const Icon(Icons.search), onPressed: () {})],
      ),
      body: FutureBuilder<List<Conversation>>(
        future: _future,
        builder: (_, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final convs = snap.data!;
          if (convs.isEmpty) return const _EmptyChat();
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              itemCount: convs.length,
              separatorBuilder: (_, __) => const Divider(height: 1, indent: 78),
              itemBuilder: (_, i) => _ConversationTile(conv: convs[i]),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.edit),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  final Conversation conv;
  const _ConversationTile({required this.conv});

  @override
  Widget build(BuildContext context) {
    final isAnnouncement = conv.type == 'announcement';
    final isGroup = conv.type == 'group';
    final color = isAnnouncement ? AppColors.danger : isGroup ? AppColors.accent : AppColors.primary;
    final canCall = !isAnnouncement; // Announcements channels are read-only.

    return ListTile(
      leading: CircleAvatar(
        radius: 22,
        backgroundColor: color.withValues(alpha: 0.15),
        child: Text(isAnnouncement ? '📢' : isGroup ? '👥' : conv.name.substring(0, 1),
            style: TextStyle(color: color, fontWeight: FontWeight.w700)),
      ),
      title: Text(conv.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
      subtitle: Text(
        conv.lastMessageText ?? 'لا رسائل بعد',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: conv.unreadCount > 0 ? AppColors.gray900 : AppColors.gray500,
          fontWeight: conv.unreadCount > 0 ? FontWeight.w600 : FontWeight.normal,
          fontSize: 12,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (canCall) ...[
            IconButton(
              icon: const Icon(Icons.call, color: AppColors.accentDark),
              tooltip: 'مكالمة صوتية',
              iconSize: 22,
              onPressed: () => _startCall(context, video: false),
            ),
            IconButton(
              icon: const Icon(Icons.videocam, color: AppColors.primary),
              tooltip: 'مكالمة فيديو',
              iconSize: 22,
              onPressed: () => _startCall(context, video: true),
            ),
          ],
          if (conv.unreadCount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(999)),
              child: Text('${conv.unreadCount}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
      onTap: () {},
    );
  }

  Future<void> _startCall(BuildContext context, {required bool video}) async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    final room = CallService.instance.roomFor(conv.id);
    final label = video ? 'مكالمة فيديو' : 'مكالمة صوتية';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('بدء $label مع ${conv.name}...')),
    );
    await CallService.instance.joinCall(
      roomName: room,
      displayName: user.fullName,
      email: user.email,
      avatarUrl: user.avatarUrl,
      subject: '$label - ${conv.name}',
      video: video,
    );
  }
}

class _EmptyChat extends StatelessWidget {
  const _EmptyChat();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline, size: 80, color: AppColors.gray400),
          SizedBox(height: 16),
          Text('لا توجد محادثات بعد', style: TextStyle(fontSize: 16, color: AppColors.gray500)),
        ],
      ),
    );
  }
}

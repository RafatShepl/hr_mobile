class Conversation {
  final int id;
  final String name;
  final String type;
  final String? iconUrl;
  final String? lastMessageText;
  final DateTime? lastMessageAt;
  final int unreadCount;

  Conversation({
    required this.id,
    required this.name,
    required this.type,
    this.iconUrl,
    this.lastMessageText,
    this.lastMessageAt,
    required this.unreadCount,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    final lastMsg = json['last_message'];
    return Conversation(
      id: json['id'],
      name: json['name'] ?? '',
      type: json['conv_type'] ?? 'direct',
      iconUrl: json['icon'],
      lastMessageText: lastMsg?['text'],
      lastMessageAt: lastMsg?['created_at'] != null ? DateTime.parse(lastMsg['created_at']) : null,
      unreadCount: json['unread_count'] ?? 0,
    );
  }
}

class Message {
  final int id;
  final int conversationId;
  final int? senderId;
  final String senderName;
  final String type;
  final String text;
  final String? attachmentUrl;
  final DateTime createdAt;

  Message({
    required this.id,
    required this.conversationId,
    this.senderId,
    required this.senderName,
    required this.type,
    required this.text,
    this.attachmentUrl,
    required this.createdAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    final sender = json['sender_data'];
    return Message(
      id: json['id'],
      conversationId: json['conversation'],
      senderId: json['sender'],
      senderName: sender?['full_name'] ?? '',
      type: json['msg_type'] ?? 'text',
      text: json['text'] ?? '',
      attachmentUrl: json['attachment'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

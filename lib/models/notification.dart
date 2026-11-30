class AppNotification {
  final int id;
  final String title;
  final String body;
  final String? icon;
  final String? type;
  final DateTime createdAt;
  final bool isRead;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    this.icon,
    this.type,
    required this.createdAt,
    this.isRead = false,
  });

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        title: title,
        body: body,
        icon: icon,
        type: type,
        createdAt: createdAt,
        isRead: isRead ?? this.isRead,
      );

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: j['id'] as int,
        title: j['title'] ?? '',
        body: j['body'] ?? j['message'] ?? '',
        icon: j['icon'],
        type: j['type'],
        createdAt: DateTime.parse(j['created_at'].toString()).toLocal(),
        isRead: j['is_read'] ?? false,
      );
}

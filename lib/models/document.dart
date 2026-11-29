class DocumentItem {
  final int id;
  final String title;
  final String? categoryName;
  final String? fileUrl;
  final String? expiresAt;
  final DateTime createdAt;
  final int sizeBytes;

  DocumentItem({
    required this.id,
    required this.title,
    this.categoryName,
    this.fileUrl,
    this.expiresAt,
    required this.createdAt,
    this.sizeBytes = 0,
  });

  factory DocumentItem.fromJson(Map<String, dynamic> j) => DocumentItem(
        id: j['id'] as int,
        title: j['title'] ?? j['name'] ?? '',
        categoryName: j['category_name'],
        fileUrl: j['file'] ?? j['file_url'],
        expiresAt: j['expires_at'],
        createdAt: DateTime.parse(j['created_at']),
        sizeBytes: j['size_bytes'] ?? 0,
      );

  bool get isExpired {
    if (expiresAt == null) return false;
    final d = DateTime.tryParse(expiresAt!);
    return d != null && d.isBefore(DateTime.now());
  }

  bool get isExpiringSoon {
    if (expiresAt == null) return false;
    final d = DateTime.tryParse(expiresAt!);
    if (d == null) return false;
    final daysLeft = d.difference(DateTime.now()).inDays;
    return daysLeft >= 0 && daysLeft <= 30;
  }
}

class AppUser {
  final int id;
  final String email;
  final String username;
  final String firstName;
  final String lastName;
  final String fullName;
  final String role;
  final String? phone;
  final String? avatarUrl;

  AppUser({
    required this.id,
    required this.email,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.role,
    this.phone,
    this.avatarUrl,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'],
      email: json['email'] ?? '',
      username: json['username'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      fullName: json['full_name'] ?? json['username'] ?? '',
      role: json['role'] ?? 'employee',
      phone: json['phone'],
      avatarUrl: json['avatar_url'],
    );
  }

  String get initials {
    final f = firstName.isNotEmpty ? firstName[0] : '';
    final l = lastName.isNotEmpty ? lastName[0] : '';
    return '$f$l'.isEmpty ? username.substring(0, 1).toUpperCase() : '$f$l';
  }

  String get roleArabic {
    return const {
      'admin': 'مدير النظام',
      'hr': 'موارد بشرية',
      'manager': 'مدير قسم',
      'team_lead': 'قائد فريق',
      'employee': 'موظف',
    }[role] ?? role;
  }
}
